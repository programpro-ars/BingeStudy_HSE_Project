import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';

/// Minimalistic combo multiplier badge shown during study sessions.
///
/// Displays the current XP multiplier (e.g. "2.0x") with a fire icon
/// and a subtle glow. No background container — just icon, text, and shadow.
class ComboBadge extends StatefulWidget {
  final double multiplier;
  final int streak;

  const ComboBadge({
    super.key,
    required this.multiplier,
    required this.streak,
  });

  @override
  State<ComboBadge> createState() => _ComboBadgeState();
}

class _ComboBadgeState extends State<ComboBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  bool _wasVisible = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.2), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 0.95), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    if (widget.multiplier > 1.0) {
      _wasVisible = true;
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(ComboBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isVisible = widget.multiplier > 1.0;

    if (isVisible && !_wasVisible) {
      // Entrance: fade + scale in
      _controller.forward(from: 0);
    } else if (isVisible && widget.multiplier != oldWidget.multiplier) {
      // Multiplier changed: pulse
      _controller.forward(from: 0);
    }

    _wasVisible = isVisible;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.multiplier <= 1.0) return const SizedBox.shrink();

    final color = _colorForMultiplier(widget.multiplier);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          ),
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department,
            color: color,
            size: 20,
            shadows: [
              Shadow(
                color: color.withValues(alpha: 0.5),
                blurRadius: 10,
              ),
            ],
          ),
          const SizedBox(width: 2),
          Text(
            '${widget.multiplier.toStringAsFixed(1)}x',
            style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              shadows: [
                Shadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _colorForMultiplier(double m) {
    if (m >= 3.0) return AppTheme.primaryOrange;
    if (m >= 2.0) return AppTheme.primaryCyan;
    return AppTheme.primaryGreen;
  }
}
