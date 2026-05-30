import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_theme.dart';
import '../../../core/providers/bridge_providers.dart';
import '../../../core/services/config/settings_service.dart';
import '../../../core/services/exam/exam_facade.dart';
import '../../../domain/entities/roadmap.dart';
import '../glass_container_widget.dart';

/// Card showing the most recently studied roadmap with quick resume action.
/// Displayed on LearnPage when user has recent roadmap progress.
class ContinueStudyingCard extends ConsumerWidget {
  final String Function(String) t;
  final void Function(Roadmap roadmap) onResume;
  final VoidCallback? onClose;

  const ContinueStudyingCard({
    super.key,
    required this.t,
    required this.onResume,
    this.onClose,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressService = ref.read(roadmapProgressServiceProvider);
    final roadmapService = ref.read(roadmapServiceProvider);
    final settings = ref.read(settingsServiceProvider);
    final haptics = ref.read(hapticServiceProvider);

    final recentRoadmap = _getMostRecentRoadmap(progressService, roadmapService, settings);
    if (recentRoadmap == null) return const SizedBox.shrink();

    final accentColor = AppTheme.getCategoryColor(recentRoadmap.category);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassContainer(
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        sigma: AppTheme.blurLight,
        child: Container(
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              border: Border.all(color: accentColor.withValues(alpha: 0.15)),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  haptics.cardTap();
                  onResume(recentRoadmap);
                },
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header row: icon + roadmap title + close
                      Row(
                        children: [
                          // Roadmap image
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(9),
                              child: Image.asset(
                                recentRoadmap.iconImage ??
                                    'assets/roadmaps/icons/${recentRoadmap.id}.png',
                                width: 36,
                                height: 36,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  decoration: BoxDecoration(
                                    color:
                                        accentColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Center(
                                    child: Text(
                                      recentRoadmap.iconEmoji,
                                      style: const TextStyle(fontSize: 18),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Roadmap title (no small label above)
                          Expanded(
                            child: Text(
                              recentRoadmap.name,
                              style: TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // Play icon
                          const SizedBox(width: 8),
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.play_arrow_rounded,
                              color: accentColor,
                              size: 16,
                            ),
                          ),
                          // Close button
                          if (onClose != null) ...[
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: () {
                                haptics.cardTap();
                                onClose!();
                              },
                              behavior: HitTestBehavior.opaque,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: AppTheme.overlay.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  CupertinoIcons.xmark,
                                  color: AppTheme.textTertiary,
                                  size: 16,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
  }

  /// Get the most recently studied roadmap within last 7 days
  Roadmap? _getMostRecentRoadmap(
    IRoadmapProgressService progressService,
    IRoadmapService roadmapService,
    ISettingsService settings,
  ) {
    final startedIds = progressService.getStartedRoadmapIds();
    if (startedIds.isEmpty) return null;

    DateTime? mostRecent;
    String? mostRecentId;

    for (final id in startedIds) {
      final lastStudied = progressService.getLastStudiedAt(id);
      if (lastStudied != null &&
          (mostRecent == null || lastStudied.isAfter(mostRecent))) {
        mostRecent = lastStudied;
        mostRecentId = id;
      }
    }

    // Only show if studied within last 7 days and not dismissed since last study
    if (mostRecentId != null && mostRecent != null) {
      final daysSince = DateTime.now().difference(mostRecent).inDays;
      if (daysSince > 7) return null;

      final dismissedAt = settings.continueStudyingDismissedAt;
      if (dismissedAt != null && dismissedAt.isAfter(mostRecent)) {
        return null;
      }

      return roadmapService.getRoadmapById(mostRecentId);
    }

    return null;
  }

}
