import 'dart:async';

import '../../../data/local/xp_repository.dart';
import '../../utils/date_utils.dart';
import '../platform/secure_clock.dart';

/// XP rewards for different actions
class XPRewards {
  static const int correctAnswer = 10;
  static const int correctAnswerExpert = 15;
  static const int correctAnswerAdvanced = 14;
  static const int correctAnswerIntermediate = 12;
  static const int perfectSession = 50;
  static const int firstSessionOfDay = 20;
  static const int dailyChallengeEasy = 25;
  static const int dailyChallengeMedium = 50;
  static const int dailyChallengeHard = 100;
  static const int streakBonusPerDay =
      5; // Multiplied by streak length (capped at 7)
}

/// Result of an XP calculation, used for UI animations
class XPGainResult {
  final int baseXP;
  final int streakBonus;
  final int difficultyBonus;
  final int perfectBonus;
  final int firstSessionBonus;
  final int milestoneBonus;
  final int totalXP;
  final int newTotalXP;
  final int previousLevel;
  final int newLevel;
  final bool leveledUp;

  XPGainResult({
    required this.baseXP,
    required this.streakBonus,
    required this.difficultyBonus,
    required this.perfectBonus,
    required this.firstSessionBonus,
    required this.milestoneBonus,
    required this.totalXP,
    required this.newTotalXP,
    required this.previousLevel,
    required this.newLevel,
  }) : leveledUp = newLevel > previousLevel;

  Map<String, dynamic> toJson() => {
        'baseXP': baseXP,
        'streakBonus': streakBonus,
        'difficultyBonus': difficultyBonus,
        'perfectBonus': perfectBonus,
        'firstSessionBonus': firstSessionBonus,
        'milestoneBonus': milestoneBonus,
        'totalXP': totalXP,
        'newTotalXP': newTotalXP,
        'previousLevel': previousLevel,
        'newLevel': newLevel,
        'leveledUp': leveledUp,
      };
}

/// User's XP data
class UserXPData {
  int totalXP;
  int totalXPEarned; // Lifetime XP (never decreases)
  DateTime? lastSessionDate;
  int sessionsToday;

  UserXPData({
    this.totalXP = 0,
    this.totalXPEarned = 0,
    this.lastSessionDate,
    this.sessionsToday = 0,
  });

  Map<String, dynamic> toJson() => {
        'totalXP': totalXP,
        'totalXPEarned': totalXPEarned,
        'lastSessionDate': lastSessionDate?.toIso8601String(),
        'sessionsToday': sessionsToday,
      };

  factory UserXPData.fromJson(Map<String, dynamic> json) => UserXPData(
        totalXP: (json['totalXP'] as num?)?.toInt() ?? 0,
        totalXPEarned: (json['totalXPEarned'] as num?)?.toInt() ?? 0,
        lastSessionDate: json['lastSessionDate'] != null
            ? DateTime.tryParse(json['lastSessionDate'].toString())
            : null,
        sessionsToday: (json['sessionsToday'] as num?)?.toInt() ?? 0,
      );
}

abstract class IXPService {
  void Function()? get onDataChanged;
  set onDataChanged(void Function()? callback);

  UserXPData get xpData;
  int get totalXP;
  int get currentLevel;
  String get currentLevelTitle;
  int get xpForCurrentLevel;
  int get xpForNextLevel;
  double get progressToNextLevel;

  int getLevelForXP(int xp);
  int getXPRequiredForLevel(int level);
  String getLevelTitle(int level);
  Future<XPGainResult> awardSessionXP({
    required int correctAnswers,
    required int totalQuestions,
    required String difficulty,
    required int currentStreak,
    int? milestoneBonus,
    double bingeMultiplier = 1.0,
  });
  Future<XPGainResult> awardChallengeXP({
    required int xpReward,
  });
  Future<void> loadFromCloud(Map<String, dynamic> json);
  // Lifecycle
  Future<void> init();
}

class XPService implements IXPService {
  UserXPData? _xpData;
  bool _initialized = false;
  Completer<void>? _initCompleter;

  /// Local-only session date for first-session-of-day check.
  /// Not synced — prevents cloud sync from affecting the bonus.
  DateTime? _lastLocalSessionDate;

  /// Callback for cloud sync — called after every local save.
  @override
  void Function()? onDataChanged;

  final XPRepository _repository;

  /// Level thresholds - exponential growth
  /// Level 1: 0 XP
  /// Level 2: 100 XP
  /// Level 3: 250 XP
  /// etc.
  static const List<int> levelThresholds = [
    0, // Level 1
    100, // Level 2
    250, // Level 3
    500, // Level 4
    1000, // Level 5
    2000, // Level 6
    4000, // Level 7
    7000, // Level 8
    11000, // Level 9
    16000, // Level 10
    22000, // Level 11
    30000, // Level 12
    40000, // Level 13
    52000, // Level 14
    66000, // Level 15
    82000, // Level 16
    100000, // Level 17
    125000, // Level 18
    155000, // Level 19
    190000, // Level 20
    // Beyond level 20: each level is previous + 40000
  ];

  /// Level title translation keys for display
  static const List<String> levelTitles = [
    'xp_level_newcomer', // 1
    'xp_level_student', // 2
    'xp_level_learner', // 3
    'xp_level_apprentice', // 4
    'xp_level_scholar', // 5
    'xp_level_achiever', // 6
    'xp_level_expert', // 7
    'xp_level_master', // 8
    'xp_level_grandmaster', // 9
    'xp_level_legend', // 10
    'xp_level_mythic', // 11
    'xp_level_transcendent', // 12
    'xp_level_enlightened', // 13
    'xp_level_sage', // 14
    'xp_level_oracle', // 15
    'xp_level_visionary', // 16
    'xp_level_luminary', // 17
    'xp_level_paragon', // 18
    'xp_level_titan', // 19
    'xp_level_apex', // 20
  ];

  final ISecureClock _clock;

  XPService({required ISecureClock clock, XPRepository? repository})
      : _clock = clock,
        _repository = repository ?? XPRepository();

  @override
  Future<void> init() async {
    if (_initialized) return;

    // Prevent concurrent init() calls from loading data twice
    final existing = _initCompleter;
    if (existing != null) {
      await existing.future;
      return;
    }

    final completer = Completer<void>();
    _initCompleter = completer;

    try {
      _repository.onDataChanged = () => onDataChanged?.call();
      _xpData = await _repository.load();
      _lastLocalSessionDate = _xpData?.lastSessionDate;
      _initialized = true;
      completer.complete();
    } catch (e) {
      _initCompleter = null; // Allow retry on error
      completer.completeError(e);
      rethrow;
    }
  }

  @override
  UserXPData get xpData {
    assert(_initialized, 'XPService.xpData accessed before init()');
    return _xpData ?? UserXPData();
  }

  @override
  int get totalXP => xpData.totalXP;
  @override
  int get currentLevel => getLevelForXP(totalXP);
  @override
  String get currentLevelTitle => getLevelTitle(currentLevel);
  @override
  int get xpForCurrentLevel => getXPRequiredForLevel(currentLevel);
  @override
  int get xpForNextLevel => getXPRequiredForLevel(currentLevel + 1);
  @override
  double get progressToNextLevel {
    final currentLevelXP = xpForCurrentLevel;
    final nextLevelXP = xpForNextLevel;
    final xpIntoLevel = totalXP - currentLevelXP;
    final xpNeeded = nextLevelXP - currentLevelXP;
    return xpNeeded > 0 ? xpIntoLevel / xpNeeded : 1.0;
  }

  /// Get the level for a given XP amount
  @override
  int getLevelForXP(int xp) {
    // Check if beyond defined thresholds (level 20+)
    if (xp >= levelThresholds.last) {
      int level = levelThresholds.length; // Start at level 20
      int threshold = levelThresholds.last + 40000; // Level 21 starts here
      const maxLevel = 1000;
      while (xp >= threshold && level < maxLevel) {
        level++;
        threshold += 40000; // Each level beyond 20 needs 40k more
      }
      return level;
    }

    // Within defined thresholds
    for (int i = levelThresholds.length - 1; i >= 0; i--) {
      if (xp >= levelThresholds[i]) {
        return i + 1;
      }
    }
    return 1; // Fallback
  }

  /// Get XP required to reach a specific level
  @override
  int getXPRequiredForLevel(int level) {
    if (level <= 0) return 0;
    if (level <= levelThresholds.length) {
      return levelThresholds[level - 1];
    }
    // Beyond defined thresholds
    int threshold = levelThresholds.last;
    for (int i = levelThresholds.length; i < level; i++) {
      threshold += 40000;
    }
    return threshold;
  }

  /// Get the title for a given level
  @override
  String getLevelTitle(int level) {
    if (level <= 0) return levelTitles[0];
    if (level <= levelTitles.length) {
      return levelTitles[level - 1];
    }
    return 'xp_level_apex_n';
  }

  /// Check if this is the first session of the day.
  /// Uses local-only date to prevent cloud sync from affecting the bonus.
  bool _isFirstSessionOfDay() {
    final lastDate = _lastLocalSessionDate ?? _xpData?.lastSessionDate;
    if (lastDate == null) return true;

    // Use timezone-safe date comparison
    return !AppDateUtils.isSameDay(lastDate, _clock.now());
  }

  /// Calculate progressive streak bonus with diminishing returns.
  ///
  /// Tiers:
  /// - Days 1-7: 5 XP per day (max 35 XP)
  /// - Days 8-30: 3 XP per day (additional 69 XP, total 104)
  /// - Days 31-100: 2 XP per day (additional 140 XP, total 244)
  /// - Days 100+: 1 XP per day (uncapped)
  ///
  /// Examples:
  /// - 7-day streak: 35 XP (same as before)
  /// - 30-day streak: 104 XP
  /// - 100-day streak: 244 XP
  /// - 365-day streak: 509 XP
  int _calculateProgressiveStreakBonus(int currentStreak) {
    if (currentStreak <= 0) return 0;

    int bonus = 0;

    // Tier 1: Days 1-7 → 5 XP/day
    final tier1Days = currentStreak.clamp(0, 7);
    bonus += tier1Days * 5;

    // Tier 2: Days 8-30 → 3 XP/day
    if (currentStreak > 7) {
      final tier2Days = currentStreak.clamp(0, 30) - 7;
      bonus += tier2Days * 3;
    }

    // Tier 3: Days 31-100 → 2 XP/day
    if (currentStreak > 30) {
      final tier3Days = currentStreak.clamp(0, 100) - 30;
      bonus += tier3Days * 2;
    }

    // Tier 4: Days 100+ → 1 XP/day
    if (currentStreak > 100) {
      final tier4Days = currentStreak - 100;
      bonus += tier4Days * 1;
    }

    return bonus;
  }

  /// Calculate and award XP for a completed session
  @override
  Future<XPGainResult> awardSessionXP({
    required int correctAnswers,
    required int totalQuestions,
    required String difficulty,
    required int currentStreak,
    int? milestoneBonus,
    double bingeMultiplier = 1.0,
  }) async {
    await init();

    // Ensure xpData is available after init
    final data = _xpData;
    if (data == null) {
      throw StateError('XP data not initialized');
    }

    final previousLevel = currentLevel;

    // Calculate base XP from correct answers
    int baseXP = 0;
    int perAnswerXP = XPRewards.correctAnswer;

    // Difficulty bonus per answer
    if (difficulty == 'Expert') {
      perAnswerXP = XPRewards.correctAnswerExpert;
    } else if (difficulty == 'Advanced') {
      perAnswerXP = XPRewards.correctAnswerAdvanced;
    } else if (difficulty == 'Intermediate' || difficulty == 'Adult') {
      perAnswerXP = XPRewards.correctAnswerIntermediate;
    }

    baseXP = (correctAnswers * perAnswerXP * bingeMultiplier).round();
    int difficultyBonus =
        correctAnswers * (perAnswerXP - XPRewards.correctAnswer);

    // Progressive streak bonus with diminishing returns (no hard cap)
    int streakBonus = _calculateProgressiveStreakBonus(currentStreak);

    // Perfect session bonus
    int perfectBonus = 0;
    if (totalQuestions >= 5 && correctAnswers == totalQuestions) {
      perfectBonus = XPRewards.perfectSession;
    }

    // Capture pre-mutation values for rollback on save failure
    final prevTotalXP = data.totalXP;
    final prevTotalXPEarned = data.totalXPEarned;
    final prevLastSession = data.lastSessionDate;
    final prevSessionsToday = data.sessionsToday;

    // First session of day bonus
    int firstSessionBonus = 0;
    if (_isFirstSessionOfDay()) {
      firstSessionBonus = XPRewards.firstSessionOfDay;
      data.sessionsToday = 0;
    }
    data.sessionsToday++;

    // Milestone bonus (from streak milestones)
    final int actualMilestoneBonus = milestoneBonus ?? 0;

    // Calculate total (capped to prevent gaming)
    int totalGainedXP = (baseXP +
        streakBonus +
        perfectBonus +
        firstSessionBonus +
        actualMilestoneBonus).clamp(0, 2000);

    // Update XP
    data.totalXP += totalGainedXP;
    data.totalXPEarned += totalGainedXP;
    final sessionTime = _clock.now();
    data.lastSessionDate = sessionTime;
    _lastLocalSessionDate = sessionTime;

    try {
      await _repository.save(_xpData!);
    } catch (e) {
      // Rollback in-memory state so retries don't double-award
      data.totalXP = prevTotalXP;
      data.totalXPEarned = prevTotalXPEarned;
      data.lastSessionDate = prevLastSession;
      data.sessionsToday = prevSessionsToday;
      _lastLocalSessionDate = prevLastSession;
      rethrow;
    }

    return XPGainResult(
      baseXP: baseXP - difficultyBonus, // Base without difficulty
      streakBonus: streakBonus,
      difficultyBonus: difficultyBonus,
      perfectBonus: perfectBonus,
      firstSessionBonus: firstSessionBonus,
      milestoneBonus: actualMilestoneBonus,
      totalXP: totalGainedXP,
      newTotalXP: data.totalXP,
      previousLevel: previousLevel,
      newLevel: currentLevel,
    );
  }

  /// Award XP for completing a daily challenge.
  /// Uses the challenge's own xpReward value for consistency with the UI.
  @override
  Future<XPGainResult> awardChallengeXP({
    required int xpReward,
  }) async {
    await init();

    // Ensure xpData is available after init
    final data = _xpData;
    if (data == null) {
      throw StateError('XP data not initialized');
    }

    final previousLevel = currentLevel;

    final xpGain = xpReward.clamp(0, XPRewards.dailyChallengeHard);

    // Capture pre-mutation values for rollback on save failure
    final prevTotalXP = data.totalXP;
    final prevTotalXPEarned = data.totalXPEarned;

    data.totalXP += xpGain;
    data.totalXPEarned += xpGain;

    try {
      await _repository.save(_xpData!);
    } catch (e) {
      data.totalXP = prevTotalXP;
      data.totalXPEarned = prevTotalXPEarned;
      rethrow;
    }

    return XPGainResult(
      baseXP: xpGain,
      streakBonus: 0,
      difficultyBonus: 0,
      perfectBonus: 0,
      firstSessionBonus: 0,
      milestoneBonus: 0,
      totalXP: xpGain,
      newTotalXP: data.totalXP,
      previousLevel: previousLevel,
      newLevel: currentLevel,
    );
  }

  /// Load merged data from cloud sync. Replaces local XP data and persists.
  @override
  Future<void> loadFromCloud(Map<String, dynamic> json) async {
    await init();
    _xpData = UserXPData.fromJson(json);
    await _repository.save(_xpData!);
  }

}
