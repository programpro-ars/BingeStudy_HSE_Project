import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/providers/bridge_providers.dart';
import '../../../../core/providers/settings_provider.dart';

/// Compact daily goal progress indicator for the learn page header.
/// Shows a circular progress ring + "X/Y" text (today's questions / goal).
class DailyGoalIndicator extends ConsumerStatefulWidget {
  final VoidCallback? onTap;

  const DailyGoalIndicator({super.key, this.onTap});

  @override
  ConsumerState<DailyGoalIndicator> createState() => _DailyGoalIndicatorState();
}

class _DailyGoalIndicatorState extends ConsumerState<DailyGoalIndicator> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _ensureInitialized();
  }

  Future<void> _ensureInitialized() async {
    await ref.read(statisticsServiceProvider).init();
    if (mounted) setState(() => _ready = true);
  }

  int _getTodayQuestions() {
    if (!_ready) return 0;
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
    final isComplete = todayQuestions >= goal;
    final color = isComplete ? const Color(0xFF4ADE80) : AppTheme.primaryCyan;

    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppTheme.withOpacity(AppTheme.textPrimary, 0.06),
          borderRadius: AppTheme.borderRadiusMedium,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 2.5,
                backgroundColor: AppTheme.overlay.withValues(alpha: 0.08),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '$todayQuestions/$goal',
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
