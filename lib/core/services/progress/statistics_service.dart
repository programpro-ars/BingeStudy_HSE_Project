import 'dart:async';

import '../../../data/local/statistics_repository.dart';
import '../../constants/constants.dart';
import '../../utils/date_utils.dart';
import '../platform/logger_service.dart';
import '../platform/platform_facade.dart';
import '../platform/secure_clock.dart';
import 'statistics_models.dart';

export 'statistics_models.dart';

abstract class IStatisticsService {
  void Function()? get onDataChanged;
  set onDataChanged(void Function()? callback);

  UserStatistics get stats;

  Future<UserStatistics> getStats();
  Future<SessionRecordResult> recordSession({
    required String topic,
    required int totalQuestions,
    required int correctAnswers,
    required String difficulty,
  });
  Future<void> updateTopicStats({
    required Map<String, List<bool>> topicAnswerHistory,
  });
  Future<void> loadFromCloud(Map<String, dynamic> json);

  // Lifecycle
  Future<void> init();
}

class StatisticsService implements IStatisticsService {
  UserStatistics? _stats;
  bool _initialized = false;
  Completer<void>? _initCompleter;

  /// Callback for cloud sync — called after every local save.
  @override
  void Function()? onDataChanged;

  final INotificationService _notificationService;
  final IAnalyticsService _analyticsService;
  final StatisticsRepository _repository;

  final ISecureClock _clock;

  StatisticsService({
    required INotificationService notificationService,
    required IAnalyticsService analyticsService,
    required ISecureClock clock,
    StatisticsRepository? repository,
  })  : _notificationService = notificationService,
        _analyticsService = analyticsService,
        _clock = clock,
        _repository = repository ?? StatisticsRepository();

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
      _repository.onDataChanged = () => onDataChanged?.call();
      _stats = await _repository.load();
      _initialized = true;
      completer.complete();
    } catch (e) {
      completer.completeError(e);
      _initCompleter = null; // Allow retry on error
      rethrow;
    }
  }

  /// Synchronous stats access - returns current state or empty stats.
  /// For guaranteed loaded stats, use [getStats()] instead.
  @override
  UserStatistics get stats {
    return _stats ?? UserStatistics();
  }

  /// Async stats access - ensures stats are loaded from disk first.
  @override
  Future<UserStatistics> getStats() async {
    await init();
    return _stats!;
  }

  /// Records a study session and updates statistics.
  ///
  /// Returns [SessionRecordResult] with streak info and any milestone reached.
  /// Streak only updates if [totalQuestions] >= [minQuestionsForStreakCredit].
  @override
  Future<SessionRecordResult> recordSession({
    required String topic,
    required int totalQuestions,
    required int correctAnswers,
    required String difficulty,
  }) async {
    await init();

    final now = _clock.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final previousStreak = _stats!.currentStreak;
    bool streakUpdated = false;

    // Security: Validate time to prevent clock manipulation (backward AND forward)
    bool timeIsValid = true;
    if (_stats!.lastSessionDate != null) {
      final timeSinceLastSession = now.difference(_stats!.lastSessionDate!);

      // Reject if current time is before last session (backward manipulation)
      // Use a small grace period (30 seconds) to account for minor clock drift
      if (timeSinceLastSession.isNegative &&
          timeSinceLastSession.abs() > const Duration(seconds: 30)) {
        logger.warning(
          'Suspicious backward time detected: now=$now, lastSession=${_stats!.lastSessionDate}',
          tag: 'StatisticsService',
        );
        timeIsValid = false;
      }
    }

    // If time anomaly detected, reject the entire session to prevent gaming
    if (!timeIsValid || (_clock.hasTimeAnomaly && !_clock.isVerified)) {
      if (_clock.hasTimeAnomaly) {
        logger.warning(
          'Session rejected: time anomaly detected and clock unverified',
          tag: 'StatisticsService',
        );
      }
      return SessionRecordResult(
        previousStreak: previousStreak,
        newStreak: _stats!.currentStreak,
        streakUpdated: false,
        milestone: null,
        milestoneXPBonus: null,
      );
    }

    // Update totals
    _stats!.totalSessions++;
    _stats!.totalQuestions += totalQuestions;
    _stats!.totalCorrect += correctAnswers;

    // Update daily question counter (independent of recentSessions cap)
    if (_stats!.questionsTodayDate == null ||
        !AppDateUtils.isSameDay(_stats!.questionsTodayDate!, today)) {
      _stats!.questionsToday = 0;
      _stats!.questionsTodayDate = today;
    }
    _stats!.questionsToday += totalQuestions;

    // Track perfect sessions (100% accuracy with at least 5 questions to be meaningful)
    if (totalQuestions >= 5 && correctAnswers == totalQuestions) {
      _stats!.perfectSessions++;
    }

    // Determine if session qualifies for streak credit
    final countsForStreak = totalQuestions >= minQuestionsForStreakCredit;

    // Update streak only if session qualifies
    if (countsForStreak) {
      if (_stats!.lastSessionDate != null) {
        final lastDate =
            AppDateUtils.normalizeToMidnight(_stats!.lastSessionDate!);
        final diff = AppDateUtils.daysBetween(lastDate, today);

        if (diff == 1) {
          // Consecutive day - increment streak
          _stats!.currentStreak++;
          streakUpdated = true;
        } else if (diff > 1) {
          // Streak broken - reset to 1
          _stats!.currentStreak = 1;
          streakUpdated = true;
        } else if (diff == 0) {
          // Same day - no change to streak count, but mark as studied today
          streakUpdated = false;
        } else if (diff < 0) {
          // Date went backwards (shouldn't happen with timeIsValid check, but safety)
          logger.warning(
            'Negative day difference detected: $diff',
            tag: 'StatisticsService',
          );
        }
      } else {
        // First session ever
        _stats!.currentStreak = 1;
        streakUpdated = true;
      }

      if (_stats!.currentStreak > _stats!.longestStreak) {
        _stats!.longestStreak = _stats!.currentStreak;
      }
    }

    _stats!.lastSessionDate = now;

    // Check for streak milestone
    int? milestone;
    int? milestoneBonus;
    if (streakUpdated) {
      milestone = _checkStreakMilestone(previousStreak, _stats!.currentStreak);
      if (milestone != null) {
        milestoneBonus = streakMilestoneXPBonus[milestone];
      }
    }

    // Update topic stats
    if (!_stats!.topicStats.containsKey(topic)) {
      _stats!.topicStats[topic] = TopicStats(topic: topic);
    }
    final topicStat = _stats!.topicStats[topic];
    if (topicStat != null) {
      topicStat.totalQuestions += totalQuestions;
      topicStat.correctAnswers += correctAnswers;
      topicStat.sessionCount++;
    }

    // Add to recent sessions (keep last N sessions)
    _stats!.recentSessions.insert(
        0,
        SessionRecord(
          timestamp: now,
          topic: topic,
          totalQuestions: totalQuestions,
          correctAnswers: correctAnswers,
          difficulty: difficulty,
        ));
    if (_stats!.recentSessions.length > AppConstants.maxRecentSessions) {
      _stats!.recentSessions.removeRange(
        AppConstants.maxRecentSessions,
        _stats!.recentSessions.length,
      );
    }

    final statsSnapshot = _stats!;
    await _repository.save(statsSnapshot);

    // Mark studied today to cancel streak reminder
    await _notificationService.markStudiedToday();

    // Track analytics
    final accuracy = totalQuestions > 0 ? correctAnswers / totalQuestions : 0.0;
    _analyticsService.trackStudySessionCompleted(
      topic: topic,
      difficulty: difficulty,
      totalQuestions: totalQuestions,
      correctAnswers: correctAnswers,
      accuracy: accuracy,
    );

    return SessionRecordResult(
      previousStreak: previousStreak,
      newStreak: _stats!.currentStreak,
      streakUpdated: streakUpdated,
      milestone: milestone,
      milestoneXPBonus: milestoneBonus,
    );
  }

  /// Check if a streak milestone was just reached.
  /// Returns the milestone value if crossed, null otherwise.
  int? _checkStreakMilestone(int previousStreak, int newStreak) {
    for (final milestone in streakMilestones) {
      if (previousStreak < milestone && newStreak >= milestone) {
        return milestone;
      }
    }
    return null;
  }

  /// Update per-topic stats only (no global counters, streak, or session tracking).
  /// Used after [recordSession] for multi-topic sessions to record individual
  /// topic breakdowns without inflating global session counts.
  @override
  Future<void> updateTopicStats({
    required Map<String, List<bool>> topicAnswerHistory,
  }) async {
    await init();

    for (final entry in topicAnswerHistory.entries) {
      final topic = entry.key;
      final answers = entry.value;
      if (answers.isEmpty) continue;

      if (!_stats!.topicStats.containsKey(topic)) {
        _stats!.topicStats[topic] = TopicStats(topic: topic);
      }
      final topicStat = _stats!.topicStats[topic]!;
      topicStat.totalQuestions += answers.length;
      topicStat.correctAnswers += answers.where((a) => a).length;
      topicStat.sessionCount++;
    }

    await _repository.save(_stats!);
  }

  /// Load merged data from cloud sync. Replaces local stats and persists.
  @override
  Future<void> loadFromCloud(Map<String, dynamic> json) async {
    await init();
    _stats = UserStatistics.fromJson(json);
    await _repository.save(_stats!);
  }
}
