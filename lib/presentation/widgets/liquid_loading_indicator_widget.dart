import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import '../../core/app_theme.dart';

class LiquidLoadingIndicator extends StatefulWidget {
  const LiquidLoadingIndicator({super.key});

  @override
  State<LiquidLoadingIndicator> createState() => _LiquidLoadingIndicatorState();
}

class _LiquidLoadingIndicatorState extends State<LiquidLoadingIndicator>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _orbitController;
  late AnimationController _pulseController;
  late AnimationController _glowController;
  late AnimationController _rotateController;
  late Animation<double> _floatAnim;
  late Animation<double> _pulseAnim;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();

    // Floating animation for the character
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _floatAnim = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    // Orbiting particles animation
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat();

    // Pulse animation for the rings
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Glow animation
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);

    _glowAnim = Tween<double>(begin: 0.2, end: 0.5).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    // Smooth continuous rotation for the character
    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6000),
    )..repeat();
  }

  @override
  void dispose() {
    _floatController.dispose();
    _orbitController.dispose();
    _pulseController.dispose();
    _glowController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  // Pre-built static widgets to avoid recreation
  static const _innerRing = SizedBox(
    width: 95,
    height: 95,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.fromBorderSide(
          BorderSide(color: Color(0x1AFFFFFF), width: 1.5),
        ),
      ),
    ),
  );

  // Pre-built character widget (static, only position changes)
  Widget? _characterWidget;

  Widget _buildCharacterWidget() {
    return _characterWidget ??= Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppTheme.overlay.withValues(alpha: 0.2),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryCyan.withValues(alpha: 0.2),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/character.png',
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      height: 160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Glow effect - only rebuilds on glow controller changes
          AnimatedBuilder(
            animation: _glowController,
            builder: (context, _) {
              return Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryCyan
                          .withValues(alpha: _glowAnim.value * 0.4),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                    BoxShadow(
                      color: AppTheme.primaryPurple
                          .withValues(alpha: _glowAnim.value * 0.3),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
              );
            },
          ),

          // Pulsing rings - only rebuilds on pulse controller changes
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  // Outer pulsing ring
                  Transform.scale(
                    scale: _pulseAnim.value,
                    child: Container(
                      width: 130,
                      height: 130,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.primaryCyan.withValues(alpha: 0.1),
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                  // Middle ring
                  Transform.scale(
                    scale: 1.0 + (1.0 - _pulseAnim.value) * 0.5,
                    child: Container(
                      width: 115,
                      height: 115,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppTheme.primaryCyan.withValues(alpha: 0.08),
                            AppTheme.primaryPurple.withValues(alpha: 0.08),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          // Orbiting particles - only rebuilds on orbit controller changes
          AnimatedBuilder(
            animation: _orbitController,
            builder: (context, _) {
              return Stack(
                alignment: Alignment.center,
                children: List.generate(6, (index) {
                  final angle = (_orbitController.value * 2 * math.pi) +
                      (index * math.pi / 3);
                  final radius = 55.0 + (index % 2 == 0 ? 5 : 0);
                  final particleSize = 4.0 + (index % 3);
                  final opacity = 0.3 + (math.sin(angle * 2) * 0.3).abs();

                  return Transform.translate(
                    offset: Offset(
                      math.cos(angle) * radius,
                      math.sin(angle) * radius,
                    ),
                    child: Container(
                      width: particleSize,
                      height: particleSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: index % 2 == 0
                            ? AppTheme.primaryCyan.withValues(alpha: opacity)
                            : AppTheme.primaryPurple.withValues(alpha: opacity),
                        boxShadow: [
                          BoxShadow(
                            color: index % 2 == 0
                                ? AppTheme.primaryCyan
                                    .withValues(alpha: opacity * 0.5)
                                : AppTheme.primaryPurple
                                    .withValues(alpha: opacity * 0.5),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              );
            },
          ),

          // Inner ring - completely static, no rebuild needed
          _innerRing,

          // Floating + rotating character
          AnimatedBuilder(
            animation: Listenable.merge([_floatController, _rotateController]),
            child: _buildCharacterWidget(), // Preserved child
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _floatAnim.value),
                child: Transform.rotate(
                  angle: _rotateController.value * 2 * math.pi,
                  child: child,
                ),
              );
            },
          ),

          // Sparkle effects - only rebuilds on glow controller changes
          AnimatedBuilder(
            animation: _glowController,
            builder: (context, _) {
              return Stack(
                alignment: Alignment.center,
                children: List.generate(3, (index) {
                  final sparkleAngle = (_glowController.value * math.pi * 2) +
                      (index * math.pi * 2 / 3);
                  const sparkleRadius = 45.0;
                  final sparkleOpacity =
                      (math.sin(sparkleAngle * 3) * 0.5 + 0.5).clamp(0.0, 1.0);

                  return Transform.translate(
                    offset: Offset(
                      math.cos(sparkleAngle) * sparkleRadius,
                      math.sin(sparkleAngle) * sparkleRadius,
                    ),
                    child: Opacity(
                      opacity: sparkleOpacity,
                      child: Icon(
                        CupertinoIcons.sparkles,
                        size: 8 + (index * 2),
                        color: AppTheme.textPrimary.withValues(alpha: 0.7),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }
}
