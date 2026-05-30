import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/services/progress/achievement_service.dart';

/// Individual achievement card widget
class AchievementCard extends StatelessWidget {
  final Achievement achievement;
  final int progress;
  final bool isUnlocked;
  final Animation<double> animation;
  final VoidCallback onTap;
  final String Function(String) t;

  const AchievementCard({
    super.key,
    required this.achievement,
    required this.progress,
    required this.isUnlocked,
    required this.animation,
    required this.onTap,
    required this.t,
  });

  Color get _categoryColor =>
      AchievementService.getCategoryColor(achievement.category);

  Widget _buildTrophyImage() {
    return Image.asset(
      'assets/trophies/${achievement.imagePlaceholder}.png',
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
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

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Transform.scale(
          scale: 0.9 + (animation.value * 0.1),
          child: Opacity(
            opacity: animation.value,
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isUnlocked
                ? _categoryColor.withValues(alpha: 0.12)
                : AppTheme.withOpacity(AppTheme.textPrimary, 0.06),
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(
              color: isUnlocked
                  ? _categoryColor.withValues(alpha: 0.25)
                  : AppTheme.borderLight,
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isUnlocked
                            ? _categoryColor.withValues(
                                alpha: AppTheme.opacityVeryLow)
                            : AppTheme.withOpacity(AppTheme.textPrimary,
                                AppTheme.opacityOverlay),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isUnlocked
                              ? _categoryColor.withValues(alpha: 0.3)
                              : AppTheme.borderLight,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: isUnlocked
                            ? _buildTrophyImage()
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
                                child: _buildTrophyImage(),
                              ),
                      ),
                    ),
                    if (!isUnlocked)
                      Positioned.fill(
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.background
                                  .withValues(alpha: 0.5),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              CupertinoIcons.lock_fill,
                              color: AppTheme.textSecondary,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                t(achievement.titleKey),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isUnlocked
                      ? AppTheme.textPrimary
                      : AppTheme.textTertiary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: progressPercent,
                  minHeight: 4,
                  backgroundColor: AppTheme.withOpacity(
                      AppTheme.textPrimary, AppTheme.opacitySuperLow),
                  valueColor: AlwaysStoppedAnimation(
                    isUnlocked
                        ? _categoryColor
                        : _categoryColor.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
