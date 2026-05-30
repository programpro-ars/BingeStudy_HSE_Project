import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_router.dart';
import '../../core/app_theme.dart';
import '../../core/providers/bridge_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../domain/entities/roadmap.dart';
import '../utils/safe_state_mixin.dart';
import '../widgets/cards/section_card.dart';
import '../widgets/glass_container_widget.dart';

/// Detail page for viewing a roadmap's sections and subtopics.
/// Allows users to study individual subtopics with progress tracking.
class RoadmapDetailPage extends ConsumerStatefulWidget {
  final Roadmap roadmap;

  const RoadmapDetailPage({
    super.key,
    required this.roadmap,
  });

  @override
  ConsumerState<RoadmapDetailPage> createState() => _RoadmapDetailPageState();
}

class _RoadmapDetailPageState extends ConsumerState<RoadmapDetailPage> with SafeStateMixin {
  SettingsStateNotifier get _sn => ref.read(settingsProvider.notifier);

  /// Set of expanded section IDs (allows multiple sections to be expanded)
  final Set<String> _expandedSectionIds = {};

  Color get _accentColor => AppTheme.getCategoryColor(widget.roadmap.category);

  void _toggleSection(String sectionId) {
    setState(() {
      if (_expandedSectionIds.contains(sectionId)) {
        _expandedSectionIds.remove(sectionId);
      } else {
        _expandedSectionIds.add(sectionId);
      }
    });
  }

  void _onStudySubtopic(RoadmapSection section, RoadmapSubtopic subtopic) {
    context.push(
      AppRoutes.study,
      extra: StudyRouteExtra(
        roadmapContext: RoadmapStudyContext(
          roadmapId: widget.roadmap.id,
          sectionId: section.id,
          subtopicId: subtopic.id,
          subtopicName: subtopic.name,
          category: widget.roadmap.category,
          keyConcepts: subtopic.keyConcepts,
          subtopicDescription: subtopic.description,
          sectionName: section.name,
        ),
      ),
    ).then((_) {
      // Refresh to show updated progress
      if (mounted) {
        setState(() {});
      }
    });
  }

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
          _sn.t('preparedness'),
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          _sn.t('preparedness_explanation'),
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
                    _sn.t('got_it'),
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

  void _onStudyAll() {
    // Find the first accessible section and its first subtopic
    for (final section in widget.roadmap.sections) {
      if (ref.read(roadmapProgressServiceProvider).isSectionAccessible(section)) {
        if (section.subtopics.isNotEmpty) {
          _onStudySubtopic(section, section.subtopics.first);
          return;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(settingsProvider.select((s) => s.language));
    final progressSvc = ref.read(roadmapProgressServiceProvider);
    final progress = progressSvc.getProgress(widget.roadmap.id);
    final preparedness = progressSvc.getRoadmapPreparedness(
      widget.roadmap.id,
      totalSubtopics: widget.roadmap.totalSubtopics,
    );
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // App bar with roadmap info
              SliverAppBar(
                expandedHeight: 140,
                pinned: true,
                backgroundColor: AppTheme.background,
                leading: IconButton(
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    color: AppTheme.textSecondary,
                    size: 22,
                  ),
                  onPressed: () => context.pop(),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: _buildHeader(progress, preparedness),
                ),
              ),

              // Sections list
              SliverPadding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPadding + 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final section = widget.roadmap.sections[index];
                      return SectionCard(
                        section: section,
                        roadmapId: widget.roadmap.id,
                        isExpanded: _expandedSectionIds.contains(section.id),
                        onTap: () => _toggleSection(section.id),
                        onStudySubtopic: (subtopic) =>
                            _onStudySubtopic(section, subtopic),
                        t: _sn.t,
                        accentColor: _accentColor,
                      );
                    },
                    childCount: widget.roadmap.sections.length,
                  ),
                ),
              ),
            ],
          ),

          // Study All FAB
          Positioned(
            bottom: bottomPadding + 16,
            left: 16,
            right: 16,
            child: _StudyButton(
              label: _sn.t('study'),
              onTap: () {
                ref.read(hapticServiceProvider).buttonTap();
                _onStudyAll();
              },
              color: _accentColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(dynamic progress, double preparedness) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _accentColor.withValues(alpha: 0.08),
            AppTheme.background,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 50, 16, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _accentColor.withValues(alpha: 0.12),
                  borderRadius: AppTheme.borderRadiusMedium,
                ),
                child: Center(
                  child: widget.roadmap.iconImage != null
                      ? ClipRRect(
                          borderRadius: AppTheme.borderRadiusMedium,
                          child: Image.asset(
                            widget.roadmap.iconImage!,
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Text(
                              widget.roadmap.iconEmoji,
                              style: const TextStyle(fontSize: 22),
                            ),
                          ),
                        )
                      : Text(
                          widget.roadmap.iconEmoji,
                          style: const TextStyle(fontSize: 22),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.roadmap.name,
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_sn.t('category_${widget.roadmap.category.toLowerCase().replaceAll(' ', '_')}')} · ${_sn.t(widget.roadmap.difficulty)}',
                      style: TextStyle(
                        color: _accentColor.withValues(alpha: 0.8),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.roadmap.sectionCount} ${_sn.t('sections')} · ${widget.roadmap.totalSubtopics} ${_sn.t('topics').toLowerCase()} · ~${widget.roadmap.estimatedHours}h',
                      style: TextStyle(
                        color: AppTheme.textDisabled,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Progress indicator (if any)
              if (preparedness > 0)
                GestureDetector(
                  onTap: () => _showPreparednessTooltip(context),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: _accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${preparedness.round()}%',
                      style: TextStyle(
                        color: _accentColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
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

class _StudyButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;

  const _StudyButton({
    required this.label,
    this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        borderRadius: AppTheme.borderRadiusMedium,
        sigma: 20,
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: AppTheme.borderRadiusMedium,
            border: Border.all(
              color: color.withValues(alpha: 0.3),
            ),
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  CupertinoIcons.play_fill,
                  color: color,
                  size: 22,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
