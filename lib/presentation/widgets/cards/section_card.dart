import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_theme.dart';
import '../../../core/providers/bridge_providers.dart';
import '../../../core/services/exam/exam_facade.dart';
import '../../../core/services/platform/haptic_service.dart';
import '../../../domain/entities/roadmap.dart';

/// Expandable card for displaying a roadmap section.
/// Shows subtopics with progress and handles locked state for non-premium users.
class SectionCard extends ConsumerWidget {
  final RoadmapSection section;
  final String roadmapId;
  final bool isExpanded;
  final VoidCallback? onTap;
  final Function(RoadmapSubtopic)? onStudySubtopic;
  final VoidCallback? onLockedTap;
  final String Function(String) t;
  final Color accentColor;

  const SectionCard({
    super.key,
    required this.section,
    required this.roadmapId,
    required this.isExpanded,
    this.onTap,
    this.onStudySubtopic,
    this.onLockedTap,
    required this.t,
    required this.accentColor,
  });

  bool _isAccessible(IRoadmapProgressService progressService) =>
      progressService.isSectionAccessible(section);

  double _getSectionProgress(IRoadmapProgressService progressService) {
    final roadmapProgress = progressService.getProgress(roadmapId);
    if (roadmapProgress == null) return 0.0;

    int completedSubtopics = 0;
    for (final subtopic in section.subtopics) {
      final subtopicProgress = roadmapProgress.subtopicProgress[subtopic.id];
      if (subtopicProgress != null && subtopicProgress.isComplete) {
        completedSubtopics++;
      }
    }

    return section.subtopics.isEmpty
        ? 0.0
        : completedSubtopics / section.subtopics.length;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressService = ref.read(roadmapProgressServiceProvider);
    final haptics = ref.read(hapticServiceProvider);

    // Watch the family stream provider — rebuilds when this roadmap's progress changes
    ref.watch(roadmapProgressStreamProvider(roadmapId));

    return _buildCard(progressService, haptics);
  }

  Widget _buildCard(
    IRoadmapProgressService progressService,
    IHapticService haptics,
  ) {
    final isAccessible = _isAccessible(progressService);

    return GestureDetector(
      onTap: () {
        haptics.cardTap();
        if (!isAccessible) {
          onLockedTap?.call();
        } else {
          onTap?.call();
        }
      },
      child: AnimatedContainer(
        duration: AppTheme.animationFast,
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppTheme.overlay.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(
            color: isExpanded && isAccessible
                ? accentColor.withValues(alpha: 0.2)
                : AppTheme.borderLight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeader(progressService, isAccessible),

            // Expanded content with subtopics - smooth size animation
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: isExpanded && isAccessible
                  ? _buildExpandedContent(haptics, progressService)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    IRoadmapProgressService progressService,
    bool isAccessible,
  ) {
    final progress = _getSectionProgress(progressService);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          // Section number
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: isAccessible
                  ? accentColor.withValues(alpha: 0.1)
                  : AppTheme.overlay.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Center(
              child: isAccessible
                  ? Text(
                      '${section.orderIndex + 1}',
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  : Icon(
                      CupertinoIcons.lock_fill,
                      color: AppTheme.textDisabled,
                      size: 14,
                    ),
            ),
          ),
          const SizedBox(width: 10),

          // Section info - allows 2 lines for longer translations
          Expanded(
            child: Text(
              section.name,
              style: TextStyle(
                color: isAccessible
                    ? AppTheme.textPrimary
                    : AppTheme.textTertiary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Progress or lock indicator
          if (isAccessible) ...[
            if (progress > 0)
              Text(
                '${(progress * 100).round()}%',
                style: TextStyle(
                  color: accentColor.withValues(alpha: 0.8),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            const SizedBox(width: 4),
            AnimatedRotation(
              turns: isExpanded ? 0.25 : 0,
              duration: AppTheme.animationFast,
              child: Icon(
                CupertinoIcons.chevron_right,
                color: AppTheme.textDisabled,
                size: 18,
              ),
            ),
          ] else
            Icon(
              Icons.workspace_premium_rounded,
              color: AppTheme.primaryPurple.withValues(alpha: 0.6),
              size: 16,
            ),
        ],
      ),
    );
  }

  Widget _buildExpandedContent(
    IHapticService haptics,
    IRoadmapProgressService progressService,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Subtle divider
          Container(
            height: 1,
            color: AppTheme.borderLight,
          ),
          const SizedBox(height: 8),

          // Subtopics list
          ...section.subtopics.map((subtopic) => _SubtopicRow(
                subtopic: subtopic,
                roadmapId: roadmapId,
                onTap: () => onStudySubtopic?.call(subtopic),
                t: t,
                accentColor: accentColor,
                haptics: haptics,
                progressService: progressService,
              )),
        ],
      ),
    );
  }
}

class _SubtopicRow extends ConsumerStatefulWidget {
  final RoadmapSubtopic subtopic;
  final String roadmapId;
  final VoidCallback? onTap;
  final String Function(String) t;
  final Color accentColor;
  final IHapticService haptics;
  final IRoadmapProgressService progressService;

  const _SubtopicRow({
    required this.subtopic,
    required this.roadmapId,
    this.onTap,
    required this.t,
    required this.accentColor,
    required this.haptics,
    required this.progressService,
  });

  @override
  ConsumerState<_SubtopicRow> createState() => _SubtopicRowState();
}

class _SubtopicRowState extends ConsumerState<_SubtopicRow>
    with SingleTickerProviderStateMixin {
  late AnimationController _checkController;
  late Animation<double> _scaleAnimation;
  bool _wasComplete = false;

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.3)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.3, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 50,
      ),
    ]).animate(_checkController);

    _wasComplete = _isComplete();
  }

  @override
  void dispose() {
    _checkController.dispose();
    super.dispose();
  }

  /// Returns the subtopic status: 0 = not started, 1 = started, 2 = completed
  int _getStatus() {
    final progress =
        widget.progressService.getProgress(widget.roadmapId);
    if (progress == null) return 0;

    final subtopicProgress = progress.subtopicProgress[widget.subtopic.id];
    if (subtopicProgress == null || subtopicProgress.questionsAnswered == 0) {
      return 0; // Not started
    }
    if (subtopicProgress.isComplete) {
      return 2; // Completed
    }
    return 1; // Started (in progress)
  }

  bool _isComplete() {
    return _getStatus() == 2;
  }

  /// Returns the preparedness percentage (0-100) for this subtopic
  double _getPreparedness() {
    final progress =
        widget.progressService.getProgress(widget.roadmapId);
    if (progress == null) return 0;

    final subtopicProgress = progress.subtopicProgress[widget.subtopic.id];
    if (subtopicProgress == null) return 0;

    return subtopicProgress.preparedness;
  }

  void _checkForCompletionAnimation() {
    final isNowComplete = _isComplete();
    if (isNowComplete && !_wasComplete) {
      _checkController.forward(from: 0);
    }
    _wasComplete = isNowComplete;
  }

  @override
  Widget build(BuildContext context) {
    // Watch the family stream provider — rebuilds when this roadmap's progress changes
    ref.watch(roadmapProgressStreamProvider(widget.roadmapId));

    // Check for completion transition on each rebuild
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _checkForCompletionAnimation();
    });

    return _buildRow();
  }

  Widget _buildRow() {
    final status = _getStatus();
    final isComplete = status == 2;
    final isStarted = status == 1;

    // Build pie-chart style progress indicator based on preparedness
    final preparedness = _getPreparedness();
    final progressValue = (preparedness / 100).clamp(0.0, 1.0);

    // Color interpolates from gray to accent as progress increases
    final fillColor = Color.lerp(
      AppTheme.textDisabled.withValues(alpha: 0.5),
      widget.accentColor,
      progressValue,
    ) ?? widget.accentColor;

    // Show center dot only when ring is fully filled (100%)
    final showCenterDot = progressValue >= 1.0;

    final statusIndicator = SizedBox(
      width: 14,
      height: 14,
      child: CustomPaint(
        painter: _PieProgressPainter(
          progress: progressValue,
          fillColor: fillColor,
          backgroundColor: AppTheme.textDisabled.withValues(alpha: 0.25),
          isComplete: showCenterDot,
          accentColor: widget.accentColor,
        ),
      ),
    );

    return GestureDetector(
      onTap: () {
        widget.haptics.cardTap();
        widget.onTap?.call();
      },
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.overlay.withValues(alpha: 0.02),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              // Status icon with animation
              AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: isComplete ? _scaleAnimation.value : 1.0,
                    child: statusIndicator,
                  );
                },
              ),
              const SizedBox(width: 10),

              // Subtopic name - allows 2 lines for longer translations
              Expanded(
                child: Text(
                  widget.subtopic.name,
                  style: TextStyle(
                    color: isComplete || isStarted
                        ? AppTheme.textSecondary
                        : AppTheme.textTertiary,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              // Time estimate
              Text(
                '${widget.subtopic.estimatedMinutes}m',
                style: TextStyle(
                  color: AppTheme.textDisabled,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom painter for ring-style progress indicator
class _PieProgressPainter extends CustomPainter {
  final double progress;
  final Color fillColor;
  final Color backgroundColor;
  final bool isComplete;
  final Color accentColor;

  _PieProgressPainter({
    required this.progress,
    required this.fillColor,
    required this.backgroundColor,
    required this.isComplete,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 3.0;
    final arcRadius = radius - strokeWidth / 2;

    // Draw background ring
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, arcRadius, bgPaint);

    // Draw progress arc (ring style)
    if (progress > 0) {
      final fillPaint = Paint()
        ..color = fillColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final sweepAngle = 2 * pi * progress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: arcRadius),
        -pi / 2, // Start from top
        sweepAngle,
        false, // Ring style, not pie
        fillPaint,
      );
    }

    // Draw center dot when ring is fully filled
    if (isComplete) {
      final dotPaint = Paint()
        ..color = accentColor
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, 1.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(_PieProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.isComplete != isComplete ||
        oldDelegate.accentColor != accentColor;
  }
}
