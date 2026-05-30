import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/app_theme.dart';
import '../../../core/services/platform/haptic_service.dart';
import '../../../domain/entities/exam.dart';
import '../../../domain/entities/exam_attachment.dart';
import '../../models/exam_card_data.dart';

/// Returns alpha proportional to preparedness (0→0, 1-100→0.25-0.85).
double _preparednessAlpha(double preparedness) {
  if (preparedness <= 0) return 0.0;
  return 0.25 + (preparedness / 100).clamp(0.0, 1.0) * 0.60;
}

/// Expanded detail content shown below the [ExamCard] header when tapped.
class ExamCardExpanded extends StatelessWidget {
  final Exam exam;
  final ExamCardData data;
  final Color accent;
  final IHapticService haptics;
  final VoidCallback? onStudy;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onReview;
  final VoidCallback? onRetryExtraction;
  final String Function(String) t;

  const ExamCardExpanded({
    super.key,
    required this.exam,
    required this.data,
    required this.accent,
    required this.haptics,
    this.onStudy,
    this.onEdit,
    this.onDelete,
    this.onReview,
    this.onRetryExtraction,
    required this.t,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Divider
          Container(
            height: 0.5,
            color: AppTheme.overlay.withValues(alpha: 0.08),
          ),
          const SizedBox(height: 14),

          // Topics header
          Text(
            t('topics'),
            style: TextStyle(
              color: AppTheme.textPrimary.withValues(alpha: 0.25),
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),

          // Topic rows
          ...exam.subtopics.map((topic) => _TopicRow(
                topic: topic,
                preparedness: data.subtopicPreparedness[topic] ?? 0.0,
                accent: accent,
              )),

          // SRS info
          if (data.srsTotalCards > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 2),
              child: Row(
                children: [
                  Text(
                    '${data.srsTotalCards} ${t('cards_to_review')}',
                    style: TextStyle(
                      color: AppTheme.textPrimary.withValues(alpha: 0.25),
                      fontSize: 11,
                    ),
                  ),
                  if (data.srsDueCount > 0) ...[
                    Text(
                      '  \u00B7  ',
                      style: TextStyle(
                        color: AppTheme.textPrimary.withValues(alpha: 0.15),
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      '${data.srsDueCount} ${t('due_now')}',
                      style: TextStyle(
                        color: accent.withValues(alpha: 0.8),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),

          // Attachments
          if (exam.hasAttachments) ...[
            const SizedBox(height: 12),
            Text(
              t('attachments').toUpperCase(),
              style: TextStyle(
                color: AppTheme.textPrimary.withValues(alpha: 0.25),
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: exam.attachments!
                  .map((a) => _AttachmentFileChip(
                        attachment: a,
                        onRetry: a.extractionStatus ==
                                AttachmentExtractionStatus.failed
                            ? onRetryExtraction
                            : null,
                      ))
                  .toList(),
            ),
          ],

          const SizedBox(height: 16),

          // Action row
          Row(
            children: [
              // Edit
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  haptics.buttonTap();
                  onEdit?.call();
                },
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    CupertinoIcons.pencil,
                    size: 16,
                    color: AppTheme.textPrimary.withValues(alpha: 0.30),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // Delete
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  haptics.buttonTap();
                  onDelete?.call();
                },
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    CupertinoIcons.trash,
                    size: 15,
                    color: AppTheme.textPrimary.withValues(alpha: 0.25),
                  ),
                ),
              ),
              const Spacer(),
              // Review button (if cards due)
              if (data.srsDueCount > 0) ...[
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    haptics.buttonTap();
                    onReview?.call();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.overlay.withValues(alpha: 0.06),
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusFull),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons.arrow_2_circlepath,
                          size: 12,
                          color: AppTheme.textPrimary.withValues(alpha: 0.50),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${t('start_review')} · ${data.srsDueCount}',
                          style: TextStyle(
                            color: AppTheme.textPrimary.withValues(alpha: 0.60),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            letterSpacing: -0.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              // Study button (hidden for past exams)
              if (!exam.isPast)
                _StudyButton(
                  label: t('study'),
                  accent: accent,
                  onTap: () {
                    haptics.buttonTap();
                    onStudy?.call();
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Single-row topic with accent-colored inline progress bar.
class _TopicRow extends StatelessWidget {
  final String topic;
  final double preparedness;
  final Color accent;

  const _TopicRow({
    required this.topic,
    this.preparedness = 0,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final alpha = _preparednessAlpha(preparedness);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          // Topic name
          Expanded(
            flex: 3,
            child: Text(
              topic,
              style: TextStyle(
                color: AppTheme.textPrimary.withValues(alpha: 0.60),
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          // Accent-colored inline progress bar
          Expanded(
            flex: 2,
            child: Container(
              height: 2,
              decoration: BoxDecoration(
                color: AppTheme.textPrimary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(1),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: (preparedness / 100).clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: alpha),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Percentage
          SizedBox(
            width: 30,
            child: Text(
              '${preparedness.round()}%',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: accent.withValues(alpha: alpha + 0.10),
                fontSize: 11,
                fontWeight: FontWeight.w400,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact chip showing an attached file name.
///
/// When [onRetry] is provided (for failed extractions), the chip becomes
/// tappable to trigger re-extraction.
class _AttachmentFileChip extends StatelessWidget {
  final ExamAttachment attachment;
  final VoidCallback? onRetry;

  const _AttachmentFileChip({required this.attachment, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final icon = attachment.type == ExamAttachmentType.pdf
        ? CupertinoIcons.doc_fill
        : CupertinoIcons.photo_fill;

    final name = attachment.fileName.length > 22
        ? '${attachment.fileName.substring(0, 19)}...'
        : attachment.fileName;

    final isFailed =
        attachment.extractionStatus == AttachmentExtractionStatus.failed;

    Widget chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.overlay.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isFailed
              ? Colors.orange.withValues(alpha: 0.20)
              : AppTheme.overlay.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 11,
            color: AppTheme.textPrimary.withValues(alpha: 0.30),
          ),
          const SizedBox(width: 5),
          Text(
            name,
            style: TextStyle(
              color: AppTheme.textPrimary.withValues(alpha: 0.50),
              fontSize: 11,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(width: 4),
          _ExtractionStatusIcon(
            status: attachment.extractionStatus,
            tappable: onRetry != null,
          ),
        ],
      ),
    );

    if (onRetry != null) {
      chip = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onRetry,
        child: chip,
      );
    }

    return chip;
  }
}

/// Tiny status indicator for attachment content extraction.
///
/// When [tappable] is true and status is [AttachmentExtractionStatus.failed],
/// shows a retry icon instead of the warning triangle.
class _ExtractionStatusIcon extends StatelessWidget {
  final AttachmentExtractionStatus status;
  final bool tappable;

  const _ExtractionStatusIcon({
    required this.status,
    this.tappable = false,
  });

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case AttachmentExtractionStatus.completed:
        return Icon(
          CupertinoIcons.checkmark_circle_fill,
          size: 10,
          color: AppTheme.textPrimary.withValues(alpha: 0.25),
        );
      case AttachmentExtractionStatus.failed:
        return Icon(
          tappable
              ? CupertinoIcons.arrow_clockwise
              : CupertinoIcons.exclamationmark_triangle_fill,
          size: 10,
          color: Colors.orange.withValues(alpha: 0.6),
        );
      case AttachmentExtractionStatus.extracting:
        return SizedBox(
          width: 10,
          height: 10,
          child: CircularProgressIndicator(
            strokeWidth: 1.5,
            color: AppTheme.textPrimary.withValues(alpha: 0.25),
          ),
        );
      case AttachmentExtractionStatus.pending:
        return const SizedBox.shrink();
    }
  }
}

/// Accent-colored pill study button with play icon.
class _StudyButton extends StatelessWidget {
  final String label;
  final Color accent;
  final VoidCallback? onTap;

  const _StudyButton({
    required this.label,
    required this.accent,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              CupertinoIcons.bolt_fill,
              size: 11,
              color: accent.withValues(alpha: 0.85),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: accent.withValues(alpha: 0.90),
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
