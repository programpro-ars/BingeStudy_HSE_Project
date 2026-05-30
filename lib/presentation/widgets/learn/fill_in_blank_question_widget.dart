import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_theme.dart';
import '../../../core/providers/bridge_providers.dart';
import '../../../domain/entities/study_session_question.dart';
import '../latex_text_widget.dart';
import 'question_option_tile.dart';

/// Fill-in-the-blank question widget — sentence with ___ blank and tappable options.
class FillInBlankQuestion extends ConsumerStatefulWidget {
  final StudySessionQuestion question;
  final int questionIndex;
  final int? selectedOption;
  final Animation<double> shakeAnimation;
  final Animation<double> scaleAnimation;
  final String questionLabel;
  final int? totalQuestions;
  final ValueChanged<int> onAnswerSelected;
  final Widget actionButtons;

  const FillInBlankQuestion({
    super.key,
    required this.question,
    required this.questionIndex,
    required this.selectedOption,
    required this.shakeAnimation,
    required this.scaleAnimation,
    required this.questionLabel,
    this.totalQuestions,
    required this.onAnswerSelected,
    this.actionButtons = const SizedBox.shrink(),
  });

  @override
  ConsumerState<FillInBlankQuestion> createState() =>
      _FillInBlankQuestionState();
}

class _FillInBlankQuestionState extends ConsumerState<FillInBlankQuestion> {
  void _handleAnswerTap(int index) {
    widget.onAnswerSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    final scale = ref.read(settingsServiceProvider).textScale;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${widget.questionLabel} ${widget.questionIndex + 1}${widget.totalQuestions != null ? ' / ${widget.totalQuestions}' : ''}',
            style: TextStyle(
              color: AppTheme.textPrimary.withValues(alpha: 0.7),
              fontSize: 14 * scale,
            ),
          ),
          SizedBox(height: 6 * scale),
          if (widget.selectedOption != null)
            MarkdownLatexText(
              widget.question.question.replaceFirst(
                  '___',
                  '***${widget.question.options[widget.question.correctIndex]}***'),
              baseStyle: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18 * scale,
                fontWeight: FontWeight.bold,
              ),
            )
          else
            LatexText(
              widget.question.question,
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18 * scale,
                fontWeight: FontWeight.bold,
              ),
              alignment: WrapAlignment.start,
            ),
          SizedBox(height: 12 * scale),
          ...List.generate(widget.question.options.length, (i) {
            final isSelected = widget.selectedOption == i;
            final isCorrect = i == widget.question.correctIndex;

            return QuestionOptionTile(
              index: i,
              text: widget.question.options[i],
              isSelected: isSelected,
              isCorrect: isCorrect,
              showResult: widget.selectedOption != null,
              onTap: widget.selectedOption == null
                  ? () => _handleAnswerTap(i)
                  : null,
              shakeAnimation: isSelected ? widget.shakeAnimation : null,
              scaleAnimation: isSelected ? widget.scaleAnimation : null,
            );
          }),
          widget.actionButtons,
        ],
      ),
    );
  }
}
