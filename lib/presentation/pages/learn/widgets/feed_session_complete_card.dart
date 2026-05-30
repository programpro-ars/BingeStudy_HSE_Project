import 'package:flutter/material.dart';
import '../../../../core/app_theme.dart';
import '../../../widgets/glass_container_widget.dart';

/// End-of-session card shown as the last page in the TikTok quiz feed.
///
/// Displays score summary and a finish button.
class FeedSessionCompleteCard extends StatelessWidget {
  final int score;
  final int totalAnswered;
  final String Function(String) t;
  final VoidCallback onFinish;

  const FeedSessionCompleteCard({
    super.key,
    required this.score,
    required this.totalAnswered,
    required this.t,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    final accuracy = totalAnswered > 0 ? (score / totalAnswered * 100) : 0.0;
    final emoji = accuracy >= 80
        ? '🎉'
        : accuracy >= 50
            ? '👍'
            : '💪';

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: GlassContainer(
            borderRadius: AppTheme.borderRadiusLarge,
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: AppTheme.glassDecoration(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    emoji,
                    style: const TextStyle(fontSize: 48),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _getTitle(accuracy),
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Score ring
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _StatColumn(
                        value: '$score',
                        label: t('correct_short'),
                        color: AppTheme.success,
                      ),
                      Container(
                        width: 1,
                        height: 32,
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        color: AppTheme.overlay.withValues(alpha: 0.15),
                      ),
                      _StatColumn(
                        value: '${totalAnswered - score}',
                        label: t('wrong_short'),
                        color: AppTheme.primaryRed,
                      ),
                      Container(
                        width: 1,
                        height: 32,
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        color: AppTheme.overlay.withValues(alpha: 0.15),
                      ),
                      _StatColumn(
                        value: '${accuracy.round()}%',
                        label: t('total_short'),
                        color: AppTheme.primaryCyan,
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  // Finish button
                  GestureDetector(
                    onTap: onFinish,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.primaryCyan.withValues(alpha: 0.8),
                            AppTheme.primaryBlue.withValues(alpha: 0.8),
                          ],
                        ),
                        borderRadius: AppTheme.borderRadiusMedium,
                      ),
                      child: Text(
                        t('finish'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _getTitle(double accuracy) {
    if (accuracy >= 80) return t('outstanding');
    if (accuracy >= 50) return t('good_job');
    return t('keep_practicing');
  }
}

class _StatColumn extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatColumn({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: AppTheme.textPrimary.withValues(alpha: 0.5),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
