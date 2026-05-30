import 'dart:async';

import '../../../domain/entities/review_card.dart';
import '../../../domain/entities/study_session_question.dart';
import '../../constants/constants.dart';
import '../../sm2_algorithm.dart';
import '../platform/logger_service.dart';
import 'srs_persistence.dart';

part 'srs_cloud_sync.dart';
part 'srs_queries.dart';

abstract class ISRSService {
  void Function()? get onDataChanged;
  set onDataChanged(void Function()? callback);
  Future<void> processAnswer({
    required StudySessionQuestion question,
    required bool isCorrect,
    required int responseTimeMs,
    String? examId,
    double partialCredit = 0.0,
  });
  Future<SM2Result> recordReview({
    required String cardId,
    required bool isCorrect,
    required int responseTimeMs,
    int? qualityOverride,
    double partialCredit = 0.0,
  });
  List<ReviewCard> getDueCards({String? examId, int limit = 50});
  int getDueCount({String? examId});
  int getOverdueCount({String? examId});
  Future<void> deleteCard(String cardId);
  List<ReviewCard> getCardsForExam(String examId);
  Map<int, int> getForecast({int days = 7, String? examId});
  Future<void> clearExamCards(String examId);
  Future<void> reset();
  Future<void> flush();
  Future<void> mergeFromCloud(Map<String, Map<String, dynamic>> cloudCards);
  Future<void> replaceFromCloud(Map<String, Map<String, dynamic>> cloudCards);
  int get totalCards;
  double get retentionRate;
  // Lifecycle
  Future<void> init();
  Future<void> dispose();
}

mixin _SRSServiceBase {
  final Map<String, ReviewCard> cards = {};

  // Hash-to-ID index for O(1) lookups (instead of O(n) firstWhere)
  final Map<String, String> hashToIdIndex = {};

  // Average response times by subtopic for quality calculation
  final Map<String, List<int>> responseTimes = {};

  // Serializes all card mutation operations (processAnswer, recordReview,
  // mergeFromCloud, replaceFromCloud, deleteCard, clearExamCards) to prevent
  // concurrent modifications from losing updates via last-writer-wins races.
  Completer<void>? _mutationCompleter;

  /// Acquire the mutation lock. Returns a function to release it.
  Future<void Function()> _acquireMutationLock() async {
    while (_mutationCompleter != null && !_mutationCompleter!.isCompleted) {
      await _mutationCompleter!.future;
    }
    final completer = Completer<void>();
    _mutationCompleter = completer;
    return completer.complete;
  }

  // Track which card IDs changed since last cloud sync (for delta writes)
  final Set<String> dirtyIds = {};
  final Set<String> deletedIds = {};

  // Cache for getDueCards to avoid re-sorting on every call
  List<ReviewCard>? cachedDueCards;
  DateTime? cacheTimestamp;
  String? cacheExamId;
  static const Duration cacheTTL = Duration(seconds: 60);

  // Count caches for getDueCount / getOverdueCount (null key = global)
  Map<String?, int>? cachedDueCounts;
  Map<String?, int>? cachedOverdueCounts;

  // Exam ID → card IDs index for O(1) getCardsForExam()
  final Map<String, Set<String>> examIdIndex = {};

  // Provided by SRSService
  SRSPersistence get persistence;
  void scheduleSave();
  void invalidateDueCardsCache();
  void trimCardsIfNeeded();
}

/// Service for managing spaced repetition review cards.
///
/// Automatically tracks questions from study sessions and schedules
/// optimal review intervals using the SM-2 algorithm.
class SRSService with _SRSServiceBase, _SRSQueryMixin, _SRSCloudSyncMixin implements ISRSService {
  static const String _fileName = 'binge_study_srs_cards.json';

  bool _initialized = false;
  Completer<void>? _initCompleter;

  /// Callback for cloud sync — called after every local save.
  @override
  void Function()? onDataChanged;

  late final SRSPersistence _persistence;

  @override
  SRSPersistence get persistence => _persistence;

  SRSService() {
    _persistence = SRSPersistence(
      fileName: _fileName,
      onSaved: () => onDataChanged?.call(),
    );
  }

  @override
  void scheduleSave() {
    _persistence.scheduleSave(cards);
  }

  @override
  void invalidateDueCardsCache() {
    cachedDueCards = null;
    cacheTimestamp = null;
    cacheExamId = null;
    cachedDueCounts = null;
    cachedOverdueCounts = null;
  }

  @override
  void trimCardsIfNeeded() {
    if (cards.length <= AppConstants.maxSRSCards) return;

    // Remove oldest, least-reviewed cards first
    final sortedCards = cards.values.toList()
      ..sort((a, b) {
        // Prefer keeping cards with more reviews
        if (a.totalReviews != b.totalReviews) {
          return a.totalReviews.compareTo(b.totalReviews);
        }
        // Then by creation date (older first to remove)
        return a.createdAt.compareTo(b.createdAt);
      });

    final toRemove = sortedCards.take(cards.length - AppConstants.maxSRSCards);
    for (final card in toRemove) {
      hashToIdIndex.remove(card.questionHash);
      if (card.examId != null) examIdIndex[card.examId]?.remove(card.id);
      cards.remove(card.id);
      dirtyIds.remove(card.id);
      deletedIds.add(card.id); // Track for cloud sync deletion
    }
  }

  /// Initialize the service and load persisted data.
  @override
  Future<void> init() async {
    if (_initialized) return;

    // Capture existing completer to prevent race condition
    final existing = _initCompleter;
    if (existing != null) {
      await existing.future;
      return;
    }

    // Create completer BEFORE any async work to prevent race condition
    final completer = Completer<void>();
    _initCompleter = completer;

    try {
      hashToIdIndex.clear();
      examIdIndex.clear();
      final loaded = await _persistence.loadCards(
        hashToIdIndex: hashToIdIndex,
        examIdIndex: examIdIndex,
      );
      cards.clear();
      cards.addAll(loaded);
      _initialized = true;
      completer.complete();
      logger.info(
        'SRSService initialized with ${cards.length} cards',
        tag: 'SRSService',
      );
    } catch (e) {
      completer.completeError(e);
      _initCompleter = null; // Allow retry on error
      rethrow;
    }
  }

  /// Process an answer from a study session.
  ///
  /// Creates a new card if one doesn't exist for the question,
  /// or updates the existing card with the review result.
  @override
  Future<void> processAnswer({
    required StudySessionQuestion question,
    required bool isCorrect,
    required int responseTimeMs,
    String? examId,
    double partialCredit = 0.0,
  }) async {
    final release = await _acquireMutationLock();
    try {
      final hash = ReviewCard.generateQuestionHash(
        question.question,
        question.subtopic,
      );

      // Track response time for quality calculation
      final times = responseTimes.putIfAbsent(question.subtopic, () => []);
      times.add(responseTimeMs);
      if (times.length > 20) {
        times.removeAt(0);
      }

      final existingCard = _findCardByHash(hash);

      if (existingCard != null) {
        // Update existing card
        await _updateCardWithReview(
          existingCard,
          isCorrect,
          responseTimeMs,
          partialCredit: partialCredit,
        );
      } else {
        // Create new card
        await _createCard(
          question: question,
          hash: hash,
          examId: examId,
          isCorrect: isCorrect,
          responseTimeMs: responseTimeMs,
          partialCredit: partialCredit,
        );
      }
    } finally {
      release();
    }
  }

  /// Create a new review card for a question.
  Future<ReviewCard> _createCard({
    required StudySessionQuestion question,
    required String hash,
    String? examId,
    required bool isCorrect,
    required int responseTimeMs,
    double partialCredit = 0.0,
  }) async {
    final id = '${hash}_${DateTime.now().millisecondsSinceEpoch}';

    // Calculate initial SM-2 values based on first answer
    final quality = SM2Algorithm.qualityFromDetailedAnswer(
      isCorrect: isCorrect,
      responseTimeMs: responseTimeMs,
      averageTimeMs: _getAverageResponseTime(question.subtopic),
      partialCredit: partialCredit,
    );

    final result = SM2Algorithm.calculate(
      quality: quality,
      easeFactor: ReviewCard.defaultEaseFactor,
      interval: 0,
      repetitions: 0,
    );

    final now = DateTime.now();
    final card = ReviewCard(
      id: id,
      questionHash: hash,
      examId: examId,
      subtopic: question.subtopic,
      easeFactor: result.newEaseFactor,
      interval: result.newInterval,
      repetitions: result.newRepetitions,
      nextReviewDate: result.nextReviewDate,
      lastReviewDate: now,
      totalReviews: 1,
      correctReviews: isCorrect ? 1 : 0,
      questionText: question.question,
      options: question.options,
      correctIndex: question.correctIndex,
      correctIndices: question.correctIndices,
      type: question.type,
      correctAnswer: question.correctAnswer,
      acceptableKeywords: question.acceptableKeywords,
      createdAt: now,
      updatedAt: now,
    );

    cards[id] = card;
    hashToIdIndex[hash] = id;
    if (examId != null) examIdIndex.putIfAbsent(examId, () => {}).add(id);
    dirtyIds.add(id);
    _persistence.isDirty = true;
    invalidateDueCardsCache();
    trimCardsIfNeeded();
    scheduleSave();

    return card;
  }

  /// Update a card with a new review result.
  Future<void> _updateCardWithReview(
    ReviewCard card,
    bool isCorrect,
    int responseTimeMs, {
    double partialCredit = 0.0,
  }) async {
    final quality = SM2Algorithm.qualityFromDetailedAnswer(
      isCorrect: isCorrect,
      responseTimeMs: responseTimeMs,
      averageTimeMs: _getAverageResponseTime(card.subtopic),
      partialCredit: partialCredit,
    );

    final result = SM2Algorithm.calculate(
      quality: quality,
      easeFactor: card.easeFactor,
      interval: card.interval,
      repetitions: card.repetitions,
    );

    final now = DateTime.now();
    final updatedCard = card.copyWith(
      easeFactor: result.newEaseFactor,
      interval: result.newInterval,
      repetitions: result.newRepetitions,
      nextReviewDate: result.nextReviewDate,
      lastReviewDate: now,
      totalReviews: card.totalReviews + 1,
      correctReviews: card.correctReviews + (isCorrect ? 1 : 0),
      updatedAt: now,
    );

    cards[card.id] = updatedCard;
    dirtyIds.add(card.id);
    _persistence.isDirty = true;
    invalidateDueCardsCache();
    scheduleSave();
  }

  /// Record a review for a specific card (used during review sessions).
  @override
  Future<SM2Result> recordReview({
    required String cardId,
    required bool isCorrect,
    required int responseTimeMs,
    int? qualityOverride,
    double partialCredit = 0.0,
  }) async {
    final release = await _acquireMutationLock();
    try {
      final card = cards[cardId];
      if (card == null) {
        throw ArgumentError('Card not found: $cardId');
      }

      final quality = qualityOverride ??
          SM2Algorithm.qualityFromDetailedAnswer(
            isCorrect: isCorrect,
            responseTimeMs: responseTimeMs,
            averageTimeMs: _getAverageResponseTime(card.subtopic),
            partialCredit: partialCredit,
          );

      final result = SM2Algorithm.calculate(
        quality: quality,
        easeFactor: card.easeFactor,
        interval: card.interval,
        repetitions: card.repetitions,
      );

      final now = DateTime.now();
      final updatedCard = card.copyWith(
        easeFactor: result.newEaseFactor,
        interval: result.newInterval,
        repetitions: result.newRepetitions,
        nextReviewDate: result.nextReviewDate,
        lastReviewDate: now,
        totalReviews: card.totalReviews + 1,
        correctReviews: card.correctReviews + (isCorrect ? 1 : 0),
        updatedAt: now,
      );

      cards[cardId] = updatedCard;
      dirtyIds.add(cardId);
      _persistence.isDirty = true;
      invalidateDueCardsCache();
      scheduleSave();

      return result;
    } finally {
      release();
    }
  }

  /// Get total card count.
  @override
  int get totalCards => cards.length;

  /// Get overall retention rate.
  @override
  double get retentionRate {
    if (cards.isEmpty) return 0.0;
    int totalReviews = 0;
    int correctReviews = 0;
    for (final card in cards.values) {
      totalReviews += card.totalReviews;
      correctReviews += card.correctReviews;
    }
    return totalReviews > 0 ? correctReviews / totalReviews : 0.0;
  }

  /// Delete a card.
  @override
  Future<void> deleteCard(String cardId) async {
    final release = await _acquireMutationLock();
    try {
      final card = cards[cardId];
      if (card != null) {
        hashToIdIndex.remove(card.questionHash);
        if (card.examId != null) examIdIndex[card.examId]?.remove(cardId);
      }
      cards.remove(cardId);
      dirtyIds.remove(cardId);
      deletedIds.add(cardId);
      _persistence.isDirty = true;
      invalidateDueCardsCache();
      scheduleSave();
    } finally {
      release();
    }
  }

  /// Clear all cards for an exam.
  @override
  Future<void> clearExamCards(String examId) async {
    final release = await _acquireMutationLock();
    try {
      // Track deleted IDs and remove from hash index
      final removedIds = <String>[];
      cards.values
          .where((card) => card.examId == examId)
          .forEach((card) {
        hashToIdIndex.remove(card.questionHash);
        removedIds.add(card.id);
      });
      cards.removeWhere((_, card) => card.examId == examId);
      examIdIndex.remove(examId);
      for (final id in removedIds) {
        dirtyIds.remove(id);
        deletedIds.add(id);
      }
      _persistence.isDirty = true;
      scheduleSave();
    } finally {
      release();
    }
  }

  /// Reset all SRS data.
  @override
  Future<void> reset() async {
    deletedIds.addAll(cards.keys);
    dirtyIds.clear();
    cards.clear();
    hashToIdIndex.clear();
    examIdIndex.clear();
    responseTimes.clear();
    _persistence.isDirty = true;
    scheduleSave();
  }

  /// Dispose of resources. Call when the service is no longer needed.
  @override
  Future<void> dispose() async {
    await _persistence.dispose(cards);
  }

  ReviewCard? _findCardByHash(String hash) {
    // O(1) lookup using hash index instead of O(n) firstWhere
    final cardId = hashToIdIndex[hash];
    if (cardId == null) return null;
    return cards[cardId];
  }

  int _getAverageResponseTime(String subtopic) {
    final times = responseTimes[subtopic];
    if (times == null || times.isEmpty) return 10000; // 10s default
    return times.reduce((a, b) => a + b) ~/ times.length;
  }

  @override
  Future<void> flush() async {
    await _persistence.flush(cards);
  }
}
