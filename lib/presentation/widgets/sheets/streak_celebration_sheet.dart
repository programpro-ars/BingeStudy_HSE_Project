import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_theme.dart';
import '../../../core/localization/translations.dart';
import '../../../core/providers/bridge_providers.dart';
import '../../../core/services/platform/haptic_service.dart';
import '../glass_container_widget.dart';

/// Full-screen streak celebration overlay with fire theme and confetti.
///
/// Shows on app launch when the user's consecutive study streak matches
/// the celebration schedule (days 2-7, then every 5 days from 10).
class StreakCelebrationSheet extends ConsumerStatefulWidget {
  final int streak;
  final String language;

  const StreakCelebrationSheet({
    super.key,
    required this.streak,
    required this.language,
  });

  static Future<void> show(
    BuildContext context,
    WidgetRef ref, {
    required int streak,
    required String language,
  }) async {
    // Fire sound + haptic immediately
    ref.read(soundServiceProvider).streakMilestone();
    ref.read(hapticServiceProvider).streakMilestone(streak);

    await Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        opaque: false,
        pageBuilder: (_, _, _) =>
            StreakCelebrationSheet(streak: streak, language: language),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity:
              CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
        transitionDuration: AppTheme.animationNormal,
        reverseTransitionDuration: AppTheme.animationNormal,
      ),
    );
  }

  @override
  ConsumerState<StreakCelebrationSheet> createState() => _StreakCelebrationSheetState();
}

class _StreakCelebrationSheetState extends ConsumerState<StreakCelebrationSheet>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _floatController;
  late AnimationController _ringController;
  late AnimationController _pulseController;
  late ConfettiController _confettiController;

  // Staggered animations
  late Animation<double> _backdropAnimation;
  late Animation<double> _iconScaleAnimation;
  late Animation<double> _ringAnimation;
  late Animation<double> _starburstAnimation;
  late Animation<double> _numberAnimation;
  late Animation<double> _subtitleAnimation;
  late Animation<double> _buttonAnimation;

  IHapticService get _haptics => ref.read(hapticServiceProvider);

  String _t(String key) => Translations.get(key, widget.language);

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
    _setupAnimations();
    _startAnimations();
  }

  void _setupAnimations() {
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // Backdrop (0-25%)
    _backdropAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0, 0.25, curve: Curves.easeOut),
      ),
    );

    // Fire icon scale with bounce (8-45%)
    _iconScaleAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.08, 0.45, curve: Curves.elasticOut),
      ),
    );

    // Ring expansion (15-55%)
    _ringAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.15, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    // Starburst rays (20-50%)
    _starburstAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.2, 0.5, curve: Curves.easeOutCubic),
      ),
    );

    // Number + label (30-55%)
    _numberAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.3, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    // Subtitle (40-65%)
    _subtitleAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.4, 0.65, curve: Curves.easeOut),
      ),
    );

    // Button (65-100%)
    _buttonAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.65, 1, curve: Curves.easeOutCubic),
      ),
    );
  }

  void _startAnimations() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _mainController.forward();
      _floatController.repeat(reverse: true);
      _ringController.repeat();
      _pulseController.repeat(reverse: true);

      // Fire confetti when icon lands
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _confettiController.play();
      });
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _floatController.dispose();
    _ringController.dispose();
    _pulseController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _handleDismiss() {
    _haptics.buttonTap();
    _mainController.reverse().then((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  String _getMotivationalMessage() {
    final streak = widget.streak;
    if (streak >= 365) return _t('streak_celebrate_year');
    if (streak >= 100) return _t('streak_celebrate_legend');
    if (streak >= 30) return _t('streak_celebrate_month');
    if (streak >= 10) return _t('streak_celebrate_dedicated');
    if (streak >= 6) return _t('streak_celebrate_week');
    if (streak >= 4) return _t('streak_celebrate_rolling');
    return _t('streak_celebrate_building');
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _mainController,
          _floatController,
          _ringController,
          _pulseController,
        ]),
        builder: (context, child) {
          return Stack(
            children: [
              // Backdrop
              Container(
                color: (AppTheme.isDark ? Colors.black : const Color(0xFFF5F0EB))
                    .withValues(alpha: (AppTheme.isDark ? 0.9 : 0.95) * _backdropAnimation.value),
                child: GlassContainer(
                  sigma: 25 * _backdropAnimation.value,
                  child: const SizedBox.expand(),
                ),
              ),

              // Confetti
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  maxBlastForce: 30,
                  minBlastForce: 10,
                  emissionFrequency: 0.05,
                  numberOfParticles: 20,
                  gravity: 0.15,
                  shouldLoop: false,
                  colors: AppTheme.confettiColors,
                ),
              ),

              // Main content
              SafeArea(
                child: Center(
                  child: _buildContent(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent() {
    final floatOffset = math.sin(_floatController.value * math.pi) * 6;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Animated fire icon with rings and starburst
          Transform.translate(
            offset: Offset(0, -floatOffset),
            child: _buildFireWithRings(),
          ),

          const SizedBox(height: 32),

          // "Day X" number
          Transform.translate(
            offset: Offset(0, 20 * (1 - _numberAnimation.value)),
            child: Opacity(
              opacity: _numberAnimation.value.clamp(0.0, 1.0),
              child: Column(
                children: [
                  Text(
                    '${widget.streak}',
                    style: TextStyle(
                      color: AppTheme.isDark ? Colors.white : const Color(0xFF2D2D2D),
                      fontSize: 72,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                      letterSpacing: -2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.streak == 1
                        ? _t('day_streak')
                        : '${_t('days_streak')} ${_t('streak')}',
                    style: TextStyle(
                      color: AppTheme.isDark
                          ? AppTheme.primaryOrange.withValues(alpha: 0.9)
                          : const Color(0xFFBF360C),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Motivational subtitle
          Opacity(
            opacity: _subtitleAnimation.value.clamp(0.0, 1.0),
            child: Text(
              _getMotivationalMessage(),
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 48),

          // Buttons row
          Transform.translate(
            offset: Offset(0, 30 * (1 - _buttonAnimation.value)),
            child: Opacity(
              opacity: _buttonAnimation.value.clamp(0.0, 1.0),
              child: GestureDetector(
                onTap: _handleDismiss,
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: AppTheme.borderRadiusLarge,
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primaryOrange,
                        AppTheme.primaryAmber,
                      ],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _t('streak_celebrate_continue'),
                      style: TextStyle(
                        color: AppTheme.isDark ? Colors.black : Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFireWithRings() {
    final ringRotation = _ringController.value * 2 * math.pi;
    final pulseScale = 1.0 + _pulseController.value * 0.06;

    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Starburst rays
          ..._buildStarburstRays(),

          // Pulsing glow behind everything
          Transform.scale(
            scale: _ringAnimation.value * pulseScale,
            child: Opacity(
              opacity: (_ringAnimation.value * 0.4).clamp(0.0, 1.0),
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.primaryOrange.withValues(alpha: 0.2),
                      AppTheme.primaryAmber.withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Outer rotating dashed ring
          Transform.rotate(
            angle: ringRotation,
            child: Transform.scale(
              scale: _ringAnimation.value,
              child: Opacity(
                opacity: (_ringAnimation.value * 0.5).clamp(0.0, 1.0),
                child: CustomPaint(
                  size: const Size(190, 190),
                  painter: _DashedRingPainter(
                    color: AppTheme.primaryOrange,
                    dashCount: 24,
                    strokeWidth: 1.5,
                  ),
                ),
              ),
            ),
          ),

          // Inner rotating ring (opposite direction)
          Transform.rotate(
            angle: -ringRotation * 0.7,
            child: Transform.scale(
              scale: _ringAnimation.value,
              child: Opacity(
                opacity: (_ringAnimation.value * 0.35).clamp(0.0, 1.0),
                child: Container(
                  width: 155,
                  height: 155,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.primaryAmber,
                      width: 1,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Third ring — slow, deep orange
          Transform.rotate(
            angle: ringRotation * 0.3,
            child: Transform.scale(
              scale: _ringAnimation.value * 0.95,
              child: Opacity(
                opacity: (_ringAnimation.value * 0.2).clamp(0.0, 1.0),
                child: Container(
                  width: 170,
                  height: 170,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.deepOrange,
                      width: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Glow background behind icon
          Transform.scale(
            scale: _iconScaleAnimation.value * pulseScale,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.primaryOrange.withValues(alpha: 0.3),
                    AppTheme.primaryAmber.withValues(alpha: 0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Fire icon
          Transform.scale(
            scale: _iconScaleAnimation.value,
            child: Icon(
              CupertinoIcons.flame_fill,
              size: 80,
              color: AppTheme.primaryOrange,
              shadows: [
                Shadow(
                  color: AppTheme.primaryOrange.withValues(alpha: 0.6),
                  blurRadius: 20,
                ),
                Shadow(
                  color: AppTheme.primaryAmber.withValues(alpha: 0.3),
                  blurRadius: 40,
                ),
              ],
            ),
          ),

          // Orbiting sparkles
          ..._buildSparkles(ringRotation),
        ],
      ),
    );
  }

  List<Widget> _buildStarburstRays() {
    if (_starburstAnimation.value <= 0) return [];

    return List.generate(12, (index) {
      final angle = index * math.pi / 6;
      final progress = _starburstAnimation.value;
      final rayLength = 100.0 * progress;
      final opacity = (progress * (1.0 - progress) * 3).clamp(0.0, AppTheme.isDark ? 0.6 : 0.8);

      return Positioned(
        left: 100,
        top: 100,
        child: Transform.rotate(
          angle: angle,
          child: Opacity(
            opacity: opacity,
            child: Container(
              width: 1.5,
              height: rayLength,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    if (index.isEven)
                      AppTheme.primaryOrange.withValues(alpha: 0.8)
                    else
                      AppTheme.primaryAmber.withValues(alpha: 0.6),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  List<Widget> _buildSparkles(double rotation) {
    return List.generate(10, (index) {
      final angle = (index * math.pi / 5) + rotation * 0.5;
      final radius = index.isEven ? 85.0 : 68.0;
      final x = math.cos(angle) * radius;
      final y = math.sin(angle) * radius;
      final size = 2.0 + (index % 3) * 2;

      // Twinkle effect
      final twinkle =
          (math.sin(rotation * 2 + index * 1.2) * 0.5 + 0.5).clamp(0.0, 1.0);
      final opacity = _ringAnimation.value * (0.2 + twinkle * 0.6);

      final colors = AppTheme.isDark
          ? [AppTheme.primaryOrange, AppTheme.primaryAmber, Colors.yellow, Colors.white]
          : [AppTheme.primaryOrange, AppTheme.primaryAmber, const Color(0xFFE65100), const Color(0xFFBF360C)];

      return Positioned(
        left: 100 + x - size / 2,
        top: 100 + y - size / 2,
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors[index % colors.length],
              boxShadow: size > 3
                  ? [
                      BoxShadow(
                        color: colors[index % colors.length]
                            .withValues(alpha: 0.6),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
          ),
        ),
      );
    });
  }
}

/// Draws a dashed circle ring
class _DashedRingPainter extends CustomPainter {
  final Color color;
  final int dashCount;
  final double strokeWidth;

  _DashedRingPainter({
    required this.color,
    required this.dashCount,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final radius = size.width / 2;
    final center = Offset(size.width / 2, size.height / 2);
    final dashAngle = (2 * math.pi) / dashCount;
    const gapRatio = 0.4;

    for (int i = 0; i < dashCount; i++) {
      final startAngle = i * dashAngle;
      final sweepAngle = dashAngle * (1 - gapRatio);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRingPainter oldDelegate) => false;
}
