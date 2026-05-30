import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_theme.dart';
import '../../../core/providers/bridge_providers.dart';
import '../../../domain/entities/study_session_question.dart';
import '../glass_container_widget.dart';
import '../latex_text_widget.dart';

class WrittenQuestion extends ConsumerWidget {
  final StudySessionQuestion question;
  final int questionIndex;
  final TextEditingController controller;
  final String? submittedAnswer;
  final bool? answerResult;
  final String questionLabel;
  final String typeAnswerHint;
  final String submitAnswerLabel;
  final String goodJobLabel;
  final String modelAnswerLabel;
  final VoidCallback onSubmit;
  final Widget actionButtons;

  const WrittenQuestion({
    super.key,
    required this.question,
    required this.questionIndex,
    required this.controller,
    required this.submittedAnswer,
    required this.answerResult,
    required this.questionLabel,
    required this.typeAnswerHint,
    required this.submitAnswerLabel,
    required this.goodJobLabel,
    required this.modelAnswerLabel,
    required this.onSubmit,
    this.actionButtons = const SizedBox.shrink(),
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasSubmitted = submittedAnswer != null;
    final scale = ref.read(settingsServiceProvider).textScale;

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$questionLabel ${questionIndex + 1}',
            style: TextStyle(
              color: AppTheme.textPrimary.withValues(alpha: 0.7),
              fontSize: 14 * scale,
            ),
          ),
          SizedBox(height: 10 * scale),
          LatexText(
            question.question,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18 * scale,
              fontWeight: FontWeight.bold,
            ),
            alignment: WrapAlignment.start,
          ),
          SizedBox(height: 20 * scale),
          GlassContainer(
            borderRadius: AppTheme.borderRadiusLarge,
            sigma: 10,
            child: AnimatedContainer(
                duration: AppTheme.animationNormal,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: hasSubmitted
                      ? (answerResult == true
                          ? AppTheme.success.withValues(alpha: 0.1)
                          : AppTheme.primaryOrange.withValues(alpha: 0.1))
                      : AppTheme.overlay.withValues(alpha: 0.08),
                  borderRadius: AppTheme.borderRadiusLarge,
                  border: Border.all(
                    color: hasSubmitted
                        ? (answerResult == true
                            ? AppTheme.success.withValues(alpha: 0.4)
                            : AppTheme.primaryOrange.withValues(alpha: 0.4))
                        : AppTheme.overlay.withValues(alpha: 0.15),
                    width: 1.5,
                  ),
                ),
                child: TextField(
                  controller: controller,
                  enabled: !hasSubmitted,
                  maxLines: 4,
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16 * scale,
                    height: 1.5,
                  ),
                  decoration: InputDecoration(
                    hintText: typeAnswerHint,
                    hintStyle:
                        TextStyle(color: AppTheme.textPrimary.withValues(alpha: 0.4)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          if (!hasSubmitted)
            GestureDetector(
              onTap: onSubmit,
              child: Container(
                width: double.infinity,
                height: AppTheme.buttonHeight,
                decoration: BoxDecoration(
                  color: AppTheme.overlay.withValues(alpha: 0.08),
                  borderRadius: AppTheme.borderRadiusMedium,
                  border: Border.all(
                    color: AppTheme.primaryCyan.withValues(alpha: 0.5),
                  ),
                ),
                child: Center(
                  child: Text(
                    submitAnswerLabel,
                    style: TextStyle(
                      color: AppTheme.primaryCyan,
                      fontSize: 16 * scale,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ),
            ),
          if (hasSubmitted) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: answerResult == true
                    ? AppTheme.success.withValues(alpha: 0.15)
                    : AppTheme.primaryOrange.withValues(alpha: 0.15),
                borderRadius: AppTheme.borderRadiusLarge,
                border: Border.all(
                  color: answerResult == true
                      ? AppTheme.success.withValues(alpha: 0.4)
                      : AppTheme.primaryOrange.withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        answerResult == true
                            ? Icons.check_circle
                            : CupertinoIcons.info,
                        color: answerResult == true
                            ? AppTheme.success
                            : AppTheme.primaryOrange,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        answerResult == true ? goodJobLabel : modelAnswerLabel,
                        style: TextStyle(
                          color: answerResult == true
                              ? AppTheme.success
                              : AppTheme.primaryOrange,
                          fontSize: 16 * scale,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12 * scale),
                  LatexText(
                    question.correctAnswer ?? '',
                    style: TextStyle(
                      color: AppTheme.textPrimary.withValues(alpha: 0.9),
                      fontSize: 16 * scale,
                      height: 1.5,
                    ),
                    alignment: WrapAlignment.start,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          actionButtons,
        ],
      ),
    );
  }
}
