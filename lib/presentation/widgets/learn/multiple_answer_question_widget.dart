import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_theme.dart';
import '../../../core/providers/bridge_providers.dart';
import '../../../domain/entities/study_session_question.dart';
import '../latex_text_widget.dart';
import 'question_option_tile.dart';

class MultipleAnswerQuestion extends ConsumerStatefulWidget {
  final StudySessionQuestion question;
  final int questionIndex;
  final List<int> selectedAnswers;
  final bool isSubmitted;
  final String questionLabel;
  final String selectAnswersLabel;
  final String confirmSelectionLabel;
  final String errorLabel;
  final ValueChanged<int> onToggleAnswer;
  final VoidCallback onSubmit;
  final Widget actionButtons;

  const MultipleAnswerQuestion({
    super.key,
    required this.question,
    required this.questionIndex,
    required this.selectedAnswers,
    required this.isSubmitted,
    required this.questionLabel,
    required this.selectAnswersLabel,
    required this.confirmSelectionLabel,
    this.errorLabel = 'Error loading question',
    required this.onToggleAnswer,
    required this.onSubmit,
    this.actionButtons = const SizedBox.shrink(),
  });

  @override
  ConsumerState<MultipleAnswerQuestion> createState() => _MultipleAnswerQuestionState();
}

class _MultipleAnswerQuestionState extends ConsumerState<MultipleAnswerQuestion> {
  @override
  Widget build(BuildContext context) {
    final correctIndices = widget.question.correctIndices;
    if (correctIndices == null || correctIndices.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Text(
                widget.errorLabel,
                style: TextStyle(color: AppTheme.textPrimary.withValues(alpha: 0.7)),
              ),
            ),
            const SizedBox(height: 16),
            widget.actionButtons,
          ],
        ),
      );
    }

    final scale = ref.read(settingsServiceProvider).textScale;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${widget.questionLabel} ${widget.questionIndex + 1}',
            style: TextStyle(
              color: AppTheme.textPrimary.withValues(alpha: 0.7),
              fontSize: 14 * scale,
            ),
          ),
          SizedBox(height: 6 * scale),
          LatexText(
            widget.question.question,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18 * scale,
              fontWeight: FontWeight.bold,
            ),
            alignment: WrapAlignment.start,
          ),
          SizedBox(height: 6 * scale),
          if (!widget.isSubmitted)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.primaryOrange.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: AppTheme.primaryOrange.withValues(alpha: 0.3)),
              ),
              child: Text(
                widget.selectAnswersLabel,
                style: TextStyle(
                  color: AppTheme.primaryOrange.withValues(alpha: 0.9),
                  fontSize: 13 * scale,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          SizedBox(height: 10 * scale),
          ...List.generate(widget.question.options.length, (i) {
            final isSelected = widget.selectedAnswers.contains(i);
            final bool isCorrect =
                widget.question.correctIndices?.contains(i) ?? false;

            return QuestionOptionTile(
              index: i,
              text: widget.question.options[i],
              isSelected: isSelected,
              isCorrect: isCorrect,
              showResult: widget.isSubmitted,
              isCheckbox: true,
              onTap: widget.isSubmitted ? null : () => widget.onToggleAnswer(i),
            );
          }),
          SizedBox(height: 12 * scale),
          if (!widget.isSubmitted)
            Builder(
              builder: (context) {
                final canSubmit = widget.selectedAnswers.isNotEmpty;
                return GestureDetector(
                  onTap: canSubmit ? widget.onSubmit : null,
                  child: AnimatedContainer(
                    duration: AppTheme.animationFast,
                    width: double.infinity,
                    height: AppTheme.buttonHeight,
                    decoration: BoxDecoration(
                      color: AppTheme.overlay.withValues(alpha: 0.08),
                      borderRadius: AppTheme.borderRadiusMedium,
                      border: Border.all(
                        color: canSubmit
                            ? AppTheme.primaryCyan.withValues(alpha: 0.5)
                            : AppTheme.overlay.withValues(alpha: 0.15),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        widget.confirmSelectionLabel,
                        style: TextStyle(
                          color: canSubmit
                              ? AppTheme.primaryCyan
                              : AppTheme.textPrimary.withValues(alpha: 0.3),
                          fontSize: 16 * scale,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                );
              },
            ),
          widget.actionButtons,
        ],
      ),
    );
  }
}
