import 'dart:math';
import 'constants/constants.dart';

/// Result of SM-2 algorithm calculation.
class SM2Result {
  final double newEaseFactor;
  final int newInterval;
  final int newRepetitions;
  final DateTime nextReviewDate;
  final bool lapsed;

  const SM2Result({
    required this.newEaseFactor,
    required this.newInterval,
    required this.newRepetitions,
    required this.nextReviewDate,
    required this.lapsed,
  });
}

/// Implementation of the SM-2 spaced repetition algorithm.
///
/// The SM-2 algorithm was created by Piotr Wozniak and is used by
/// SuperMemo and Anki for scheduling review intervals.
class SM2Algorithm {
  static const double defaultEaseFactor = AppConstants.sm2DefaultEaseFactor;
  static const double minimumEaseFactor = AppConstants.sm2MinimumEaseFactor;
  static final Random _random = Random();

  /// Calculate the next review parameters based on SM-2 algorithm.
  ///
  /// [quality] - Rating 0-5 where:
  ///   0-2: Failure (card will be reset)
  ///   3: Correct with difficulty
  ///   4: Correct with hesitation
  ///   5: Perfect recall
  /// [easeFactor] - Current ease factor (default 2.5)
  /// [interval] - Current interval in days
  /// [repetitions] - Number of consecutive correct reviews
  static SM2Result calculate({
    required int quality,
    required double easeFactor,
    required int interval,
    required int repetitions,
  }) {
    // Clamp inputs to valid ranges (matches ReviewCard.fromJson validation)
    quality = quality.clamp(0, 5);
    easeFactor = easeFactor.clamp(minimumEaseFactor, 5.0);
    interval = interval.clamp(0, AppConstants.sm2MaxInterval);
    repetitions = repetitions.clamp(0, 10000);

    // Quality < 3 means failure - card lapses.
    // Note: standard SM-2 uses a formula that can drop EF sharply; we use a
    // gentler fixed -0.2 penalty to keep struggling learners from hitting the
    // minimum EF too quickly, which would make cards feel permanently "hard".
    if (quality < 3) {
      return SM2Result(
        newEaseFactor: max(minimumEaseFactor, easeFactor - 0.2),
        newInterval: 1, // Reset to 1 day
        newRepetitions: 0,
        nextReviewDate: _dateWithFuzz(1),
        lapsed: true,
      );
    }

    // Calculate new ease factor using SM-2 formula:
    // EF' = EF + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02))
    final q = quality;
    double newEF = easeFactor + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02));
    newEF = max(minimumEaseFactor, newEF);

    // Calculate new interval based on repetitions
    int newInterval;
    final newReps = repetitions + 1;

    if (repetitions == 0) {
      newInterval = 1;
    } else if (repetitions == 1) {
      newInterval = 6;
    } else {
      newInterval = (interval * easeFactor).round();
    }

    // Clamp to prevent interval explosion (38+ years with high ease factors)
    newInterval = min(newInterval, AppConstants.sm2MaxInterval);

    // Add fuzz to prevent card clustering
    newInterval = _addFuzz(newInterval);

    return SM2Result(
      newEaseFactor: newEF,
      newInterval: newInterval,
      newRepetitions: newReps,
      nextReviewDate: _dateWithFuzz(newInterval),
      lapsed: false,
    );
  }

  /// Add randomness to intervals to prevent clustering of reviews.
  static int _addFuzz(int interval) {
    if (interval < 2) return interval;

    if (interval < 7) {
      return interval + _random.nextInt(2); // 0-1 days fuzz
    }
    if (interval < 30) {
      return interval + _random.nextInt(5) - 2; // -2 to +2 days fuzz
    }
    return interval + _random.nextInt(9) - 4; // -4 to +4 days fuzz
  }

  /// Calculate next review date with optional slight time variation.
  /// Uses local time (DateTime.now) — all review scheduling is device-local.
  static DateTime _dateWithFuzz(int intervalDays) {
    final now = DateTime.now();
    // Add the interval days, review at start of day
    return DateTime(
      now.year,
      now.month,
      now.day + intervalDays,
    );
  }

  /// Map an answer result to a quality rating.
  ///
  /// Uses response time relative to average to determine quality for correct answers.
  /// [isCorrect] - Whether the answer was correct
  /// [responseTimeMs] - Time taken to answer in milliseconds
  /// [averageTimeMs] - Average response time for comparison (default 10000ms)
  static int qualityFromAnswer({
    required bool isCorrect,
    required int responseTimeMs,
    int averageTimeMs = AppConstants.responseTimeBaselineMs,
  }) {
    if (!isCorrect) {
      // Incorrect answers get quality 1 (recognized after seeing)
      return 1;
    }

    // For correct answers, judge quality by speed
    if (averageTimeMs <= 0) averageTimeMs = AppConstants.responseTimeBaselineMs;
    // Cap response time to prevent long pauses from skewing quality
    responseTimeMs = responseTimeMs.clamp(0, AppConstants.maxResponseTimeMs);
    final ratio = responseTimeMs / averageTimeMs;

    if (ratio < 0.5) return 5; // Very fast - perfect recall
    if (ratio < 1.5) return 4; // Normal speed - good recall
    return 3; // Slow - correct but with difficulty
  }

  /// Enhanced quality calculation with partial credit awareness.
  ///
  /// For correct answers, delegates to [qualityFromAnswer] (speed-based 3-5).
  /// For incorrect answers, uses [partialCredit] to distinguish between
  /// complete misses (quality 1) and near-misses (quality 2), enabling the
  /// SM-2 algorithm to schedule near-miss cards with a gentler penalty.
  static int qualityFromDetailedAnswer({
    required bool isCorrect,
    required int responseTimeMs,
    int averageTimeMs = AppConstants.responseTimeBaselineMs,
    double partialCredit = 0.0,
  }) {
    if (isCorrect) {
      return qualityFromAnswer(
        isCorrect: true,
        responseTimeMs: responseTimeMs,
        averageTimeMs: averageTimeMs,
      );
    }

    // For incorrect answers, nuanced quality 1-2 based on partial credit.
    // Quality 2 = "incorrect but seemed easy after seeing" — gentler EF penalty.
    if (partialCredit >= 0.5) return 2;
    return 1;
  }
}
