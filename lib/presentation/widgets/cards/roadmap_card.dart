import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_theme.dart';
import '../../../core/providers/bridge_providers.dart';
import '../../../core/services/exam/exam_facade.dart';
import '../../../core/services/platform/haptic_service.dart';
import '../../../core/services/platform/logger_service.dart';
import '../../../domain/entities/roadmap.dart';

/// Card widget for displaying a roadmap in the grid.
/// Shows roadmap info with progress and category styling.
class RoadmapCard extends ConsumerWidget {
  final Roadmap roadmap;
  final VoidCallback? onTap;
  final String Function(String) t;

  const RoadmapCard({
    super.key,
    required this.roadmap,
    this.onTap,
    required this.t,
  });

  Color get _accentColor => AppTheme.getCategoryColor(roadmap.category);

  void _showPreparednessTooltip(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.sheetBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          side: BorderSide(
            color: AppTheme.overlay.withValues(alpha: 0.1),
          ),
        ),
        title: Text(
          t('preparedness'),
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          t('preparedness_explanation'),
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 14,
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: GestureDetector(
              onTap: () => Navigator.pop(ctx),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _accentColor.withValues(alpha: 0.1),
                  borderRadius: AppTheme.borderRadiusMedium,
                  border: Border.all(
                    color: _accentColor.withValues(alpha: 0.2),
                  ),
                ),
                child: Center(
                  child: Text(
                    t('got_it'),
                    style: TextStyle(
                      color: _accentColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressService = ref.read(roadmapProgressServiceProvider);
    final haptics = ref.read(hapticServiceProvider);

    // Watch the family stream provider — rebuilds when this roadmap's progress changes
    final progressAsync = ref.watch(roadmapProgressStreamProvider(roadmap.id));
    if (progressAsync.hasError) {
      logger.warning('Progress stream error for ${roadmap.id}', tag: 'RoadmapCard', error: progressAsync.error);
    }

    return _buildCard(progressService, haptics);
  }

  Widget _buildCard(
    IRoadmapProgressService progressService,
    IHapticService haptics,
  ) {
    final progress = progressService.getProgress(roadmap.id);
    final hasProgress = progress != null && progress.totalQuestionsAnswered > 0;
    final preparedness = hasProgress
        ? progressService.getRoadmapPreparedness(
            roadmap.id,
            totalSubtopics: roadmap.totalSubtopics,
          )
        : 0.0;

    return GestureDetector(
      onTap: () {
        haptics.cardTap();
        onTap?.call();
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.overlay.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(
            color: hasProgress
                ? _accentColor.withValues(alpha: 0.2)
                : AppTheme.borderLight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Image preview
              _RoadmapPreviewIcon(
                roadmap: roadmap,
                accentColor: _accentColor,
              ),
              const SizedBox(width: 14),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      roadmap.name,
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),

                    // Stats row
                    Text(
                      '${roadmap.sectionCount} ${t('sections')} · ${roadmap.totalSubtopics} ${t('topics').toLowerCase()}',
                      style: TextStyle(
                        color: AppTheme.textDisabled,
                        fontSize: 12,
                        height: 1.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 6),

                    // Progress indicator or category
                    if (hasProgress)
                      Builder(
                        builder: (context) => _ProgressBar(
                          progress: preparedness / 100,
                          color: _accentColor,
                          onInfoTap: () => _showPreparednessTooltip(context),
                          t: t,
                          haptics: haptics,
                        ),
                      )
                    else
                      Text(
                        t('category_${roadmap.category.toLowerCase().replaceAll(' ', '_')}'),
                        style: TextStyle(
                          color: AppTheme.textDisabled,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          height: 1.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _RoadmapPreviewIcon extends StatelessWidget {
  final Roadmap roadmap;
  final Color accentColor;

  const _RoadmapPreviewIcon({
    required this.roadmap,
    required this.accentColor,
  });

  /// Derive image path from roadmap ID as fallback
  String get _derivedImagePath => 'assets/roadmaps/icons/${roadmap.id}.png';

  @override
  Widget build(BuildContext context) {
    final imagePath = roadmap.iconImage ?? _derivedImagePath;

    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.asset(
          imagePath,
          width: 76,
          height: 76,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accentColor.withValues(alpha: 0.2),
                  accentColor.withValues(alpha: 0.08),
                ],
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              roadmap.iconEmoji,
              style: const TextStyle(fontSize: 36, height: 1.0),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final double progress;
  final Color color;
  final VoidCallback? onInfoTap;
  final String Function(String)? t;
  final IHapticService haptics;

  const _ProgressBar({
    required this.progress,
    required this.color,
    this.onInfoTap,
    this.t,
    required this.haptics,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.overlay.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: progress.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            if (onInfoTap != null)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  haptics.buttonTap();
                  onInfoTap?.call();
                },
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    CupertinoIcons.info,
                    color: color.withValues(alpha: 0.6),
                    size: 14,
                  ),
                ),
              ),
            const SizedBox(width: 4),
            Text(
              '${(progress * 100).round()}%',
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
