import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/app_theme.dart';

/// Results view showing the score after completing the hook quiz.
class HookResultsView extends StatefulWidget {
  final int score;
  final int total;
  final String topic;
  final String? displayName;
  final String? avatarId;
  final String Function(String) t;
  final VoidCallback onContinue;

  const HookResultsView({
    super.key,
    required this.score,
    required this.total,
    required this.topic,
    this.displayName,
    this.avatarId,
    required this.t,
    required this.onContinue,
  });

  @override
  State<HookResultsView> createState() => _HookResultsViewState();
}

class _HookResultsViewState extends State<HookResultsView>
    with TickerProviderStateMixin {
  late AnimationController _countUpController;
  late AnimationController _fadeController;
  late AnimationController _confettiController;
  late Animation<double> _countUpAnimation;

  @override
  void initState() {
    super.initState();
    _countUpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _countUpAnimation = CurvedAnimation(
      parent: _countUpController,
      curve: Curves.easeOutCubic,
    );

    // Start animations
    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _countUpController.forward();
    });
    if (widget.score >= 4) {
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) _confettiController.forward();
      });
    }
  }

  @override
  void dispose() {
    _countUpController.dispose();
    _fadeController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  String _getScoreMessage() {
    return switch (widget.score) {
      5 => widget.t('hook_score_perfect'),
      4 => widget.t('hook_score_great'),
      3 => widget.t('hook_score_good'),
      2 => widget.t('hook_score_ok'),
      _ => widget.t('hook_score_low'),
    };
  }

  Color _getAccentColor() {
    final pct = widget.total > 0 ? widget.score / widget.total : 0.0;
    if (pct >= 0.8) return AppTheme.primaryGreen;
    if (pct >= 0.5) return AppTheme.primaryOrange;
    return AppTheme.primaryRed;
  }

  @override
  Widget build(BuildContext context) {
    final accent = _getAccentColor();
    final percentage = widget.total > 0 ? widget.score / widget.total : 0.0;

    return FadeTransition(
      opacity: _fadeController,
      child: Stack(
        children: [
          // Confetti overlay
          if (widget.score >= 4)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _confettiController,
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _ConfettiPainter(
                        progress: _confettiController.value,
                        accent: accent,
                      ),
                    );
                  },
                ),
              ),
            ),
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 32),
                  // Title
                  Text(
                    widget.t('hook_results_title'),
                    style: AppTheme.headingLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  // Animated score circle
                  AnimatedBuilder(
                    animation: _countUpAnimation,
                    builder: (context, child) {
                      final animPct = _countUpAnimation.value * percentage;
                      final displayScore =
                          (_countUpAnimation.value * widget.score).round();
                      return SizedBox(
                        width: 160,
                        height: 160,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Background ring
                            SizedBox(
                              width: 160,
                              height: 160,
                              child: CircularProgressIndicator(
                                value: 1.0,
                                strokeWidth: 8,
                                color:
                                    AppTheme.overlay.withValues(alpha: 0.08),
                                strokeCap: StrokeCap.round,
                              ),
                            ),
                            // Filled ring
                            SizedBox(
                              width: 160,
                              height: 160,
                              child: CircularProgressIndicator(
                                value: animPct,
                                strokeWidth: 8,
                                color: accent,
                                strokeCap: StrokeCap.round,
                              ),
                            ),
                            // Score text
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '$displayScore/${widget.total}',
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.textPrimary,
                                    letterSpacing: -1,
                                  ),
                                ),
                                Text(
                                  '${(animPct * 100).round()}%',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: accent,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  // Score message
                  Text(
                    _getScoreMessage(),
                    style: AppTheme.headingSmall.copyWith(
                      color: accent,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  // Topic
                  Text(
                    widget.topic,
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.textTertiary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  // Continue button
                  SizedBox(
                    width: double.infinity,
                    height: AppTheme.buttonHeight,
                    child: ElevatedButton(
                      onPressed: widget.onContinue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryCyan,
                        foregroundColor: AppTheme.isDark ? Colors.black : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMedium),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        widget.t('hook_continue'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          ),
        ],
      ),
    );
  }
}

/// Simple confetti painter for high-score celebrations.
class _ConfettiPainter extends CustomPainter {
  final double progress;
  final Color accent;
  final Random _random = Random(42); // Fixed seed for consistent particles

  _ConfettiPainter({required this.progress, required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;

    final colors = [
      accent,
      Colors.amber,
      Colors.cyan,
      Colors.pink.shade300,
      Colors.purple.shade300,
    ];

    for (int i = 0; i < 30; i++) {
      final x = _random.nextDouble() * size.width;
      final startY = -20.0 + _random.nextDouble() * size.height * 0.3;
      final endY = size.height + 20;
      final y = startY + (endY - startY) * progress;
      final opacity = (1.0 - progress).clamp(0.0, 1.0);
      final rotation = progress * _random.nextDouble() * 6.28;

      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: opacity * 0.8)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: 4 + _random.nextDouble() * 4,
          height: 6 + _random.nextDouble() * 6,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
