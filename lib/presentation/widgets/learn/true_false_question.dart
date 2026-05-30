import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_theme.dart';
import '../../../core/providers/bridge_providers.dart';
import '../../../domain/entities/study_session_question.dart';
import '../latex_text_widget.dart';

/// True/False question widget — two large buttons for fast binary decisions.
class TrueFalseQuestion extends ConsumerWidget {
  final StudySessionQuestion question;
  final int questionIndex;
  final int? selectedOption;
  final String questionLabel;
  final int? totalQuestions;
  final ValueChanged<int> onAnswerSelected;
  final Widget actionButtons;
  final String trueLabel;
  final String falseLabel;

  const TrueFalseQuestion({
    super.key,
    required this.question,
    required this.questionIndex,
    required this.selectedOption,
    required this.questionLabel,
    this.totalQuestions,
    required this.onAnswerSelected,
    this.actionButtons = const SizedBox.shrink(),
    this.trueLabel = 'True',
    this.falseLabel = 'False',
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = ref.read(settingsServiceProvider).textScale;
    final hasAnswered = selectedOption != null;
    final correctIndex = question.correctIndex;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$questionLabel ${questionIndex + 1}${totalQuestions != null ? ' / $totalQuestions' : ''}',
            style: TextStyle(
              color: AppTheme.textPrimary.withValues(alpha: 0.7),
              fontSize: 14 * scale,
            ),
          ),
          SizedBox(height: 6 * scale),
          LatexText(
            question.question,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18 * scale,
              fontWeight: FontWeight.bold,
            ),
            alignment: WrapAlignment.start,
          ),
          SizedBox(height: 32 * scale),
          Row(
            children: [
              Expanded(
                child: _TFButton(
                  label: trueLabel,
                  index: 0,
                  isSelected: selectedOption == 0,
                  isCorrect: correctIndex == 0,
                  hasAnswered: hasAnswered,
                  scale: scale,
                  onTap: hasAnswered ? null : () => onAnswerSelected(0),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TFButton(
                  label: falseLabel,
                  index: 1,
                  isSelected: selectedOption == 1,
                  isCorrect: correctIndex == 1,
                  hasAnswered: hasAnswered,
                  scale: scale,
                  onTap: hasAnswered ? null : () => onAnswerSelected(1),
                ),
              ),
            ],
          ),
          SizedBox(height: 8 * scale),
          actionButtons,
        ],
      ),
    );
  }
}

class _TFButton extends StatelessWidget {
  final String label;
  final int index;
  final bool isSelected;
  final bool isCorrect;
  final bool hasAnswered;
  final double scale;
  final VoidCallback? onTap;

  const _TFButton({
    required this.label,
    required this.index,
    required this.isSelected,
    required this.isCorrect,
    required this.hasAnswered,
    required this.scale,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color borderColor;
    Color textColor = AppTheme.textPrimary;

    if (hasAnswered) {
      if (isCorrect) {
        bgColor = AppTheme.success.withValues(alpha: 0.15);
        borderColor = AppTheme.success.withValues(alpha: 0.5);
        textColor = AppTheme.success;
      } else if (isSelected) {
        bgColor = AppTheme.error.withValues(alpha: 0.15);
        borderColor = AppTheme.error.withValues(alpha: 0.5);
        textColor = AppTheme.error;
      } else {
        bgColor = AppTheme.overlay.withValues(alpha: 0.05);
        borderColor = AppTheme.overlay.withValues(alpha: 0.1);
        textColor = AppTheme.textPrimary.withValues(alpha: 0.4);
      }
    } else {
      bgColor = AppTheme.overlay.withValues(alpha: 0.08);
      borderColor = AppTheme.overlay.withValues(alpha: 0.15);
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: 20 * scale),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: AppTheme.borderRadiusMedium,
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 18 * scale,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
