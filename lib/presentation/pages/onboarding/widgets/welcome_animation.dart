import 'package:flutter/material.dart';
import '../../../../core/app_theme.dart';

/// Welcome screen with animated name display
class WelcomeScreen extends StatelessWidget {
  final String firstName;
  final String helloText;
  final String taglineText;
  final AnimationController welcomeController;
  final AnimationController particleController;
  final AnimationController pulseController;
  final AnimationController ringController;

  const WelcomeScreen({
    super.key,
    required this.firstName,
    required this.helloText,
    required this.taglineText,
    required this.welcomeController,
    required this.particleController,
    required this.pulseController,
    required this.ringController,
  });

  @override
  Widget build(BuildContext context) {
    final letters = firstName.split('');

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          // Animated particle background
          AnimatedBuilder(
            animation: particleController,
            builder: (context, _) => CustomPaint(
              size: MediaQuery.of(context).size,
              painter: WelcomeParticlePainter(
                progress: particleController.value,
                mainProgress: welcomeController.value,
              ),
            ),
          ),

          // Expanding rings behind name
          Center(
            child: AnimatedBuilder(
              animation: ringController,
              builder: (context, _) {
                final ringProgress =
                    Curves.easeOutCubic.transform(ringController.value);
                return Stack(
                  alignment: Alignment.center,
                  children: List.generate(3, (index) {
                    final delay = index * 0.15;
                    final adjustedProgress =
                        ((ringProgress - delay) / (1 - delay)).clamp(0.0, 1.0);
                    final scale = 0.3 + (adjustedProgress * 2.5);
                    final opacity = (1 - adjustedProgress) * 0.3;

                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: (index.isEven
                                    ? AppTheme.primaryCyan
                                    : AppTheme.primaryPurple)
                                .withValues(alpha: opacity),
                            width: 2,
                          ),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),

          // Main content
          Center(
            child: AnimatedBuilder(
              animation: Listenable.merge([welcomeController, pulseController]),
              builder: (context, child) {
                final progress = welcomeController.value;
                final pulseProgress = pulseController.value;

                final helloRaw = Curves.easeOutCubic
                    .transform((progress * 2.0).clamp(0.0, 1.0));
                final helloOpacity = helloRaw.clamp(0.0, 1.0);
                final glowIntensity = 0.15 + (pulseProgress * 0.15);

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // "Hello" text with wave animation
                    Opacity(
                      opacity: helloOpacity,
                      child: Transform.translate(
                        offset: Offset(0, (1 - helloRaw) * 20),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children:
                              helloText.split('').asMap().entries.map((entry) {
                            final letterDelay = entry.key * 0.05;
                            final letterProgress =
                                ((progress * 2 - letterDelay) / 0.8)
                                    .clamp(0.0, 1.0);
                            final bounce =
                                Curves.elasticOut.transform(letterProgress);

                            return Transform.translate(
                              offset: Offset(0, (1 - bounce) * -10),
                              child: Opacity(
                                opacity: letterProgress,
                                child: Text(
                                  entry.value,
                                  style: AppTheme.bodyLarge.copyWith(
                                    color: AppTheme.textTertiary,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w300,
                                    letterSpacing: 3,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // User's name with letter-by-letter animation
                    Container(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryCyan
                                .withValues(alpha: glowIntensity),
                            blurRadius: 60 + (pulseProgress * 20),
                            spreadRadius: 10,
                          ),
                          BoxShadow(
                            color: AppTheme.primaryPurple
                                .withValues(alpha: glowIntensity * 0.7),
                            blurRadius: 80 + (pulseProgress * 30),
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: letters.asMap().entries.map((entry) {
                          final index = entry.key;
                          final letter = entry.value;

                          final letterDelay = 0.15 + (index * 0.04);
                          final letterProgress =
                              ((progress - letterDelay) / 0.5).clamp(0.0, 1.0);
                          final easedProgress =
                              Curves.easeOutBack.transform(letterProgress);

                          final yOffset = (1 - easedProgress) * 60;
                          final scale = 0.3 + (easedProgress * 0.7);
                          final rotation = (1 - easedProgress) *
                              0.3 *
                              (index.isEven ? 1 : -1);
                          final opacity = letterProgress.clamp(0.0, 1.0);

                          return Transform.translate(
                            offset: Offset(0, yOffset),
                            child: Transform.scale(
                              scale: scale,
                              child: Transform.rotate(
                                angle: rotation,
                                child: Opacity(
                                  opacity: opacity,
                                  child: ShaderMask(
                                    shaderCallback: (bounds) => LinearGradient(
                                      colors: [
                                        AppTheme.primaryCyan,
                                        AppTheme.primaryPurple
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      transform:
                                          GradientRotation(progress * 0.5),
                                    ).createShader(bounds),
                                    child: Text(
                                      letter,
                                      style: const TextStyle(
                                        fontSize: 52,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        letterSpacing: -1,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Tagline
                    Builder(
                      builder: (context) {
                        final taglineProgress =
                            ((progress - 0.6) / 0.4).clamp(0.0, 1.0);
                        final taglineOpacity =
                            Curves.easeOut.transform(taglineProgress);

                        return Opacity(
                          opacity: taglineOpacity,
                          child: Transform.translate(
                            offset: Offset(0, (1 - taglineOpacity) * 10),
                            child: Text(
                              taglineText,
                              style: AppTheme.bodySmall.copyWith(
                                color: AppTheme.textDisabled,
                                fontSize: 14,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Particle painter for welcome animation
class WelcomeParticlePainter extends CustomPainter {
  final double progress;
  final double mainProgress;

  WelcomeParticlePainter({
    required this.progress,
    required this.mainProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (mainProgress < 0.1) return;

    final fadeIn = (mainProgress * 3).clamp(0.0, 1.0);
    final centerX = size.width / 2;
    final centerY = size.height / 2;

    for (int i = 0; i < 40; i++) {
      final seed = i * 137.5;
      final angle =
          (seed + progress * 360 * (i.isEven ? 1 : -1)) * 3.14159 / 180;
      final baseRadius = 80.0 + (i * 8);
      final radiusVariation = 20.0 * ((i % 5) / 5);
      final radius =
          baseRadius + radiusVariation + (progress * 30 * (i.isEven ? 1 : -1));

      final x = centerX + radius * _cos(angle);
      final y = centerY + radius * _sin(angle);

      final particleSize = 1.5 + (i % 4) * 0.8;
      final opacity = (0.15 + (i % 3) * 0.1) * fadeIn;

      final color = i % 3 == 0
          ? AppTheme.primaryCyan.withValues(alpha: opacity)
          : i % 3 == 1
              ? AppTheme.primaryPurple.withValues(alpha: opacity)
              : AppTheme.overlay.withValues(alpha: opacity * 0.5);

      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(x, y), particleSize, paint);

      if (i % 4 == 0) {
        final glowPaint = Paint()
          ..color = color.withValues(alpha: opacity * 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
        canvas.drawCircle(Offset(x, y), particleSize * 3, glowPaint);
      }
    }

    final linePaint = Paint()
      ..color = AppTheme.overlay.withValues(alpha: 0.03 * fadeIn)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 15; i++) {
      final seed1 = i * 137.5;
      final seed2 = (i + 1) * 137.5;
      final angle1 = (seed1 + progress * 360) * 3.14159 / 180;
      final angle2 = (seed2 + progress * 360) * 3.14159 / 180;
      final radius1 = 100.0 + (i * 12);
      final radius2 = 100.0 + ((i + 1) * 12);

      final x1 = centerX + radius1 * _cos(angle1);
      final y1 = centerY + radius1 * _sin(angle1);
      final x2 = centerX + radius2 * _cos(angle2);
      final y2 = centerY + radius2 * _sin(angle2);

      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), linePaint);
    }
  }

  static double _cos(double x) {
    x = x % (2 * 3.14159265359);
    double result = 1.0;
    double term = 1.0;
    for (int i = 1; i <= 10; i++) {
      term *= -x * x / ((2 * i - 1) * (2 * i));
      result += term;
    }
    return result;
  }

  static double _sin(double x) {
    x = x % (2 * 3.14159265359);
    double result = x;
    double term = x;
    for (int i = 1; i <= 10; i++) {
      term *= -x * x / ((2 * i) * (2 * i + 1));
      result += term;
    }
    return result;
  }

  @override
  bool shouldRepaint(WelcomeParticlePainter oldDelegate) =>
      progress != oldDelegate.progress ||
      mainProgress != oldDelegate.mainProgress;
}
