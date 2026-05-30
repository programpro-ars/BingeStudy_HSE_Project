/// Minimum questions required for a session to count toward streak.
/// Prevents gaming the system by starting sessions without actually studying.
const int minQuestionsForStreakCredit = 3;

/// Streak milestones that trigger special celebrations and bonus XP.
const List<int> streakMilestones = [7, 14, 30, 50, 100, 200, 365];

/// Bonus XP awarded for reaching streak milestones.
const Map<int, int> streakMilestoneXPBonus = {
  7: 50,
  14: 75,
  30: 150,
  50: 250,
  100: 500,
  200: 750,
  365: 1500,
};

/// Result of recording a session, includes streak and milestone info.
class SessionRecordResult {
  final int previousStreak;
  final int newStreak;
  final bool streakUpdated;
  final int? milestone;
  final int? milestoneXPBonus;

  SessionRecordResult({
    required this.previousStreak,
    required this.newStreak,
    required this.streakUpdated,
    this.milestone,
    this.milestoneXPBonus,
  });
}

class SessionRecord {
  final DateTime timestamp;
  final String topic;
  final int totalQuestions;
  final int correctAnswers;
  final String difficulty;

  SessionRecord({
    required this.timestamp,
    required this.topic,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.difficulty,
  });

  double get accuracy =>
      totalQuestions > 0 ? correctAnswers / totalQuestions : 0;

  Map<String, dynamic> toJson() => {
        'timestamp': timestamp.toIso8601String(),
        'topic': topic,
        'totalQuestions': totalQuestions,
        'correctAnswers': correctAnswers,
        'difficulty': difficulty,
      };

  factory SessionRecord.fromJson(Map<String, dynamic> json) => SessionRecord(
        timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
        topic: json['topic'] ?? 'Unknown',
        totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
        correctAnswers: (json['correctAnswers'] as num?)?.toInt() ?? 0,
        difficulty: json['difficulty'] ?? 'Beginner',
      );
}

class TopicStats {
  final String topic;
  int totalQuestions;
  int correctAnswers;
  int sessionCount;

  TopicStats({
    required this.topic,
    this.totalQuestions = 0,
    this.correctAnswers = 0,
    this.sessionCount = 0,
  });

  double get accuracy =>
      totalQuestions > 0 ? correctAnswers / totalQuestions : 0;

  Map<String, dynamic> toJson() => {
        'topic': topic,
        'totalQuestions': totalQuestions,
        'correctAnswers': correctAnswers,
        'sessionCount': sessionCount,
      };

  factory TopicStats.fromJson(Map<String, dynamic> json) => TopicStats(
        topic: json['topic'] as String? ?? 'Unknown',
        totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
        correctAnswers: (json['correctAnswers'] as num?)?.toInt() ?? 0,
        sessionCount: (json['sessionCount'] as num?)?.toInt() ?? 0,
      );
}

class UserStatistics {
  int totalSessions;
  int totalQuestions;
  int totalCorrect;
  int perfectSessions; // Lifetime count of sessions with 100% accuracy
  Map<String, TopicStats> topicStats;
  List<SessionRecord> recentSessions;
  int currentStreak;
  int longestStreak;
  DateTime? lastSessionDate;
  int questionsToday; // Daily question counter, independent of recentSessions cap
  DateTime? questionsTodayDate; // Date for questionsToday (reset when day changes)

  UserStatistics({
    this.totalSessions = 0,
    this.totalQuestions = 0,
    this.totalCorrect = 0,
    this.perfectSessions = 0,
    Map<String, TopicStats>? topicStats,
    List<SessionRecord>? recentSessions,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastSessionDate,
    this.questionsToday = 0,
    this.questionsTodayDate,
  })  : topicStats = topicStats ?? {},
        recentSessions = recentSessions ?? [];

  double get overallAccuracy =>
      totalQuestions > 0 ? totalCorrect / totalQuestions : 0;

  Map<String, dynamic> toJson() => {
        'totalSessions': totalSessions,
        'totalQuestions': totalQuestions,
        'totalCorrect': totalCorrect,
        'perfectSessions': perfectSessions,
        'topicStats': topicStats.map((k, v) => MapEntry(k, v.toJson())),
        'recentSessions': recentSessions.map((s) => s.toJson()).toList(),
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
        'lastSessionDate': lastSessionDate?.toIso8601String(),
        'questionsToday': questionsToday,
        'questionsTodayDate': questionsTodayDate?.toIso8601String(),
      };

  factory UserStatistics.fromJson(Map<String, dynamic> json) {
    final topicStatsMap = <String, TopicStats>{};
    if (json['topicStats'] != null) {
      (json['topicStats'] as Map<String, dynamic>).forEach((k, v) {
        topicStatsMap[k] = TopicStats.fromJson(v);
      });
    }

    final recentList = <SessionRecord>[];
    if (json['recentSessions'] != null) {
      for (final s in json['recentSessions']) {
        recentList.add(SessionRecord.fromJson(s));
      }
    }

    return UserStatistics(
      totalSessions: (json['totalSessions'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      totalCorrect: (json['totalCorrect'] as num?)?.toInt() ?? 0,
      perfectSessions: (json['perfectSessions'] as num?)?.toInt() ?? 0,
      topicStats: topicStatsMap,
      recentSessions: recentList,
      currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
      longestStreak: (json['longestStreak'] as num?)?.toInt() ?? 0,
      lastSessionDate: json['lastSessionDate'] != null
          ? DateTime.tryParse(json['lastSessionDate'])
          : null,
      questionsToday: (json['questionsToday'] as num?)?.toInt() ?? 0,
      questionsTodayDate: json['questionsTodayDate'] != null
          ? DateTime.tryParse(json['questionsTodayDate'])
          : null,
    );
  }
}
