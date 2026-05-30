import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:path_provider/path_provider.dart';
import '../../../domain/entities/study_session_question.dart';
import '../../constants/constants.dart';
import '../../utils/security_utils.dart';
import '../platform/logger_service.dart';

/// Maximum number of answer records to keep per subtopic.
/// Prevents unbounded memory growth while maintaining enough history for analysis.
const int _maxAnswerHistoryPerSubtopic = 50;

/// Represents a single answer record for performance tracking.
class AnswerRecord {
  final DateTime timestamp;
  final bool isCorrect;
  final int responseTimeMs;
  final QuestionType questionType;
  final int difficultyAtTime;

  AnswerRecord({
    required this.timestamp,
    required this.isCorrect,
    required this.responseTimeMs,
    required this.questionType,
    required this.difficultyAtTime,
  });

  Map<String, dynamic> toJson() => {
        'timestamp': timestamp.toIso8601String(),
        'isCorrect': isCorrect,
        'responseTimeMs': responseTimeMs,
        'questionType': questionType.name,
        'difficultyAtTime': difficultyAtTime,
      };

  factory AnswerRecord.fromJson(Map<String, dynamic> json) => AnswerRecord(
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
            DateTime.now(),
        isCorrect: json['isCorrect'] as bool? ?? false,
        responseTimeMs: json['responseTimeMs'] as int? ?? 0,
        questionType: QuestionType.values.firstWhere(
          (e) => e.name == json['questionType'],
          orElse: () => QuestionType.multipleChoice,
        ),
        difficultyAtTime: json['difficultyAtTime'] as int? ?? 0,
      );
}

/// Tracks performance for a specific subtopic.
class SubtopicPerformance {
  final String subtopic;
  final List<AnswerRecord> answerHistory;
  int currentDifficultyIndex;

  SubtopicPerformance({
    required this.subtopic,
    List<AnswerRecord>? answerHistory,
    this.currentDifficultyIndex = 0,
  }) : answerHistory = answerHistory ?? [];

  /// Overall accuracy across all answers.
  double get accuracy {
    if (answerHistory.isEmpty) return 0.5;
    return answerHistory.where((a) => a.isCorrect).length /
        answerHistory.length;
  }

  /// Total number of questions answered.
  int get totalQuestions => answerHistory.length;

  /// Recent accuracy (last 5 questions).
  double get recentAccuracy {
    if (answerHistory.length < 5) return accuracy;
    final recent = answerHistory.sublist(answerHistory.length - 5);
    return recent.where((a) => a.isCorrect).length / recent.length;
  }

  /// Confidence score combining accuracy, consistency, and speed.
  double get confidenceScore {
    if (answerHistory.isEmpty) return 0.5;

    const accuracyWeight = 0.5;
    const consistencyWeight = 0.3;
    const speedWeight = 0.2;

    final consistencyValue = _calculateConsistency();
    final speedFactor = _calculateSpeedFactor();

    return (accuracy * accuracyWeight) +
        (consistencyValue * consistencyWeight) +
        (speedFactor * speedWeight);
  }

  /// Measures consistency of correct answers (consecutive correct streaks).
  /// Only rewards correct-answer runs — a streak of wrong answers does NOT
  /// inflate the consistency score.
  double _calculateConsistency() {
    if (answerHistory.length < 3) return 0.5;
    final recent = answerHistory.sublist(max(0, answerHistory.length - 10));
    if (recent.length <= 1) return 0.5;
    int consistentCorrect = 0;
    for (int i = 1; i < recent.length; i++) {
      if (recent[i].isCorrect && recent[i - 1].isCorrect) consistentCorrect++;
    }
    return consistentCorrect / (recent.length - 1);
  }

  /// Speed factor: faster than baseline = higher confidence.
  /// Uses per-question-type baselines so written questions (which take
  /// longer to type) aren't unfairly penalised vs tap-based MC.
  double _calculateSpeedFactor() {
    if (answerHistory.isEmpty) return 0.5;
    double totalWeightedSpeed = 0;
    int count = 0;
    final recent = answerHistory.sublist(max(0, answerHistory.length - 10));
    for (final record in recent) {
      final baselineMs = switch (record.questionType) {
        QuestionType.written => 20000,
        QuestionType.ordering => 25000,
        QuestionType.matching => 20000,
        QuestionType.fillInTheBlank => 15000,
        QuestionType.multipleAnswer => 15000,
        QuestionType.multipleChoice => 10000,
        QuestionType.trueFalse => 5000,
      };
      totalWeightedSpeed +=
          (baselineMs / record.responseTimeMs).clamp(0.2, 1.0);
      count++;
    }
    return count > 0 ? totalWeightedSpeed / count : 0.5;
  }

  Map<String, dynamic> toJson() => {
        'subtopic': subtopic,
        'currentDifficultyIndex': currentDifficultyIndex,
        'answerHistory': answerHistory.map((a) => a.toJson()).toList(),
      };

  factory SubtopicPerformance.fromJson(Map<String, dynamic> json) {
    final historyJson = json['answerHistory'] as List<dynamic>? ?? [];
    return SubtopicPerformance(
      subtopic: json['subtopic'] as String,
      currentDifficultyIndex: json['currentDifficultyIndex'] as int? ?? 0,
      answerHistory: historyJson
          .map((h) => AnswerRecord.fromJson(h as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Enum representing difficulty adjustment recommendations.
enum DifficultyAdjustment { none, increase, decrease }

abstract class IAdaptiveDifficultyService {
  void Function()? get onDataChanged;
  set onDataChanged(void Function()? callback);
  DifficultyAdjustment recordAnswer({
    required String subtopic,
    required bool isCorrect,
    required int responseTimeMs,
    required QuestionType questionType,
    required int currentDifficulty,
  });
  List<String> getWeakAreas();
  SubtopicPerformance? getPerformance(String subtopic);
  double get overallAccuracy;
  /// Get question types the user struggles with, across all tracked subtopics.
  /// Returns types with accuracy below [threshold], sorted worst-first.
  List<QuestionType> getWeakQuestionTypes({double threshold = 0.6});

  void updateDifficulty(String subtopic, int newDifficultyIndex);
  void reset();
  // Lifecycle
  Future<void> init();
}

/// Sophisticated adaptive difficulty service that tracks performance
/// across subtopics and provides intelligent difficulty adjustments.
///
/// Performance data is persisted to disk so difficulty adjustments
/// carry over between app sessions, providing a better learning experience.
class AdaptiveDifficultyService implements IAdaptiveDifficultyService {
  static const String _fileName = 'binge_study_adaptive_difficulty.json';

  // Thresholds for difficulty adjustment (centralized in AppConstants)
  static const double masterThreshold = AppConstants.masterThreshold;
  static const double struggleThreshold = AppConstants.struggleThreshold;
  static const double weakAreaThreshold = AppConstants.weakAreaThreshold;
  static const int windowSize = AppConstants.accuracyWindowSize;
  static const int masteryStreakLength = AppConstants.streakUpThreshold;
  static const int struggleStreakLength = AppConstants.streakDownThreshold;
  static const int minQuestionsForAdjustment = AppConstants.minQuestionsForDifficultyAdjustment;

  final Map<String, SubtopicPerformance> _performances = {};
  bool _initialized = false;
  bool _isDirty = false;

  /// Callback for dependent services (e.g. ExamService cache invalidation).
  @override
  void Function()? onDataChanged;

  // Debounced save mechanism to prevent excessive disk writes
  Timer? _saveDebounceTimer;
  static const Duration _saveDebounceDelay = Duration(milliseconds: 500);

  AdaptiveDifficultyService();

  Completer<void>? _initCompleter;

  /// Initialize the service and load persisted data.
  @override
  Future<void> init() async {
    if (_initialized) return;

    final existing = _initCompleter;
    if (existing != null) {
      await existing.future;
      return;
    }
    final completer = Completer<void>();
    _initCompleter = completer;

    try {
      await _loadData();
      _initialized = true;
      completer.complete();
      logger.info(
        'AdaptiveDifficultyService initialized with ${_performances.length} subtopics',
        tag: 'AdaptiveDifficultyService',
      );
    } catch (e, stackTrace) {
      _initCompleter = null;
      completer.completeError(e, stackTrace);
      rethrow;
    }
  }

  /// Record an answer and get updated difficulty recommendation.
  @override
  DifficultyAdjustment recordAnswer({
    required String subtopic,
    required bool isCorrect,
    required int responseTimeMs,
    required QuestionType questionType,
    required int currentDifficulty,
  }) {
    _performances.putIfAbsent(
      subtopic,
      () => SubtopicPerformance(
        subtopic: subtopic,
        currentDifficultyIndex: currentDifficulty,
      ),
    );

    final performance = _performances[subtopic]!;
    performance.answerHistory.add(AnswerRecord(
      timestamp: DateTime.now(),
      isCorrect: isCorrect,
      responseTimeMs: responseTimeMs,
      questionType: questionType,
      difficultyAtTime: currentDifficulty,
    ));

    // Trim history if it exceeds the limit
    if (performance.answerHistory.length > _maxAnswerHistoryPerSubtopic) {
      performance.answerHistory.removeRange(
        0,
        performance.answerHistory.length - _maxAnswerHistoryPerSubtopic,
      );
    }

    _isDirty = true;
    _scheduleSave(); // Debounced save
    onDataChanged?.call();

    return _calculateAdjustment(performance, currentDifficulty);
  }

  /// Calculate difficulty adjustment based on performance.
  DifficultyAdjustment _calculateAdjustment(
    SubtopicPerformance perf,
    int currentDiff,
  ) {
    final history = perf.answerHistory;
    if (history.length < minQuestionsForAdjustment) {
      return DifficultyAdjustment.none;
    }

    // 1. Check for mastery streaks (immediate promotion)
    if (_hasMasteryStreak(history)) {
      return currentDiff < 4
          ? DifficultyAdjustment.increase
          : DifficultyAdjustment.none;
    }

    // 2. Check for struggle streaks (immediate help)
    if (_hasStruggleStreak(history)) {
      return currentDiff > 0
          ? DifficultyAdjustment.decrease
          : DifficultyAdjustment.none;
    }

    // 3. Analyze sustained performance with confidence weighting
    if (history.length >= windowSize) {
      final confidence = perf.confidenceScore;
      final recentAccuracy = perf.recentAccuracy;

      // High confidence + high accuracy = ready for harder content
      if (confidence >= 0.75 && recentAccuracy >= masterThreshold) {
        return currentDiff < 4
            ? DifficultyAdjustment.increase
            : DifficultyAdjustment.none;
      }

      // Low confidence + low accuracy = needs easier content
      if (confidence <= 0.4 && recentAccuracy <= struggleThreshold) {
        return currentDiff > 0
            ? DifficultyAdjustment.decrease
            : DifficultyAdjustment.none;
      }

      // 4. Auto-promote if user is bored (very high accuracy for 10+ questions)
      if (perf.accuracy >= AppConstants.boredThreshold) {
        return currentDiff < 4
            ? DifficultyAdjustment.increase
            : DifficultyAdjustment.none;
      }

      // 5. Auto-demote if user is frustrated (low accuracy for 10+ questions)
      if (perf.accuracy <= AppConstants.frustratedThreshold) {
        return currentDiff > 0
            ? DifficultyAdjustment.decrease
            : DifficultyAdjustment.none;
      }
    }

    return DifficultyAdjustment.none;
  }

  /// Check if recent answers show mastery (consecutive correct).
  bool _hasMasteryStreak(List<AnswerRecord> history) {
    if (history.length < masteryStreakLength) return false;
    return history
        .sublist(history.length - masteryStreakLength)
        .every((a) => a.isCorrect);
  }

  /// Check if recent answers show struggle (consecutive incorrect).
  bool _hasStruggleStreak(List<AnswerRecord> history) {
    if (history.length < struggleStreakLength) return false;
    return history
        .sublist(history.length - struggleStreakLength)
        .every((a) => !a.isCorrect);
  }

  /// Get subtopics sorted by weakness (for focus areas).
  @override
  List<String> getWeakAreas() {
    final weakEntries = _performances.entries
        .where((e) =>
            e.value.accuracy < weakAreaThreshold &&
            e.value.totalQuestions >= minQuestionsForAdjustment)
        .toList()
      ..sort((a, b) => a.value.accuracy.compareTo(b.value.accuracy));
    return weakEntries.map((e) => e.key).toList();
  }

  /// Get performance data for a specific subtopic.
  @override
  SubtopicPerformance? getPerformance(String subtopic) {
    return _performances[subtopic];
  }

  /// Get overall accuracy across all subtopics.
  @override
  double get overallAccuracy {
    if (_performances.isEmpty) return 0.5;
    int totalCorrect = 0;
    int totalAnswers = 0;
    for (final perf in _performances.values) {
      totalCorrect += perf.answerHistory.where((a) => a.isCorrect).length;
      totalAnswers += perf.answerHistory.length;
    }
    return totalAnswers > 0 ? totalCorrect / totalAnswers : 0.5;
  }

  @override
  List<QuestionType> getWeakQuestionTypes({double threshold = 0.6}) {
    // Aggregate per-type accuracy across all tracked subtopics
    final typeCorrect = <QuestionType, int>{};
    final typeTotal = <QuestionType, int>{};

    for (final perf in _performances.values) {
      for (final record in perf.answerHistory) {
        typeTotal[record.questionType] =
            (typeTotal[record.questionType] ?? 0) + 1;
        if (record.isCorrect) {
          typeCorrect[record.questionType] =
              (typeCorrect[record.questionType] ?? 0) + 1;
        }
      }
    }

    // Filter to types with enough data and below-threshold accuracy
    final weak = <QuestionType, double>{};
    for (final type in typeTotal.keys) {
      final total = typeTotal[type]!;
      if (total < 3) continue; // Not enough data
      final accuracy = (typeCorrect[type] ?? 0) / total;
      if (accuracy < threshold) {
        weak[type] = accuracy;
      }
    }

    // Sort worst-first
    final sorted = weak.keys.toList()
      ..sort((a, b) => weak[a]!.compareTo(weak[b]!));
    return sorted;
  }

  /// Update the difficulty index for a subtopic.
  @override
  void updateDifficulty(String subtopic, int newDifficultyIndex) {
    if (_performances.containsKey(subtopic)) {
      _performances[subtopic]!.currentDifficultyIndex = newDifficultyIndex;
      _isDirty = true;
      _scheduleSave();
    }
  }

  /// Clear all performance data (e.g., for a new session).
  @override
  void reset() {
    _performances.clear();
    _isDirty = true;
    _scheduleSave();
  }

  /// Dispose of resources. Call when the service is no longer needed.
  Future<void> dispose() async {
    _saveDebounceTimer?.cancel();
    _saveDebounceTimer = null;
    // Force immediate save if dirty
    if (_isDirty) {
      await _saveDataImmediate();
    }
  }

  Future<File> _getDataFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');
  }

  Future<void> _loadData() async {
    try {
      final file = await _getDataFile();
      if (await file.exists()) {
        final contents = await file.readAsString();
        final json = jsonDecode(contents) as Map<String, dynamic>;
        final performancesJson =
            json['performances'] as Map<String, dynamic>? ?? {};

        _performances.clear();
        for (final entry in performancesJson.entries) {
          _performances[entry.key] = SubtopicPerformance.fromJson(
            entry.value as Map<String, dynamic>,
          );
        }
      }
    } catch (e, stackTrace) {
      logger.warning(
        'Failed to load adaptive difficulty data, starting fresh',
        tag: 'AdaptiveDifficultyService',
        error: e,
        stackTrace: stackTrace,
      );
      _performances.clear();
    }
  }

  /// Schedule a debounced save operation.
  /// Multiple rapid calls will be coalesced into a single save.
  void _scheduleSave() {
    _saveDebounceTimer?.cancel();
    _saveDebounceTimer = Timer(_saveDebounceDelay, _saveDataImmediate);
  }

  /// Immediately save data to disk (used by dispose and debounce timer).
  Future<void> _saveDataImmediate() async {
    if (!_isDirty) return;

    try {
      final file = await _getDataFile();
      final json = {
        'performances': _performances.map(
          (key, value) => MapEntry(key, value.toJson()),
        ),
      };
      await SecurityUtils.atomicWriteFile(file, jsonEncode(json));
      _isDirty = false;
    } catch (e, stackTrace) {
      logger.error(
        'Failed to save adaptive difficulty data',
        tag: 'AdaptiveDifficultyService',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }
}
