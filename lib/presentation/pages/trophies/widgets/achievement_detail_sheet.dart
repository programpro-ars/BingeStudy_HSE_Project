import 'package:flutter/material.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/services/progress/achievement_service.dart';
import '../../../widgets/glass_container_widget.dart';
import '../../../widgets/shared/app_bottom_sheet.dart';

/// Bottom sheet showing achievement details
class AchievementDetailSheet extends StatelessWidget {
  final Achievement achievement;
  final int progress;
  final bool isUnlocked;
  final String Function(String) t;

  const AchievementDetailSheet({
    super.key,
    required this.achievement,
    required this.progress,
    required this.isUnlocked,
    required this.t,
  });

  static void show({
    required BuildContext context,
    required Achievement achievement,
    required int progress,
    required bool isUnlocked,
    required String Function(String) t,
  }) {
    showAppBottomSheet(
      context: context,
      builder: (context) => AchievementDetailSheet(
        achievement: achievement,
        progress: progress,
        isUnlocked: isUnlocked,
        t: t,
      ),
    );
  }

  Color get _categoryColor =>
      AchievementService.getCategoryColor(achievement.category);

  Widget _buildTrophyImage({double? width, double? height}) {
    return Image.asset(
      'assets/trophies/${achievement.imagePlaceholder}.png',
      fit: BoxFit.cover,
      width: width,
      height: height,
      errorBuilder: (context, error, stackTrace) => Container(
        width: width,
        height: height,
        color: AppTheme.surface,
        child: Icon(
          Icons.emoji_events_rounded,
          color: AppTheme.textDisabled,
          size: 24,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progressPercent =
        (progress / achievement.requirement).clamp(0.0, 1.0);

    return GlassContainer(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      sigma: AppTheme.blurMedium,
      child: Container(
        padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.surface.withValues(alpha: 0.97),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: AppTheme.borderLight),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.textDisabled,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              // Large image
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: isUnlocked
                      ? _categoryColor.withValues(alpha: 0.15)
                      : AppTheme.withOpacity(
                          AppTheme.textPrimary, AppTheme.opacityOverlay),
                  borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                  border: Border.all(
                    color: isUnlocked
                        ? _categoryColor.withValues(alpha: 0.35)
                        : AppTheme.borderLight,
                    width: 1.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                  child: isUnlocked
                      ? _buildTrophyImage(width: 100, height: 100)
                      : ColorFiltered(
                          colorFilter: const ColorFilter.matrix([
                            0.2126,
                            0.7152,
                            0.0722,
                            0,
                            0,
                            0.2126,
                            0.7152,
                            0.0722,
                            0,
                            0,
                            0.2126,
                            0.7152,
                            0.0722,
                            0,
                            0,
                            0,
                            0,
                            0,
                            0.3,
                            0,
                          ]),
                          child: _buildTrophyImage(width: 100, height: 100),
                        ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                t(achievement.titleKey),
                style: TextStyle(
                  color: isUnlocked
                      ? AppTheme.textPrimary
                      : AppTheme.textSecondary,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t(achievement.descriptionKey),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.textDisabled,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),
              // Progress
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.withOpacity(
                      AppTheme.textPrimary, AppTheme.opacityOverlay),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          t('progress'),
                          style: TextStyle(
                            color: AppTheme.textTertiary,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '$progress / ${achievement.requirement}',
                          style: TextStyle(
                            color: isUnlocked
                                ? _categoryColor
                                : AppTheme.textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progressPercent,
                        minHeight: 6,
                        backgroundColor: AppTheme.borderLight,
                        valueColor: AlwaysStoppedAnimation(
                          isUnlocked
                              ? _categoryColor
                              : _categoryColor.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
    );
  }
}
