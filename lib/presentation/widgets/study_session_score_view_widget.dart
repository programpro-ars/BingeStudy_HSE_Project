import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
import '../../core/providers/bridge_providers.dart';
import 'study_session_result_content_widget.dart';

class StudySessionScoreView extends StatelessWidget {
  final int score;
  final int totalAnswered;
  final List<Map<String, dynamic>>? analysisResults;
  final bool isAnalyzing;
  final String scoreLabel;
  final String tryAgainLabel;
  final String outstandingText;
  final String goodJobText;
  final String keepPracticingText;
  final String correctLabel;
  final String wrongLabel;
  final String totalLabel;
  final String analyzingLabel;
  final VoidCallback onTryAgain;

  const StudySessionScoreView({
    super.key,
    required this.score,
    required this.totalAnswered,
    this.analysisResults,
    required this.isAnalyzing,
    required this.scoreLabel,
    required this.tryAgainLabel,
    required this.outstandingText,
    required this.goodJobText,
    required this.keepPracticingText,
    this.correctLabel = 'correct',
    this.wrongLabel = 'wrong',
    this.totalLabel = 'total',
    this.analyzingLabel = 'Analyzing...',
    required this.onTryAgain,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            StudySessionResultContent(
              score: score,
              totalAnswered: totalAnswered,
              analysisResults: analysisResults,
              isAnalyzing: isAnalyzing,
              scoreLabel: scoreLabel,
              outstandingText: outstandingText,
              goodJobText: goodJobText,
              keepPracticingText: keepPracticingText,
              correctLabel: correctLabel,
              wrongLabel: wrongLabel,
              totalLabel: totalLabel,
              analyzingLabel: analyzingLabel,
            ),
            const SizedBox(height: 28),
            _ActionButton(
              onTap: onTryAgain,
              label: tryAgainLabel,
              icon: CupertinoIcons.home,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends ConsumerStatefulWidget {
  final VoidCallback onTap;
  final String label;
  final IconData icon;

  const _ActionButton({
    required this.onTap,
    required this.label,
    required this.icon,
  });

  @override
  ConsumerState<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends ConsumerState<_ActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.textPrimary;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        ref.read(hapticServiceProvider).buttonTap();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOutCubic,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: AppTheme.overlay.withValues(alpha: 0.04),
            borderRadius: AppTheme.borderRadiusMedium,
            border: Border.all(
              color: AppTheme.overlay.withValues(alpha: 0.06),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.icon,
                size: 16,
                color: color.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: color.withValues(alpha: 0.7),
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
