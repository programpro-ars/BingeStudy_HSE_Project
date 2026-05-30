import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/services/progress/achievement_service.dart';

/// Collapsible section header with preview thumbnails
class CollapsibleHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final int count;
  final bool isExpanded;
  final VoidCallback onTap;
  final List<Achievement> achievements;
  final bool showCount;
  final bool grayscalePreviews;

  const CollapsibleHeader({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.count,
    required this.isExpanded,
    required this.onTap,
    required this.achievements,
    this.showCount = true,
    this.grayscalePreviews = false,
  });

  Widget _buildTrophyImage(String imagePlaceholder) {
    return Image.asset(
      'assets/trophies/$imagePlaceholder.png',
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        color: AppTheme.surface,
        child: Icon(
          Icons.emoji_events_rounded,
          color: AppTheme.textDisabled,
          size: 12,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (showCount) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          const Spacer(),
          // Preview thumbnails when collapsed
          if (!isExpanded && achievements.isNotEmpty)
            Row(
              children: [
                for (final achievement in achievements.take(3))
                  Container(
                    key: ValueKey('preview_${achievement.titleKey}'),
                    margin: const EdgeInsets.only(right: 6),
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: grayscalePreviews
                            ? AppTheme.borderMedium
                            : color.withValues(alpha: 0.4),
                        width: 1.5,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: grayscalePreviews
                          ? ColorFiltered(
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
                                0.4,
                                0,
                              ]),
                              child: _buildTrophyImage(
                                  achievement.imagePlaceholder),
                            )
                          : _buildTrophyImage(achievement.imagePlaceholder),
                    ),
                  ),
                if (achievements.length > 3)
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    decoration: BoxDecoration(
                      color: grayscalePreviews
                          ? AppTheme.borderLight
                          : color.withValues(alpha: AppTheme.opacityVeryLow),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '+${achievements.length - 3}',
                      style: TextStyle(
                        color:
                            grayscalePreviews ? AppTheme.textDisabled : color,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          AnimatedRotation(
            turns: isExpanded ? 0 : -0.25,
            duration: AppTheme.animationNormal,
            child: Icon(
              CupertinoIcons.chevron_down,
              color: AppTheme.textDisabled,
              size: 22,
            ),
          ),
        ],
      ),
      ),
    );
  }
}
