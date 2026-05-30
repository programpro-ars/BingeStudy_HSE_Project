import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_theme.dart';
import '../../../core/providers/bridge_providers.dart';
import '../latex_text_widget.dart';

class QuestionOptionTile extends ConsumerWidget {
  final int index;
  final String text;
  final bool isSelected;
  final bool isCorrect;
  final bool showResult;
  final bool isCheckbox;
  final VoidCallback? onTap;
  final Animation<double>? shakeAnimation;
  final Animation<double>? scaleAnimation;

  const QuestionOptionTile({
    super.key,
    required this.index,
    required this.text,
    required this.isSelected,
    required this.isCorrect,
    required this.showResult,
    this.isCheckbox = false,
    this.onTap,
    this.shakeAnimation,
    this.scaleAnimation,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool showCorrect = showResult && isCorrect;
    final bool showWrong = showResult && isSelected && !isCorrect;
    // Determine if this option should be dimmed (not selected and not correct when showing result)
    final bool shouldDim = showResult && !isSelected && !isCorrect;
    final textScale = ref.read(settingsServiceProvider).textScale;

    // Slightly more opaque colors to compensate for removed BackdropFilter
    Color bgColor = isSelected && !showResult
        ? AppTheme.primaryCyan.withValues(alpha: 0.15)
        : AppTheme.overlay.withValues(alpha: 0.08);
    Color borderColor = isSelected && !showResult
        ? AppTheme.primaryCyan.withValues(alpha: 0.4)
        : AppTheme.overlay.withValues(alpha: 0.15);

    if (showCorrect) {
      bgColor = AppTheme.success.withValues(alpha: 0.15);
      borderColor = AppTheme.success.withValues(alpha: 0.5);
    } else if (showWrong) {
      bgColor = AppTheme.error.withValues(alpha: 0.15);
      borderColor = AppTheme.error.withValues(alpha: 0.5);
    }

    // Removed BackdropFilter for performance (4 options x blur = GPU-intensive)
    // Using slightly more opaque colors to compensate
    Widget content = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12 * textScale),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppTheme.borderRadiusMedium,
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        children: [
          _buildIndicator(showCorrect, showWrong, isSelected && !showResult, textScale),
          const SizedBox(width: 10),
          Expanded(
            child: LatexText(
              text,
              style: TextStyle(
                color: showCorrect
                    ? AppTheme.success
                    : (showWrong ? AppTheme.error : AppTheme.textPrimary),
                fontSize: 16 * textScale,
                fontWeight:
                    (showCorrect || showWrong || (isSelected && !showResult))
                        ? FontWeight.w600
                        : FontWeight.normal,
              ),
              alignment: WrapAlignment.start,
            ),
          ),
        ],
      ),
    );

    if (shakeAnimation != null && scaleAnimation != null && isSelected) {
      content = AnimatedBuilder(
        animation: Listenable.merge([shakeAnimation!, scaleAnimation!]),
        builder: (context, child) {
          double offsetX = 0;
          double scale = 1.0;
          if (isCorrect) {
            scale = 1.0 + (scaleAnimation!.value * 0.03);
          } else {
            final sineValue = sin(shakeAnimation!.value * pi * 6);
            offsetX = sineValue * 5;
          }
          return Transform.translate(
            offset: Offset(offsetX, 0),
            child: Transform.scale(scale: scale, child: child),
          );
        },
        child: content,
      );
    }

    // Apply dimming effect to unselected/incorrect options when showing result
    Widget result = Padding(
      padding: EdgeInsets.symmetric(vertical: 4.0 * textScale),
      child: GestureDetector(
        onTap: onTap,
        child: content,
      ),
    );

    if (shouldDim) {
      result = AnimatedOpacity(
        duration: AppTheme.animationNormal,
        opacity: 0.4,
        child: AnimatedScale(
          duration: AppTheme.animationNormal,
          scale: 0.98,
          child: result,
        ),
      );
    }

    return result;
  }

  Widget _buildIndicator(
      bool showCorrect, bool showWrong, bool isSelectedNotSubmitted, double textScale) {
    if (isCheckbox) {
      return Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          color: showCorrect
              ? AppTheme.success.withValues(alpha: 0.3)
              : (showWrong
                  ? AppTheme.error.withValues(alpha: 0.3)
                  : (isSelectedNotSubmitted
                      ? AppTheme.primaryCyan.withValues(alpha: 0.3)
                      : AppTheme.overlay.withValues(alpha: 0.1))),
          border: Border.all(
            color: showCorrect
                ? AppTheme.success
                : (showWrong
                    ? AppTheme.error
                    : (isSelectedNotSubmitted
                        ? AppTheme.primaryCyan
                        : AppTheme.overlay.withValues(alpha: 0.2))),
            width: 1,
          ),
        ),
        child: Center(
          child: showCorrect
              ? Icon(CupertinoIcons.checkmark, size: 16, color: AppTheme.success)
              : (showWrong
                  ? Icon(CupertinoIcons.xmark, size: 16, color: AppTheme.error)
                  : (isSelectedNotSubmitted
                      ? Icon(CupertinoIcons.checkmark,
                          size: 16, color: AppTheme.primaryCyan)
                      : null)),
        ),
      );
    }

    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: showCorrect
            ? AppTheme.success.withValues(alpha: 0.3)
            : (showWrong
                ? AppTheme.error.withValues(alpha: 0.3)
                : AppTheme.overlay.withValues(alpha: 0.1)),
        border: Border.all(
          color: showCorrect
              ? AppTheme.success
              : (showWrong
                  ? AppTheme.error
                  : AppTheme.overlay.withValues(alpha: 0.2)),
          width: 1,
        ),
      ),
      child: Center(
        child: showCorrect
            ? Icon(CupertinoIcons.checkmark, size: 16, color: AppTheme.success)
            : (showWrong
                ? Icon(CupertinoIcons.xmark, size: 16, color: AppTheme.error)
                : Text(
                    String.fromCharCode(65 + index),
                    style: TextStyle(
                      color: AppTheme.textPrimary.withValues(alpha: 0.7),
                      fontSize: 14 * textScale,
                      fontWeight: FontWeight.w600,
                    ),
                  )),
      ),
    );
  }
}
