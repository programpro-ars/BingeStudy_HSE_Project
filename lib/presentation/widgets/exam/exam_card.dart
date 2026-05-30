import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_theme.dart';
import '../../../core/providers/bridge_providers.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/services/platform/haptic_service.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../domain/entities/exam.dart';
import '../../models/exam_card_data.dart';
import 'exam_card_expanded.dart';

/// Returns the exam accent color at an alpha proportional to preparedness.
/// Low preparedness → faint, high preparedness → vivid.
double _preparednessAlpha(double preparedness) {
  if (preparedness <= 0) return 0.0;
  // Map 1-100% → 0.25-0.85 alpha range
  return 0.25 + (preparedness / 100).clamp(0.0, 1.0) * 0.60;
}

/// Flat & compact exam card — no glass blur, glow, or accent bar.
/// Progress shown as a thin bottom bar instead of a ring.
class ExamCard extends ConsumerWidget {
  final Exam exam;
  final ExamCardData data;
  final bool isExpanded;
  final VoidCallback? onTap;
  final VoidCallback? onStudy;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onReview;
  final VoidCallback? onRetryExtraction;
  final String Function(String) t;

  const ExamCard({
    super.key,
    required this.exam,
    required this.data,
    required this.isExpanded,
    this.onTap,
    this.onStudy,
    this.onEdit,
    this.onDelete,
    this.onReview,
    this.onRetryExtraction,
    required this.t,
  });

  Color get _accent => exam.isPast
      ? AppTheme.textDisabled
      : AppTheme.getExamColor(exam.colorIndex);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = _accent;
    final haptics = ref.read(hapticServiceProvider);
    final lang = ref.read(settingsProvider).language;

    return Semantics(
      label: exam.name,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          haptics.cardTap();
          onTap?.call();
        },
        child: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AnimatedContainer(
            duration: AppTheme.animationNormal,
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: AppTheme.overlay.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              border: Border.all(
                color: isExpanded
                    ? accent.withValues(alpha: 0.20)
                    : AppTheme.overlay.withValues(alpha: 0.08),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: IntrinsicHeight(
              child: Row(
                children: [
                  // Accent color bar
                  Container(
                    width: 3,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.55),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(accent, haptics, lang),
                        AnimatedCrossFade(
                          firstChild: const SizedBox.shrink(),
                          secondChild: ExamCardExpanded(
                            exam: exam,
                            data: data,
                            accent: accent,
                            haptics: haptics,
                            onStudy: onStudy,
                            onEdit: onEdit,
                            onDelete: onDelete,
                            onReview: onReview,
                            onRetryExtraction: onRetryExtraction,
                            t: t,
                          ),
                          crossFadeState: isExpanded
                              ? CrossFadeState.showSecond
                              : CrossFadeState.showFirst,
                          duration: AppTheme.animationNormal,
                          sizeCurve: Curves.easeOutCubic,
                        ),
                        // Bottom progress bar
                        _buildProgressBar(accent),
                      ],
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

  Widget _buildHeader(Color accent, IHapticService haptics, String lang) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Name + chevron
          Row(
            children: [
              Expanded(
                child: Text(
                  exam.name,
                  style: TextStyle(
                    color: exam.isPast
                        ? AppTheme.textPrimary.withValues(alpha: 0.30)
                        : AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              AnimatedRotation(
                turns: isExpanded ? 0.5 : 0.0,
                duration: AppTheme.animationNormal,
                child: Icon(
                  CupertinoIcons.chevron_down,
                  size: 11,
                  color: AppTheme.textPrimary.withValues(alpha: 0.15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Row 2: Date + countdown pill + topic count + attachments
          _buildInfoRow(accent, lang),
          // Start Review button (collapsed only)
          if (!isExpanded && data.srsDueCount > 0) ...[
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  haptics.buttonTap();
                  onReview?.call();
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.10),
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusFull),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        CupertinoIcons.play_fill,
                        size: 10,
                        color: accent.withValues(alpha: 0.8),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${t('start_review')} · ${data.srsDueCount}',
                        style: TextStyle(
                          color: accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressBar(Color accent) {
    final double progress = (data.preparedness / 100).clamp(0.0, 1.0);
    final bool isPast = exam.isPast;
    final barAlpha = _preparednessAlpha(data.preparedness);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 14, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                color: AppTheme.textPrimary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(1.5),
              ),
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: progress,
                child: Container(
                  decoration: BoxDecoration(
                    color: isPast
                        ? AppTheme.textPrimary.withValues(alpha: 0.12)
                        : accent.withValues(alpha: barAlpha),
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
              ),
            ),
          ),
          if (data.preparedness > 0) ...[
            const SizedBox(width: 8),
            Text(
              '${data.preparedness.round()}%',
              style: TextStyle(
                color: isPast
                    ? AppTheme.textPrimary.withValues(alpha: 0.35)
                    : accent.withValues(alpha: barAlpha + 0.10),
                fontSize: 11,
                fontWeight: FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(Color accent, String lang) {
    final hasDate = exam.hasExamDate;
    final hasTopics = exam.subtopics.isNotEmpty;
    final hasAttach = exam.hasAttachments;

    if (!hasDate && !hasTopics && !hasAttach) return const SizedBox.shrink();

    return Row(
      children: [
        if (hasDate) ..._buildDateChips(accent, lang),
        if (hasTopics) ...[
          if (hasDate) ...[
            const SizedBox(width: 6),
            _dot(),
          ],
          const SizedBox(width: 6),
          Text(
            '${exam.subtopics.length} ${t('topics').toLowerCase()}',
            style: TextStyle(
              color: AppTheme.textPrimary.withValues(alpha: 0.30),
              fontSize: 11,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
        if (hasAttach) ...[
          if (hasDate || hasTopics) ...[
            const SizedBox(width: 6),
            _dot(),
          ],
          const SizedBox(width: 5),
          Icon(
            CupertinoIcons.paperclip,
            size: 11,
            color: AppTheme.textPrimary.withValues(alpha: 0.25),
          ),
          const SizedBox(width: 2),
          Text(
            '${exam.attachmentCount}',
            style: TextStyle(
              color: AppTheme.textPrimary.withValues(alpha: 0.25),
              fontSize: 11,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ],
    );
  }

  static Widget _dot() => Text(
        '\u00B7',
        style: TextStyle(
          color: AppTheme.textPrimary.withValues(alpha: 0.20),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      );

  List<Widget> _buildDateChips(Color accent, String lang) {
    final days = exam.daysUntilExam ?? 0;
    final examDate = exam.examDate ?? DateTime.now();
    final dateStr =
        '${DateFormatter.monthShort(examDate.month, lang)} ${examDate.day}';

    final String relativeStr;
    final IconData? badgeIcon;
    if (exam.isPast) {
      relativeStr = t('past').toLowerCase();
      badgeIcon = CupertinoIcons.checkmark_circle;
    } else if (days == 0) {
      relativeStr = t('today').replaceAll('!', '').toLowerCase();
      badgeIcon = CupertinoIcons.flame_fill;
    } else if (days == 1) {
      relativeStr = t('tomorrow').toLowerCase();
      badgeIcon = CupertinoIcons.bell_fill;
    } else {
      relativeStr = '$days ${t('days_until')}';
      badgeIcon = days <= 7 ? CupertinoIcons.clock_fill : null;
    }

    return [
      Icon(
        CupertinoIcons.calendar,
        size: 13,
        color: AppTheme.textPrimary.withValues(alpha: 0.35),
      ),
      const SizedBox(width: 5),
      Text(
        dateStr,
        style: TextStyle(
          color: AppTheme.textPrimary.withValues(alpha: 0.70),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
      const SizedBox(width: 8),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (badgeIcon != null) ...[
              Icon(badgeIcon, size: 10, color: accent),
              const SizedBox(width: 4),
            ],
            Text(
              relativeStr,
              style: TextStyle(
                color: accent,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ];
  }
}
