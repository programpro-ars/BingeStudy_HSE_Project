import 'dart:math';

import '../../core/constants/constants.dart';
import '../entities/study_session_question.dart';
import 'flow_state_detector.dart';

/// Interleaves review cards into study session question batches
/// using engagement psychology principles.
///
/// - Variable ratio reinforcement: reviews at unpredictable positions
/// - Flow state: warm-up with new questions first
/// - Interleaving effect: prefer different subtopics for reviews
/// - Hard constraints: cap consecutive same-type questions
class QuestionInterleaver {
  QuestionInterleaver._();

  /// How many review questions to include in a batch.
  ///
  /// Dynamic ratio based on overdue pressure and flow state:
  /// - In flow state: minimize reviews (max 1) to protect engagement
  /// - Heavy overdue (>20): increase to 40%
  /// - Moderate overdue (>10): increase to 35%
  /// - Default: 25%
  static int reviewCountForBatch({
    required int totalDueCards,
    required int batchSize,
    int overdueCount = 0,
    FlowState flowState = FlowState.neutral,
  }) {
    // In flow state, minimize review interruptions
    if (flowState == FlowState.flow) {
      return totalDueCards.clamp(0, 1);
    }

    // Adaptive ratio based on overdue pressure
    double ratio = AppConstants.reviewInterleavingRatio;
    if (overdueCount > 20) {
      ratio = 0.40;
    } else if (overdueCount > 10) {
      ratio = 0.35;
    }

    final maxReviews = (batchSize * ratio).ceil();
    return totalDueCards.clamp(0, maxReviews);
  }

  /// Interleave [reviewQuestions] into [newQuestions].
  ///
  /// [isFirstBatch] applies a warm-up phase (new MC questions first).
  /// [currentStreak] protects hot streaks from being broken by hard reviews.
  static List<StudySessionQuestion> interleave({
    required List<StudySessionQuestion> newQuestions,
    required List<StudySessionQuestion> reviewQuestions,
    bool isFirstBatch = false,
    int currentStreak = 0,
    Random? random,
  }) {
    if (reviewQuestions.isEmpty) return List.of(newQuestions);
    if (newQuestions.isEmpty) return List.of(reviewQuestions);

    final rng = random ?? Random();
    final result = <StudySessionQuestion>[];
    final reviewQueue = List.of(reviewQuestions);
    final newQueue = List.of(newQuestions);

    // Phase 1: Warm-up — start with new MC questions to build momentum
    if (isFirstBatch) {
      final warmupCount = min(
        AppConstants.reviewWarmupNewQuestions,
        newQueue.length,
      );
      for (var i = 0; i < warmupCount; i++) {
        // Prefer MC questions for warm-up (easier entry)
        final mcIndex = newQueue.indexWhere(
          (q) => q.type == QuestionType.multipleChoice,
        );
        if (mcIndex >= 0) {
          result.add(newQueue.removeAt(mcIndex));
        } else {
          result.add(newQueue.removeAt(0));
        }
      }
    }

    // Phase 2: Variable-ratio interleaving
    var consecutiveReviews = 0;
    var consecutiveNew = 0;

    while (newQueue.isNotEmpty || reviewQueue.isNotEmpty) {
      final shouldReview = _shouldInsertReview(
        reviewsRemaining: reviewQueue.length,
        newRemaining: newQueue.length,
        consecutiveReviews: consecutiveReviews,
        consecutiveNew: consecutiveNew,
        currentStreak: currentStreak + result.length,
        random: rng,
      );

      if (shouldReview && reviewQueue.isNotEmpty) {
        final review = _pickDiverseQuestion(reviewQueue, result);
        result.add(review);
        consecutiveReviews++;
        consecutiveNew = 0;
      } else if (newQueue.isNotEmpty) {
        result.add(newQueue.removeAt(0));
        consecutiveNew++;
        consecutiveReviews = 0;
      } else {
        // Only reviews left
        result.add(reviewQueue.removeAt(0));
        consecutiveReviews++;
        consecutiveNew = 0;
      }
    }

    return result;
  }

  /// Weighted coin flip deciding whether to insert a review question.
  static bool _shouldInsertReview({
    required int reviewsRemaining,
    required int newRemaining,
    required int consecutiveReviews,
    required int consecutiveNew,
    required int currentStreak,
    required Random random,
  }) {
    if (reviewsRemaining == 0) return false;
    if (newRemaining == 0) return true;

    // Hard constraints
    if (consecutiveReviews >= AppConstants.maxConsecutiveReviewQuestions) {
      return false;
    }
    if (consecutiveNew >= AppConstants.maxConsecutiveNewQuestions) {
      return true;
    }

    // Streak protection: avoid breaking hot streaks (3+) with reviews
    if (currentStreak >= 3 && consecutiveNew < 2) {
      return false;
    }

    // Variable ratio: base probability adjusted by remaining counts
    final total = reviewsRemaining + newRemaining;
    var probability = reviewsRemaining / total;

    // Bias toward the target ratio
    probability = (probability + AppConstants.reviewInterleavingRatio) / 2;

    return random.nextDouble() < probability;
  }

  /// Pick a review question that differs in subtopic from the last question
  /// in [placed] (interleaving effect). Falls back to first available.
  static StudySessionQuestion _pickDiverseQuestion(
    List<StudySessionQuestion> queue,
    List<StudySessionQuestion> placed,
  ) {
    if (placed.isEmpty || queue.length <= 1) {
      return queue.removeAt(0);
    }

    final lastSubtopic = placed.last.subtopic;
    final diverseIndex = queue.indexWhere((q) => q.subtopic != lastSubtopic);

    if (diverseIndex >= 0) {
      return queue.removeAt(diverseIndex);
    }
    return queue.removeAt(0);
  }
}
