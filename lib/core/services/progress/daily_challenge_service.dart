import 'dart:async';
import 'dart:math';
import '../../../data/local/daily_challenge_repository.dart';
import '../../utils/date_utils.dart';
import '../platform/secure_clock.dart';

/// Challenge difficulty levels
enum ChallengeDifficulty {
  easy,
  medium,
  hard,
}

/// Types of challenges that can be generated
enum ChallengeType {
  questionsAnswered, // Answer X questions
  correctAnswers, // Get X correct answers
  perfectSession, // Complete a perfect session
  accuracyChallenge, // Maintain X% accuracy over Y questions
  streakMaintain, // Study today to maintain streak
  sessionCount, // Complete X study sessions
  topicExploration, // Study X different topics
}

/// A single daily challenge
class DailyChallenge {
  final String id;
  final String titleKey; // Translation key for title
  final String descriptionKey; // Translation key for description
  final ChallengeType type;
  final ChallengeDifficulty difficulty;
  final int target;
  int progress;
  final int xpReward;
  final DateTime createdAt;
  bool isCompleted;
  DateTime? completedAt;

  DailyChallenge({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.type,
    required this.difficulty,
    required this.target,
    this.progress = 0,
    required this.xpReward,
    required this.createdAt,
    this.isCompleted = false,
    this.completedAt,
  });

  double get progressPercent =>
      target > 0 ? (progress / target).clamp(0.0, 1.0) : 0.0;

  /// Get translated title using the provided translation function
  String title([String Function(String)? t]) {
    if (t == null) return _fallbackTitle;
    return t(titleKey);
  }

  /// Get translated description using the provided translation function
  String description([String Function(String)? t]) {
    if (t == null) return _fallbackDescription;
    final translated = t(descriptionKey);
    // Replace {n} placeholder with target value
    return translated.replaceAll('{n}', target.toString());
  }

  // Fallback values when no translation function is provided
  String get _fallbackTitle {
    switch (titleKey) {
      case 'challenge_warm_up':
        return 'Warm Up';
      case 'challenge_quick_win':
        return 'Quick Win';
      case 'challenge_get_going':
        return 'Get Going';
      case 'challenge_keep_rolling':
        return 'Keep Rolling';
      case 'challenge_sharp_mind':
        return 'Sharp Mind';
      case 'challenge_double_up':
        return 'Double Up';
      case 'challenge_power_hour':
        return 'Power Hour';
      case 'challenge_ace_it':
        return 'Ace It';
      case 'challenge_flawless':
        return 'Flawless';
      default:
        return titleKey;
    }
  }

  String get _fallbackDescription {
    switch (descriptionKey) {
      case 'challenge_answer_n':
        return 'Answer $target questions';
      case 'challenge_get_n_right':
        return 'Get $target right';
      case 'challenge_start_session':
        return 'Start a session';
      case 'challenge_complete_n_sessions':
        return 'Complete $target sessions';
      case 'challenge_perfect_session':
        return 'Score 100% in a session';
      default:
        return descriptionKey;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'titleKey': titleKey,
        'descriptionKey': descriptionKey,
        'type': type.name,
        'difficulty': difficulty.name,
        'target': target,
        'progress': progress,
        'xpReward': xpReward,
        'createdAt': createdAt.toIso8601String(),
        'isCompleted': isCompleted,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory DailyChallenge.fromJson(Map<String, dynamic> json) => DailyChallenge(
        id: json['id'] as String? ?? '',
        titleKey: json['titleKey'] ?? json['title'] ?? 'challenge_warm_up',
        descriptionKey: json['descriptionKey'] ??
            json['description'] ??
            'challenge_answer_n',
        type: ChallengeType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => ChallengeType.questionsAnswered,
        ),
        difficulty: ChallengeDifficulty.values.firstWhere(
          (e) => e.name == json['difficulty'],
          orElse: () => ChallengeDifficulty.easy,
        ),
        target: (json['target'] as num?)?.toInt() ?? 1,
        progress: (json['progress'] as num?)?.toInt() ?? 0,
        xpReward: (json['xpReward'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
        isCompleted: json['isCompleted'] ?? false,
        completedAt: json['completedAt'] != null
            ? DateTime.tryParse(json['completedAt'].toString())
            : null,
      );
}

/// Daily challenges data container
class DailyChallengesData {
  List<DailyChallenge> challenges;
  DateTime lastGeneratedDate;
  int totalChallengesCompleted;
  int consecutiveDaysCompleted;

  DailyChallengesData({
    List<DailyChallenge>? challenges,
    DateTime? lastGeneratedDate,
    this.totalChallengesCompleted = 0,
    this.consecutiveDaysCompleted = 0,
  })  : challenges = challenges ?? [],
        lastGeneratedDate = lastGeneratedDate ?? DateTime(2000);

  Map<String, dynamic> toJson() => {
        'challenges': challenges.map((c) => c.toJson()).toList(),
        'lastGeneratedDate': lastGeneratedDate.toIso8601String(),
        'totalChallengesCompleted': totalChallengesCompleted,
        'consecutiveDaysCompleted': consecutiveDaysCompleted,
      };

  factory DailyChallengesData.fromJson(Map<String, dynamic> json) {
    final challengesList = <DailyChallenge>[];
    if (json['challenges'] != null) {
      for (final c in json['challenges']) {
        challengesList.add(DailyChallenge.fromJson(c));
      }
    }
    return DailyChallengesData(
      challenges: challengesList,
      lastGeneratedDate: json['lastGeneratedDate'] != null
          ? DateTime.tryParse(json['lastGeneratedDate'] as String? ?? '')
          : null,
      totalChallengesCompleted: (json['totalChallengesCompleted'] as num?)?.toInt() ?? 0,
      consecutiveDaysCompleted: (json['consecutiveDaysCompleted'] as num?)?.toInt() ?? 0,
    );
  }
}

abstract class IDailyChallengeService {
  DailyChallengesData get data;
  List<DailyChallenge> get challenges;
  int get completedCount;
  bool get allCompleted;

  Future<void> forceRefresh();
  Future<DailyChallenge?> updateProgress({
    required ChallengeType type,
    required int amount,
    double? accuracy,
  });
  Future<List<DailyChallenge>> recordSessionCompletion({
    required int questionsAnswered,
    required int correctAnswers,
    required bool isPerfect,
  });
  Duration getTimeUntilRefresh();
  String getTimeUntilRefreshFormatted();
  Future<void> reset();

  // Lifecycle
  Future<void> init();
}

/// Service for managing daily challenges
class DailyChallengeService implements IDailyChallengeService {
  final DailyChallengeRepository _repository;
  DailyChallengesData? _data;
  bool _initialized = false;
  Completer<void>? _initCompleter;
  final _random = Random();

  // Challenge templates organized by difficulty - using translation keys
  static const Map<ChallengeDifficulty, List<Map<String, dynamic>>>
      _challengesByDifficulty = {
    // Easy: Quick wins, 5-10 minutes
    ChallengeDifficulty.easy: [
      {
        'type': 'questionsAnswered',
        'titleKey': 'challenge_warm_up',
        'descriptionKey': 'challenge_answer_n',
        'target': 5,
        'xp': 15,
      },
      {
        'type': 'correctAnswers',
        'titleKey': 'challenge_quick_win',
        'descriptionKey': 'challenge_get_n_right',
        'target': 5,
        'xp': 15,
      },
      {
        'type': 'sessionCount',
        'titleKey': 'challenge_get_going',
        'descriptionKey': 'challenge_start_session',
        'target': 1,
        'xp': 10,
      },
    ],
    // Medium: Solid effort, 15-25 minutes
    ChallengeDifficulty.medium: [
      {
        'type': 'questionsAnswered',
        'titleKey': 'challenge_keep_rolling',
        'descriptionKey': 'challenge_answer_n',
        'target': 15,
        'xp': 35,
      },
      {
        'type': 'correctAnswers',
        'titleKey': 'challenge_sharp_mind',
        'descriptionKey': 'challenge_get_n_right',
        'target': 12,
        'xp': 35,
      },
      {
        'type': 'sessionCount',
        'titleKey': 'challenge_double_up',
        'descriptionKey': 'challenge_complete_n_sessions',
        'target': 2,
        'xp': 30,
      },
    ],
    // Hard: Real challenge, commitment required
    ChallengeDifficulty.hard: [
      {
        'type': 'questionsAnswered',
        'titleKey': 'challenge_power_hour',
        'descriptionKey': 'challenge_answer_n',
        'target': 30,
        'xp': 60,
      },
      {
        'type': 'correctAnswers',
        'titleKey': 'challenge_ace_it',
        'descriptionKey': 'challenge_get_n_right',
        'target': 20,
        'xp': 60,
      },
      {
        'type': 'perfectSession',
        'titleKey': 'challenge_flawless',
        'descriptionKey': 'challenge_perfect_session',
        'target': 1,
        'xp': 75,
      },
    ],
  };

  final ISecureClock _clock;

  DailyChallengeService({
    required ISecureClock clock,
    DailyChallengeRepository? repository,
  })  : _clock = clock,
        _repository = repository ?? DailyChallengeRepository();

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
      _data = await _repository.load();
      _initialized = true;

      // Check if we need to generate new challenges
      await _checkAndRefreshChallenges();
      completer.complete();
    } catch (e, s) {
      _initCompleter = null; // Allow retry on error
      completer.completeError(e, s);
      rethrow;
    }
  }

  @override
  DailyChallengesData get data {
    if (!_initialized) {
      _data = DailyChallengesData();
    }
    return _data!;
  }

  @override
  List<DailyChallenge> get challenges => data.challenges;
  @override
  int get completedCount => challenges.where((c) => c.isCompleted).length;
  @override
  bool get allCompleted =>
      challenges.isNotEmpty && completedCount == challenges.length;

  Future<void> _saveData() async {
    if (_data == null) return;
    await _repository.save(_data!);
  }

  /// Check if challenges need to be refreshed (new day)
  Future<void> _checkAndRefreshChallenges() async {
    // Safety check - ensure data is loaded
    _data ??= DailyChallengesData();

    final nowUtc = _clock.now();
    final today = DateTime.utc(nowUtc.year, nowUtc.month, nowUtc.day);
    final lastGenerated = AppDateUtils.normalizeToMidnight(_data!.lastGeneratedDate);

    if (today.isAfter(lastGenerated)) {
      // Check if all challenges were completed yesterday for streak
      final daysBetween = AppDateUtils.daysBetween(lastGenerated, today);
      if (daysBetween == 1 && allCompleted) {
        _data!.consecutiveDaysCompleted++;
      } else {
        // Reset streak: either missed a day or didn't complete all yesterday
        _data!.consecutiveDaysCompleted = 0;
      }

      await _generateNewChallenges();
    }
  }

  /// Generate new daily challenges - one per difficulty level
  Future<void> _generateNewChallenges() async {
    final now = _clock.now();
    final challenges = <DailyChallenge>[];

    // Generate one challenge per difficulty, randomly selected from options
    for (final difficulty in ChallengeDifficulty.values) {
      final options = _challengesByDifficulty[difficulty];
      if (options == null || options.isEmpty) continue;

      // Pick a random challenge for this difficulty
      final template = options[_random.nextInt(options.length)];
      final typeStr = template['type'] as String;
      final type = ChallengeType.values.firstWhere(
        (t) => t.name == typeStr,
        orElse: () => ChallengeType.questionsAnswered,
      );

      challenges.add(DailyChallenge(
        id: '${now.millisecondsSinceEpoch}_${difficulty.name}',
        titleKey: template['titleKey'] as String,
        descriptionKey: template['descriptionKey'] as String,
        type: type,
        difficulty: difficulty,
        target: template['target'] as int,
        xpReward: template['xp'] as int,
        createdAt: now,
      ));
    }

    _data!.challenges = challenges;
    _data!.lastGeneratedDate = AppDateUtils.normalizeToMidnight(now);
    await _saveData();
  }

  /// Force refresh challenges (for testing)
  @override
  Future<void> forceRefresh() async {
    await init();
    await _generateNewChallenges();
  }

  /// Update progress for a specific challenge type
  @override
  Future<DailyChallenge?> updateProgress({
    required ChallengeType type,
    required int amount,
    double? accuracy, // For accuracy challenges
  }) async {
    await init();

    DailyChallenge? completedChallenge;

    for (final challenge in _data!.challenges) {
      if (challenge.isCompleted) continue;
      if (challenge.type != type) continue;

      // Special handling for accuracy challenges
      if (type == ChallengeType.accuracyChallenge && accuracy != null) {
        final requiredAccuracy =
            challenge.difficulty == ChallengeDifficulty.easy
                ? 0.70
                : challenge.difficulty == ChallengeDifficulty.medium
                    ? 0.80
                    : 0.90;

        if (accuracy >= requiredAccuracy) {
          challenge.progress += amount;
        }
      } else {
        challenge.progress += amount;
      }

      // Check if completed
      if (challenge.progress >= challenge.target && !challenge.isCompleted) {
        challenge.isCompleted = true;
        challenge.completedAt = _clock.now();
        _data!.totalChallengesCompleted++;
        completedChallenge = challenge;
      }
    }

    await _saveData();
    return completedChallenge;
  }

  /// Record a completed study session
  @override
  Future<List<DailyChallenge>> recordSessionCompletion({
    required int questionsAnswered,
    required int correctAnswers,
    required bool isPerfect,
  }) async {
    await init();

    final completedChallenges = <DailyChallenge>[];
    final accuracy =
        questionsAnswered > 0 ? correctAnswers / questionsAnswered : 0.0;

    // Update questions answered
    var completed = await updateProgress(
      type: ChallengeType.questionsAnswered,
      amount: questionsAnswered,
    );
    if (completed != null) completedChallenges.add(completed);

    // Update correct answers
    completed = await updateProgress(
      type: ChallengeType.correctAnswers,
      amount: correctAnswers,
    );
    if (completed != null) completedChallenges.add(completed);

    // Update session count
    completed = await updateProgress(
      type: ChallengeType.sessionCount,
      amount: 1,
    );
    if (completed != null) completedChallenges.add(completed);

    // Update perfect sessions
    if (isPerfect && questionsAnswered >= 5) {
      completed = await updateProgress(
        type: ChallengeType.perfectSession,
        amount: 1,
      );
      if (completed != null) completedChallenges.add(completed);
    }

    // Update accuracy challenges
    completed = await updateProgress(
      type: ChallengeType.accuracyChallenge,
      amount: questionsAnswered,
      accuracy: accuracy,
    );
    if (completed != null) completedChallenges.add(completed);

    // Update streak maintain
    completed = await updateProgress(
      type: ChallengeType.streakMaintain,
      amount: 1,
    );
    if (completed != null) completedChallenges.add(completed);

    return completedChallenges;
  }

  /// Get time remaining until challenges refresh
  @override
  Duration getTimeUntilRefresh() {
    final now = _clock.now();
    final tomorrow = DateTime.utc(now.year, now.month, now.day + 1);
    return tomorrow.difference(now);
  }

  /// Format time remaining as string
  @override
  String getTimeUntilRefreshFormatted() {
    final duration = getTimeUntilRefresh();
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    return '${hours}h ${minutes}m';
  }

  /// Reset all daily challenge data (used during account deletion).
  @override
  Future<void> reset() async {
    _data = DailyChallengesData();
    await _saveData();
  }
}
