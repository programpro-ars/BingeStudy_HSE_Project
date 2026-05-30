import 'package:flutter/material.dart';
import '../../app_theme.dart';
import 'statistics_service.dart';

enum AchievementCategory {
  mastery,
  dedication,
  consistency,
  perfection,
  explorer,
}

class Achievement {
  final String id;
  final String titleKey;
  final String descriptionKey;
  final String imagePlaceholder;
  final int requirement;
  final AchievementCategory category;
  final int tier;

  const Achievement({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.imagePlaceholder,
    required this.requirement,
    required this.category,
    required this.tier,
  });
}

/// Service to detect newly unlocked achievements
class AchievementService {
  static const List<Achievement> allAchievements = [
    // MASTERY - Correct Answers
    Achievement(
      id: 'correct_5',
      titleKey: 'ach_first_spark',
      descriptionKey: 'ach_correct_5_desc',
      imagePlaceholder: 'spark',
      requirement: 5,
      category: AchievementCategory.mastery,
      tier: 1,
    ),
    Achievement(
      id: 'correct_25',
      titleKey: 'ach_rising_star',
      descriptionKey: 'ach_correct_25_desc',
      imagePlaceholder: 'star',
      requirement: 25,
      category: AchievementCategory.mastery,
      tier: 2,
    ),
    Achievement(
      id: 'correct_100',
      titleKey: 'ach_centurion',
      descriptionKey: 'ach_correct_100_desc',
      imagePlaceholder: 'centurion',
      requirement: 100,
      category: AchievementCategory.mastery,
      tier: 3,
    ),
    Achievement(
      id: 'correct_500',
      titleKey: 'ach_sage',
      descriptionKey: 'ach_correct_500_desc',
      imagePlaceholder: 'sage',
      requirement: 500,
      category: AchievementCategory.mastery,
      tier: 4,
    ),
    Achievement(
      id: 'correct_2000',
      titleKey: 'ach_enlightened',
      descriptionKey: 'ach_correct_2000_desc',
      imagePlaceholder: 'enlightened',
      requirement: 2000,
      category: AchievementCategory.mastery,
      tier: 5,
    ),

    // DEDICATION - Study Sessions
    Achievement(
      id: 'sessions_1',
      titleKey: 'ach_first_step',
      descriptionKey: 'ach_sessions_1_desc',
      imagePlaceholder: 'footprint',
      requirement: 1,
      category: AchievementCategory.dedication,
      tier: 1,
    ),
    Achievement(
      id: 'sessions_10',
      titleKey: 'ach_committed',
      descriptionKey: 'ach_sessions_10_desc',
      imagePlaceholder: 'handshake',
      requirement: 10,
      category: AchievementCategory.dedication,
      tier: 2,
    ),
    Achievement(
      id: 'sessions_50',
      titleKey: 'ach_devoted',
      descriptionKey: 'ach_sessions_50_desc',
      imagePlaceholder: 'heart',
      requirement: 50,
      category: AchievementCategory.dedication,
      tier: 3,
    ),
    Achievement(
      id: 'sessions_200',
      titleKey: 'ach_scholar',
      descriptionKey: 'ach_sessions_200_desc',
      imagePlaceholder: 'scholar',
      requirement: 200,
      category: AchievementCategory.dedication,
      tier: 4,
    ),
    Achievement(
      id: 'sessions_1000',
      titleKey: 'ach_grandmaster',
      descriptionKey: 'ach_sessions_1000_desc',
      imagePlaceholder: 'grandmaster',
      requirement: 1000,
      category: AchievementCategory.dedication,
      tier: 5,
    ),

    // CONSISTENCY - Streaks
    Achievement(
      id: 'streak_2',
      titleKey: 'ach_double_down',
      descriptionKey: 'ach_streak_2_desc',
      imagePlaceholder: 'flame_small',
      requirement: 2,
      category: AchievementCategory.consistency,
      tier: 1,
    ),
    Achievement(
      id: 'streak_7',
      titleKey: 'ach_week_warrior',
      descriptionKey: 'ach_streak_7_desc',
      imagePlaceholder: 'flame_medium',
      requirement: 7,
      category: AchievementCategory.consistency,
      tier: 2,
    ),
    Achievement(
      id: 'streak_30',
      titleKey: 'ach_monthly_master',
      descriptionKey: 'ach_streak_30_desc',
      imagePlaceholder: 'flame_large',
      requirement: 30,
      category: AchievementCategory.consistency,
      tier: 3,
    ),
    Achievement(
      id: 'streak_100',
      titleKey: 'ach_unstoppable',
      descriptionKey: 'ach_streak_100_desc',
      imagePlaceholder: 'flame_inferno',
      requirement: 100,
      category: AchievementCategory.consistency,
      tier: 4,
    ),
    Achievement(
      id: 'streak_365',
      titleKey: 'ach_eternal_flame',
      descriptionKey: 'ach_streak_365_desc',
      imagePlaceholder: 'flame_eternal',
      requirement: 365,
      category: AchievementCategory.consistency,
      tier: 5,
    ),

    // PERFECTION - Perfect Sessions
    Achievement(
      id: 'perfect_1',
      titleKey: 'ach_flawless',
      descriptionKey: 'ach_perfect_1_desc',
      imagePlaceholder: 'diamond_small',
      requirement: 1,
      category: AchievementCategory.perfection,
      tier: 1,
    ),
    Achievement(
      id: 'perfect_5',
      titleKey: 'ach_precision',
      descriptionKey: 'ach_perfect_5_desc',
      imagePlaceholder: 'diamond_medium',
      requirement: 5,
      category: AchievementCategory.perfection,
      tier: 2,
    ),
    Achievement(
      id: 'perfect_25',
      titleKey: 'ach_perfectionist',
      descriptionKey: 'ach_perfect_25_desc',
      imagePlaceholder: 'diamond_large',
      requirement: 25,
      category: AchievementCategory.perfection,
      tier: 3,
    ),
    Achievement(
      id: 'perfect_100',
      titleKey: 'ach_immaculate',
      descriptionKey: 'ach_perfect_100_desc',
      imagePlaceholder: 'diamond_brilliant',
      requirement: 100,
      category: AchievementCategory.perfection,
      tier: 4,
    ),
    Achievement(
      id: 'perfect_500',
      titleKey: 'ach_transcendent',
      descriptionKey: 'ach_perfect_500_desc',
      imagePlaceholder: 'diamond_cosmic',
      requirement: 500,
      category: AchievementCategory.perfection,
      tier: 5,
    ),

    // EXPLORER - Total Questions
    Achievement(
      id: 'questions_10',
      titleKey: 'ach_curious',
      descriptionKey: 'ach_questions_10_desc',
      imagePlaceholder: 'compass_small',
      requirement: 10,
      category: AchievementCategory.explorer,
      tier: 1,
    ),
    Achievement(
      id: 'questions_50',
      titleKey: 'ach_inquisitive',
      descriptionKey: 'ach_questions_50_desc',
      imagePlaceholder: 'compass_medium',
      requirement: 50,
      category: AchievementCategory.explorer,
      tier: 2,
    ),
    Achievement(
      id: 'questions_250',
      titleKey: 'ach_adventurer',
      descriptionKey: 'ach_questions_250_desc',
      imagePlaceholder: 'compass_large',
      requirement: 250,
      category: AchievementCategory.explorer,
      tier: 3,
    ),
    Achievement(
      id: 'questions_1000',
      titleKey: 'ach_voyager',
      descriptionKey: 'ach_questions_1000_desc',
      imagePlaceholder: 'compass_golden',
      requirement: 1000,
      category: AchievementCategory.explorer,
      tier: 4,
    ),
    Achievement(
      id: 'questions_5000',
      titleKey: 'ach_infinite_mind',
      descriptionKey: 'ach_questions_5000_desc',
      imagePlaceholder: 'compass_cosmic',
      requirement: 5000,
      category: AchievementCategory.explorer,
      tier: 5,
    ),
  ];

  /// Get progress value for an achievement based on current stats
  static int getProgressForAchievement(
          Achievement achievement, UserStatistics stats) =>
      switch (achievement.category) {
        AchievementCategory.mastery => stats.totalCorrect,
        AchievementCategory.dedication => stats.totalSessions,
        AchievementCategory.consistency => stats.longestStreak,
        // Use lifetime perfect sessions counter (avoids floating point comparison issues)
        AchievementCategory.perfection => stats.perfectSessions,
        AchievementCategory.explorer => stats.totalQuestions,
      };

  /// Check if an achievement is unlocked
  static bool isUnlocked(Achievement achievement, UserStatistics stats) =>
      getProgressForAchievement(achievement, stats) >= achievement.requirement;

  /// Get category color
  static Color getCategoryColor(AchievementCategory category) =>
      switch (category) {
        AchievementCategory.mastery => AppTheme.primaryGreen,
        AchievementCategory.dedication => AppTheme.primaryBlue,
        AchievementCategory.consistency => AppTheme.primaryOrange,
        AchievementCategory.perfection => AppTheme.primaryPink,
        AchievementCategory.explorer => AppTheme.primaryPurple,
      };

  /// Check for newly unlocked achievements after a session
  ///
  /// [previousStats] - Stats before the session was recorded
  /// [currentStats] - Stats after the session was recorded
  ///
  /// Returns a list of achievements that were just unlocked
  static List<Achievement> checkForNewAchievements({
    required UserStatistics previousStats,
    required UserStatistics currentStats,
  }) {
    final newlyUnlocked = <Achievement>[];

    for (final achievement in allAchievements) {
      final wasUnlocked = isUnlocked(achievement, previousStats);
      final isNowUnlocked = isUnlocked(achievement, currentStats);

      if (!wasUnlocked && isNowUnlocked) {
        newlyUnlocked.add(achievement);
      }
    }

    return newlyUnlocked;
  }

  /// Create a snapshot of current stats for comparison
  static UserStatistics createStatsSnapshot(UserStatistics stats) {
    return UserStatistics(
      totalSessions: stats.totalSessions,
      totalQuestions: stats.totalQuestions,
      totalCorrect: stats.totalCorrect,
      perfectSessions: stats.perfectSessions,
      currentStreak: stats.currentStreak,
      longestStreak: stats.longestStreak,
      lastSessionDate: stats.lastSessionDate,
      recentSessions: List.from(stats.recentSessions),
      topicStats: Map.from(stats.topicStats),
    );
  }
}
