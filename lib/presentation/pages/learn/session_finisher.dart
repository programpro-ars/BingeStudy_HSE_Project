import 'package:flutter/widgets.dart';

import '../../../core/services/exam/exam_facade.dart';
import '../../../core/services/platform/platform_facade.dart';
import '../../../core/services/progress/achievement_service.dart';
import '../../../core/services/progress/daily_challenge_service.dart';
import '../../../core/services/progress/statistics_service.dart';
import '../../../core/services/progress/xp_service.dart';
import '../../../core/utils/error_handler.dart';
import '../../../domain/entities/exam.dart';
import '../../../domain/usecases/analyze_study_session_usecase.dart';
import 'learn_page_state.dart';

/// Handles session completion: analysis, statistics recording, XP, and achievements.
///
/// Extracted from [LearnPageController] to isolate session-finish logic.
class SessionFinisher {
  final LearnPageState Function() _getState;
  final void Function(LearnPageState) _setState;
  final AnalyzeStudySessionUseCase _analyzeSession;
  final VoidCallback _notifyQuizState;
  final String Function() _getDifficulty;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final Exam? examContext;
  final TextEditingController topicController;
  final void Function(XPGainResult)? onXPGained;
  final void Function(List<Achievement>)? onAchievementsUnlocked;
  final VoidCallback? onStatsRecorded;
  final Future<void> Function()? flushPendingRecords;

  /// Incremented on each finish/cancel/dispose to detect stale async completions.
  int _sessionGeneration = 0;

  // Injected services
  final IStatisticsService _statisticsService;
  final IXPService _xpService;
  final ISoundService _soundService;
  final IHapticService _hapticService;
  final IDailyChallengeService _dailyChallengeService;
  final IExamService _examService;

  SessionFinisher({
    required LearnPageState Function() getState,
    required void Function(LearnPageState) setState,
    required AnalyzeStudySessionUseCase analyzeSession,
    required VoidCallback notifyQuizState,
    required String Function() getDifficulty,
    required this.soundEnabled,
    required this.hapticsEnabled,
    required this.examContext,
    required this.topicController,
    required IStatisticsService statisticsService,
    required IXPService xpService,
    required ISoundService soundService,
    required IHapticService hapticService,
    required IDailyChallengeService dailyChallengeService,
    required IExamService examService,
    this.onXPGained,
    this.onAchievementsUnlocked,
    this.onStatsRecorded,
    this.flushPendingRecords,
  })  : _getState = getState,
        _setState = setState,
        _analyzeSession = analyzeSession,
        _notifyQuizState = notifyQuizState,
        _getDifficulty = getDifficulty,
        _statisticsService = statisticsService,
        _xpService = xpService,
        _soundService = soundService,
        _hapticService = hapticService,
        _dailyChallengeService = dailyChallengeService,
        _examService = examService;

  LearnPageState get state => _getState();

  void _update(LearnPageState s) => _setState(s);

  /// Finish the study session: record stats, award XP, check achievements.
  ///
  /// When [skipAnalysis] is true, the AI skill analysis is skipped (used for
  /// auto-finish on dispose/lifecycle where the user won't see results).
  /// Invalidate any in-flight async work from a previous session.
  /// Called by [LearnPageController.resetSession] before clearing state.
  /// Invalidate any in-flight async work (called on dispose/reset).
  void cancelPendingAsync() {
    _sessionGeneration++;
  }

  void finishSession({bool skipAnalysis = false}) {
    if (state.session.isStudySessionFinished) return; // idempotent
    _sessionGeneration++;
    _update(state.copyWith(isStudySessionFinished: true));
    _notifyQuizState();

    // NOTE: Session is recorded for the ad gate counter in SessionManager
    // when questions are successfully loaded — not here — to prevent users
    // from bypassing the gate by navigating away without pressing Finish.

    if (!skipAnalysis) {
      _analyzeSkills();
    }
    _recordStatistics();
  }

  Future<void> _analyzeSkills() async {
    if (state.history.userAnswerIndices.isEmpty) return;
    final gen = _sessionGeneration;

    _update(state.copyWith(isAnalyzing: true));

    final endIndex =
        state.history.userAnswerIndices.length.clamp(0, state.session.questions.length);
    final answeredQuestions = state.session.questions.sublist(0, endIndex);
    final answerIndices = state.history.userAnswerIndices.sublist(0, endIndex);
    final analysisResults = await ErrorHandler.tryAsync(
      () => _analyzeSession(
        state.difficulty.activeTopics.isNotEmpty
            ? state.difficulty.activeTopics.join('|')
            : topicController.text,
        answeredQuestions,
        answerIndices,
      ),
      tag: 'SessionFinisher',
      operation: 'Analyzing study session skills',
    );

    // Session was reset while analysis was in flight — discard results
    if (_sessionGeneration != gen) return;

    if (analysisResults != null) {
      _update(state.copyWith(analysisResults: analysisResults));
    } else {
      _update(state.copyWith(errorMessage: 'Analysis failed'));
    }
    _update(state.copyWith(isAnalyzing: false));
  }

  Future<void> _recordStatistics() async {
    if (state.history.userAnswerIndices.isEmpty) return;
    final gen = _sessionGeneration;

    // Ensure all pending SRS/roadmap writes have landed before recording stats
    await flushPendingRecords?.call();
    if (_sessionGeneration != gen) return;

    final previousStats = AchievementService.createStatsSnapshot(
      _statisticsService.stats,
    );

    int totalMilestoneBonus = 0;

    // Capture streak BEFORE recordSession() which may increment it,
    // so XP streak bonus reflects the streak the user had before this session.
    final currentStreak = _statisticsService.stats.currentStreak;

    // Record one session for global stats (totalSessions, streak, etc.)
    final topic = state.difficulty.activeTopics.isNotEmpty
        ? state.difficulty.activeTopics.first
        : topicController.text;
    // Use answerHistory (actual validation results) instead of state.score,
    // which is inflated for written answers (practice-friendly display score).
    // Exclude skipped questions (-2 markers) from totals.
    final actualCorrect = state.actualCorrect;
    final actualAnswered = state.actualAnswered;
    final result = await _statisticsService.recordSession(
      topic: topic,
      totalQuestions: actualAnswered,
      correctAnswers: actualCorrect,
      difficulty: _getDifficulty(),
    );
    if (result.milestoneXPBonus != null) {
      totalMilestoneBonus = result.milestoneXPBonus!;
    }
    if (result.milestone != null) {
      if (soundEnabled) await _soundService.streakMilestone();
      if (hapticsEnabled) {
        await _hapticService.streakMilestone(result.milestone!);
      }
    }

    // For multi-topic sessions, record per-topic breakdowns separately
    // to avoid inflating global counters (totalSessions, perfectSessions, etc.)
    // Exclude the first topic since recordSession() already updated it.
    if (state.history.topicAnswerHistory.length > 1) {
      final remainingTopics = Map<String, List<bool>>.from(state.history.topicAnswerHistory)
        ..remove(topic);
      if (remainingTopics.isNotEmpty) {
        await _statisticsService.updateTopicStats(
          topicAnswerHistory: remainingTopics,
        );
      }
    }

    // Combine streak milestone bonus with mid-session milestone bonus
    final combinedMilestoneBonus = totalMilestoneBonus + state.binge.midSessionBonusXP;

    // Award XP (binge multiplier applied to base XP)
    final xpResult = await _xpService.awardSessionXP(
      correctAnswers: actualCorrect,
      totalQuestions: actualAnswered,
      difficulty: _getDifficulty(),
      currentStreak: currentStreak,
      milestoneBonus: combinedMilestoneBonus > 0 ? combinedMilestoneBonus : null,
      bingeMultiplier: state.binge.bingeMultiplier,
    );

    if (xpResult.totalXP > 0) {
      onXPGained?.call(xpResult);
    }

    // Play exactly ONE completion sound to avoid overlapping audio.
    // Priority: levelUp > sessionComplete (skip xpGain during finish).
    if (xpResult.leveledUp) {
      if (hapticsEnabled) _hapticService.levelUp();
      if (soundEnabled) _soundService.levelUp();
    } else {
      if (hapticsEnabled) _hapticService.sessionComplete();
      if (soundEnabled) _soundService.sessionComplete();
    }

    // Daily challenge progress (use actual validation results, not inflated score)
    final isPerfect = actualAnswered >= 5 && actualCorrect == actualAnswered;
    if (isPerfect) {
      if (hapticsEnabled) _hapticService.perfectSession();
    }

    final completedChallenges =
        await _dailyChallengeService.recordSessionCompletion(
      questionsAnswered: actualAnswered,
      correctAnswers: actualCorrect,
      isPerfect: isPerfect,
    );

    for (final challenge in completedChallenges) {
      await _xpService
          .awardChallengeXP(xpReward: challenge.xpReward);
    }

    // Check achievements
    final currentStats = _statisticsService.stats;
    final newAchievements = AchievementService.checkForNewAchievements(
      previousStats: previousStats,
      currentStats: currentStats,
    );

    if (newAchievements.isNotEmpty) {
      // Delay achievement notifications so their sounds don't overlap
      // with the completion sound above.
      await Future.delayed(const Duration(milliseconds: 1500));
      onAchievementsUnlocked?.call(newAchievements);
    }

    // Record exam session
    if (examContext != null) {
      await _examService.recordStudySession(examContext!.id);
    }

    // Notify listeners that stats have been recorded so providers can refresh
    onStatsRecorded?.call();
  }
}
