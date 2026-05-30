import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../core/app_theme.dart';
import '../../../widgets/glass_container_widget.dart';

/// Dialog for confirming exit from review session, showing session progress
class ExitConfirmationSheet extends StatelessWidget {
  final String Function(String) t;
  final VoidCallback onExit;
  final int reviewedCount;
  final int correctCount;
  final int totalCards;

  const ExitConfirmationSheet({
    super.key,
    required this.t,
    required this.onExit,
    required this.reviewedCount,
    required this.correctCount,
    required this.totalCards,
  });

  /// Show the exit confirmation dialog
  static void show(
    BuildContext context, {
    required String Function(String) t,
    required VoidCallback onExit,
    required int reviewedCount,
    required int correctCount,
    required int totalCards,
  }) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (ctx) => ExitConfirmationSheet(
        t: t,
        onExit: () {
          Navigator.pop(ctx);
          onExit();
        },
        reviewedCount: reviewedCount,
        correctCount: correctCount,
        totalCards: totalCards,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accuracy = reviewedCount > 0 ? correctCount / reviewedCount : 0.0;
    final remaining = totalCards - reviewedCount;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassContainer(
        borderRadius: BorderRadius.circular(20),
        sigma: 20,
        child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.isDark
                  ? Colors.black.withValues(alpha: 0.8)
                  : Colors.white.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.overlay.withValues(alpha: 0.1)),
              boxShadow: AppTheme.elevatedShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.warning.withValues(alpha: 0.15),
                  ),
                  child: Icon(
                    CupertinoIcons.pause_circle,
                    color: AppTheme.warning,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  t('exit_review'),
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  t('exit_review_message'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.textPrimary.withValues(alpha: 0.5),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),
                // Stats row
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppTheme.overlay.withValues(alpha: 0.04),
                    borderRadius: AppTheme.borderRadiusMedium,
                    border: Border.all(
                      color: AppTheme.overlay.withValues(alpha: 0.06),
                    ),
                  ),
                  child: Row(
                    children: [
                      _StatChip(
                        icon: CupertinoIcons.checkmark_circle,
                        color: AppTheme.success,
                        value: '$correctCount/$reviewedCount',
                        label: t('correct_short'),
                      ),
                      Container(
                        width: 1,
                        height: 28,
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        color: AppTheme.overlay.withValues(alpha: 0.08),
                      ),
                      _StatChip(
                        icon: Icons.speed_rounded,
                        color: accuracy >= 0.7
                            ? AppTheme.success
                            : AppTheme.warning,
                        value: '${(accuracy * 100).round()}%',
                        label: t('accuracy'),
                      ),
                      Container(
                        width: 1,
                        height: 28,
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        color: AppTheme.overlay.withValues(alpha: 0.08),
                      ),
                      _StatChip(
                        icon: Icons.layers_outlined,
                        color: AppTheme.primaryCyan,
                        value: '$remaining',
                        label: t('remaining'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: onExit,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: AppTheme.error.withValues(alpha: 0.1),
                            borderRadius: AppTheme.borderRadiusMedium,
                            border: Border.all(
                              color: AppTheme.error.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              t('exit'),
                              style: TextStyle(
                                color: AppTheme.error,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryCyan,
                            borderRadius: AppTheme.borderRadiusMedium,
                          ),
                          child: Center(
                            child: Text(
                              t('continue'),
                              style: TextStyle(
                                color: AppTheme.isDark ? Colors.black : Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _StatChip({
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
          Icon(icon, color: color, size: 16),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: AppTheme.textPrimary.withValues(alpha: 0.35),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
