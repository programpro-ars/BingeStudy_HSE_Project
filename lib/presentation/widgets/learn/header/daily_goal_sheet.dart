import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/providers/bridge_providers.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../../core/services/progress/daily_challenge_service.dart';
import '../../../utils/safe_state_mixin.dart';
import '../../glass_container_widget.dart';

/// Bottom sheet showing daily goal progress + daily challenges combined.
class DailyGoalSheet extends ConsumerStatefulWidget {
  final String Function(String) t;

  const DailyGoalSheet({super.key, required this.t});

  @override
  ConsumerState<DailyGoalSheet> createState() => _DailyGoalSheetState();
}

class _DailyGoalSheetState extends ConsumerState<DailyGoalSheet>
    with SafeStateMixin {
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await ref.read(statisticsServiceProvider).init();
    await ref.read(dailyChallengeServiceProvider).init();
    final service = ref.read(dailyChallengeServiceProvider);
    if (service.challenges.length < 3) {
      await service.forceRefresh();
    }
    safeSetState(() => _isLoaded = true);
  }

  int _getTodayQuestions() {
    if (!_isLoaded) return 0;
    final stats = ref.read(statisticsServiceProvider).stats;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Use dedicated daily counter (not affected by recentSessions cap)
    if (stats.questionsTodayDate != null) {
      final d = DateTime(
        stats.questionsTodayDate!.year,
        stats.questionsTodayDate!.month,
        stats.questionsTodayDate!.day,
      );
      if (d == today) return stats.questionsToday;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final goal = ref.watch(settingsProvider.select((s) => s.dailyQuestionsGoal));
    final todayQuestions = _getTodayQuestions();
    final progress = goal > 0 ? (todayQuestions / goal).clamp(0.0, 1.0) : 0.0;
    final isGoalComplete = todayQuestions >= goal;
    final goalColor =
        isGoalComplete ? const Color(0xFF4ADE80) : AppTheme.primaryCyan;

    final challengeService = ref.read(dailyChallengeServiceProvider);
    final challenges = challengeService.challenges;
    final timeLeft = challengeService.getTimeUntilRefreshFormatted();

    return GlassContainer(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      sigma: 20,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.sheetBackground.withValues(alpha: 0.95),
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(
            color: AppTheme.overlay.withValues(alpha: 0.08),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                  // Handle
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.overlay.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Daily Goal Section ──
                  _buildGoalSection(
                    goalColor, todayQuestions, goal, progress, isGoalComplete),
                  const SizedBox(height: 24),

                  // ── Divider ──
                  Container(
                    height: 1,
                    color: AppTheme.overlay.withValues(alpha: 0.06),
                  ),
                  const SizedBox(height: 20),

                  // ── Daily Challenges Section ──
                  Row(
                    children: [
                      const Icon(
                        CupertinoIcons.flag_fill,
                        color: Color(0xFFFBBF24),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.t('daily_challenges'),
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.overlay.withValues(alpha: 0.08),
                          borderRadius: AppTheme.borderRadiusMedium,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.refresh_rounded,
                              color: AppTheme.textPrimary.withValues(alpha: 0.5),
                              size: 12,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              timeLeft,
                              style: TextStyle(
                                color: AppTheme.textPrimary.withValues(alpha: 0.5),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (_isLoaded && challenges.isNotEmpty)
                    ...challenges.map((c) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child:
                              _ChallengeItem(challenge: c, t: widget.t),
                        ))
                  else if (_isLoaded && challenges.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        widget.t('no_challenges_today'),
                        style: TextStyle(
                          color: AppTheme.textPrimary.withValues(alpha: 0.5),
                          fontSize: 14,
                        ),
                      ),
                    )
                  else
                    const SizedBox(
                      height: 80,
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFFBBF24),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
    );
  }

  Widget _buildGoalSection(
    Color color, int today, int goal, double progress, bool isComplete,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          // Large circular progress
          SizedBox(
            width: 56,
            height: 56,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 4,
                    backgroundColor: AppTheme.overlay.withValues(alpha: 0.08),
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                ),
                Icon(
                  isComplete
                      ? Icons.check_rounded
                      : CupertinoIcons.scope,
                  color: color,
                  size: 22,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isComplete
                      ? widget.t('goal_reached')
                      : widget.t('goal_progress_title'),
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '$today',
                        style: TextStyle(
                          color: color,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: ' / $goal ${widget.t('questions_short')}',
                        style: TextStyle(
                          color: AppTheme.textPrimary.withValues(alpha: 0.5),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChallengeItem extends StatelessWidget {
  final DailyChallenge challenge;
  final String Function(String)? t;

  const _ChallengeItem({required this.challenge, this.t});

  Color get _difficultyColor {
    switch (challenge.difficulty) {
      case ChallengeDifficulty.easy:
        return const Color(0xFF4ADE80);
      case ChallengeDifficulty.medium:
        return const Color(0xFFFBBF24);
      case ChallengeDifficulty.hard:
        return const Color(0xFFFF6B6B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = challenge.isCompleted;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCompleted
            ? const Color(0xFF4ADE80).withValues(alpha: 0.08)
            : AppTheme.overlay.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCompleted
              ? const Color(0xFF4ADE80).withValues(alpha: 0.2)
              : AppTheme.overlay.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isCompleted
                  ? const Color(0xFF4ADE80).withValues(alpha: 0.2)
                  : _difficultyColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCompleted ? Icons.check_rounded : CupertinoIcons.flag_fill,
              color: isCompleted ? const Color(0xFF4ADE80) : _difficultyColor,
              size: 16,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  challenge.title(t),
                  style: TextStyle(
                    color: isCompleted
                        ? AppTheme.textPrimary.withValues(alpha: 0.6)
                        : AppTheme.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    decoration: isCompleted
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  challenge.description(t),
                  style: TextStyle(
                    color: AppTheme.textPrimary.withValues(alpha: 0.4),
                    fontSize: 11,
                  ),
                ),
                if (!isCompleted) ...[
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: challenge.progressPercent,
                      minHeight: 3,
                      backgroundColor: AppTheme.overlay.withValues(alpha: 0.08),
                      valueColor:
                          AlwaysStoppedAnimation<Color>(_difficultyColor),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.overlay.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '+${challenge.xpReward}',
              style: TextStyle(
                color: isCompleted
                    ? AppTheme.textPrimary.withValues(alpha: 0.4)
                    : const Color(0xFFFBBF24),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
