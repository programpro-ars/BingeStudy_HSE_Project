import 'package:confetti/confetti.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../core/app_theme.dart';

/// Completion screen shown after review session ends
class SessionCompleteView extends StatelessWidget {
  final int totalReviewed;
  final int correctCount;
  final ConfettiController confettiController;
  final String Function(String) t;
  final VoidCallback onDone;

  const SessionCompleteView({
    super.key,
    required this.totalReviewed,
    required this.correctCount,
    required this.confettiController,
    required this.t,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final accuracy = totalReviewed > 0 ? correctCount / totalReviewed : 0.0;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Spacer(),
                  // Success icon
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryCyan.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      CupertinoIcons.checkmark,
                      color: AppTheme.primaryCyan,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    t('review_complete'),
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Stats row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _StatItem(
                        value: totalReviewed.toString(),
                        label: t('reviewed'),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        margin: const EdgeInsets.symmetric(horizontal: 32),
                        color: AppTheme.borderLight,
                      ),
                      _StatItem(
                        value: '${(accuracy * 100).round()}%',
                        label: t('accuracy'),
                        valueColor: accuracy >= 0.7
                            ? AppTheme.success
                            : AppTheme.warning,
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Done button
                  GestureDetector(
                    onTap: onDone,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: AppTheme.overlay.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        t('done'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Confetti overlay
          Align(
            alignment: Alignment.topCenter,
            child: IgnorePointer(
              child: ConfettiWidget(
                confettiController: confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: AppTheme.confettiColors,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stat item for completion screen
class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final Color? valueColor;

  const _StatItem({
    required this.value,
    required this.label,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppTheme.textPrimary,
            fontSize: 32,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: AppTheme.textDisabled,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
