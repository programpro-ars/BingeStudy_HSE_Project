import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../core/app_theme.dart';
import '../../../widgets/glass_container_widget.dart';

/// Progress overview card showing earned/locked/completion stats
class ProgressOverview extends StatelessWidget {
  final int completedCount;
  final int totalCount;
  final Animation<double> animation;
  final String Function(String) t;

  const ProgressOverview({
    super.key,
    required this.completedCount,
    required this.totalCount,
    required this.animation,
    required this.t,
  });

  @override
  Widget build(BuildContext context) {
    final progress = totalCount == 0 ? 0.0 : completedCount / totalCount;

    return GlassContainer(
      borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
      sigma: AppTheme.blurLight,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.amber.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
          border: Border.all(color: Colors.amber.withValues(alpha: 0.15)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                _MiniStat(
                  icon: Icons.emoji_events_rounded,
                  color: AppTheme.primaryAmber,
                  value: completedCount.toString(),
                  label: t('earned'),
                ),
                _MiniStat(
                  icon: CupertinoIcons.lock_fill,
                  color: AppTheme.textDisabled,
                  value: '${totalCount - completedCount}',
                  label: t('locked'),
                ),
                _MiniStat(
                  icon: Icons.trending_up_rounded,
                  color: AppTheme.primaryCyan,
                  value: '${(progress * 100).round()}%',
                  label: t('progress_complete'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: AnimatedBuilder(
                animation: animation,
                builder: (context, child) {
                  return Stack(
                    children: [
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppTheme.withOpacity(
                              AppTheme.textPrimary, AppTheme.opacitySuperLow),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: progress * animation.value,
                        child: Container(
                          height: 8,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Colors.amber, Colors.orange],
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _MiniStat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: AppTheme.textDisabled,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
