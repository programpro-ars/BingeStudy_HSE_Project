import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
import '../../core/providers/bridge_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/utils/responsive_utils.dart';

class SplashPage extends ConsumerStatefulWidget {
  final VoidCallback onComplete;
  final Duration minimumDuration;

  const SplashPage({
    super.key,
    required this.onComplete,
    this.minimumDuration = const Duration(milliseconds: 2200),
  });

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with TickerProviderStateMixin {
  // Entry controller: plays once for the intro animation
  late AnimationController _controller;
  // Loop controller: repeats indefinitely to keep particles/glow alive
  late AnimationController _loopController;

  // Cached animations
  late Animation<double> _entryProgress;
  late Animation<double> _ringProgress;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _loopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();

    // Entry animation (0.0 - 0.4)
    _entryProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOutCubic),
      ),
    );

    // Ring expansion (0.1 - 0.7)
    _ringProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.1, 0.7, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();

    // Play app start chime once SoundService is likely initialized
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) ref.read(soundServiceProvider).appStart();
    });

    Future.delayed(widget.minimumDuration, () {
      if (mounted) widget.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _loopController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild when theme changes so splash matches light/dark mode
    ref.watch(settingsProvider.select((s) => s.themeMode));

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: AnimatedBuilder(
        animation: Listenable.merge([_controller, _loopController]),
        builder: (context, _) {
          final entry = _entryProgress.value;
          final ring = _ringProgress.value;
          final loopValue = _loopController.value;

          // Sine wave for subtle pulsing glow (driven by looping controller)
          final glowIntensity =
              0.2 + (math.sin(loopValue * math.pi * 4) * 0.1);

          return Stack(
            children: [
              // Lightweight particle background
              CustomPaint(
                size: MediaQuery.of(context).size,
                painter: _SplashParticlePainter(
                  progress: entry,
                  time: loopValue,
                ),
              ),

              // Expanding rings behind logo
              Center(
                child: _buildExpandingRings(ring),
              ),

              // Main content
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo with glow
                    _buildLogo(context, entry, glowIntensity),

                    const SizedBox(height: 32),

                    // App name with letter animation
                    _buildAppName(entry),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildExpandingRings(double progress) {
    // Only 2 rings for efficiency
    return Stack(
      alignment: Alignment.center,
      children: List.generate(2, (index) {
        final delay = index * 0.2;
        final adjustedProgress =
            ((progress - delay) / (1 - delay)).clamp(0.0, 1.0);
        final scale = 0.4 + (adjustedProgress * 2.0);
        final opacity = (1 - adjustedProgress) * 0.25;

        return Transform.scale(
          scale: scale,
          child: Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: (index.isEven
                        ? AppTheme.primaryCyan
                        : AppTheme.primaryPurple)
                    .withValues(alpha: opacity * (AppTheme.isDark ? 1.0 : 0.8)),
                width: AppTheme.isDark ? 1.5 : 1.0,
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildLogo(BuildContext context, double entry, double glowIntensity) {
    final logoSize = ResponsiveUtils.logoSize(context);
    final scale = 0.7 + (Curves.easeOutBack.transform(entry) * 0.3);
    final opacity = Curves.easeOut.transform(entry);

    return Opacity(
      opacity: opacity,
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: logoSize,
          height: logoSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: AppTheme.isDark
                ? [
                    BoxShadow(
                      color: AppTheme.primaryCyan
                          .withValues(alpha: glowIntensity),
                      blurRadius: 50,
                      spreadRadius: 8,
                    ),
                  ]
                : [
                    BoxShadow(
                      color: AppTheme.primaryCyan
                          .withValues(alpha: glowIntensity * 0.4),
                      blurRadius: 40,
                      spreadRadius: 4,
                    ),
                    const BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 30,
                      spreadRadius: 2,
                    ),
                  ],
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/icon.png',
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppName(double entry) {
    const appName = 'Binge Study';
    final letters = appName.split('');

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: letters.asMap().entries.map((e) {
        final index = e.key;
        final letter = e.value;

        // Stagger delay for each letter
        final letterDelay = 0.3 + (index * 0.03);
        final letterProgress = ((entry - letterDelay) / 0.4).clamp(0.0, 1.0);
        final easedProgress = Curves.easeOutBack.transform(letterProgress);

        // Drop-in effect
        final yOffset = (1 - easedProgress) * 30;
        final scale = 0.5 + (easedProgress * 0.5);
        final opacity = letterProgress;

        // Space handling
        if (letter == ' ') {
          return SizedBox(width: opacity > 0 ? 8 : 0);
        }

        return Transform.translate(
          offset: Offset(0, yOffset),
          child: Transform.scale(
            scale: scale,
            child: Opacity(
              opacity: opacity,
              child: Text(
                letter,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Lightweight particle painter - only 10 particles with simple calculations
class _SplashParticlePainter extends CustomPainter {
  final double progress;
  final double time;

  // Reuse paint object
  static final Paint _particlePaint = Paint()..style = PaintingStyle.fill;

  // Pre-calculated particle positions (golden angle distribution)
  static const int _particleCount = 10;
  static const double _goldenAngle = 2.39996; // ~137.5 degrees in radians

  _SplashParticlePainter({required this.progress, required this.time});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress < 0.1) return; // Don't paint until entry starts

    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.shortestSide * 0.4;
    final fadeIn = ((progress - 0.1) / 0.3).clamp(0.0, 1.0);

    for (int i = 0; i < _particleCount; i++) {
      final angle = i * _goldenAngle + (time * 2 * math.pi);
      final radiusOffset = 0.5 + (i / _particleCount) * 0.5;
      final radius = maxRadius * radiusOffset;

      final x = center.dx + math.cos(angle) * radius;
      final y = center.dy + math.sin(angle) * radius;

      // Twinkle effect
      final twinkle = 0.3 + (math.sin(time * 4 * math.pi + i * 0.7) * 0.3 + 0.3);
      final alpha = fadeIn * twinkle;

      // Alternate colors
      final color = i % 3 == 0
          ? AppTheme.primaryCyan
          : i % 3 == 1
              ? AppTheme.primaryPurple
              : AppTheme.textPrimary;

      _particlePaint.color = color.withValues(alpha: alpha * (AppTheme.isDark ? 0.6 : 0.5));

      // Small particles for efficiency
      canvas.drawCircle(Offset(x, y), 2.0, _particlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SplashParticlePainter oldDelegate) {
    return oldDelegate.time != time || oldDelegate.progress != progress;
  }
}
