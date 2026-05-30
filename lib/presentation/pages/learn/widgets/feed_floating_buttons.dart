import 'package:flutter/material.dart';
import '../../../../core/app_theme.dart';
import '../../../widgets/glass_container_widget.dart';

/// Liquid glass circular buttons floating at the top-right of the quiz feed.
///
/// - Lamp bulb: show solution (or "answer first" tooltip if unanswered)
/// - X: finish session
class FeedFloatingButtons extends StatelessWidget {
  final bool hasAnsweredCurrent;
  final String answerFirstLabel;
  final VoidCallback onShowSolution;
  final VoidCallback onFinish;

  const FeedFloatingButtons({
    super.key,
    required this.hasAnsweredCurrent,
    required this.answerFirstLabel,
    required this.onShowSolution,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _GlassCircleButton(
          icon: Icons.lightbulb_outline,
          iconColor: Colors.amber.withValues(alpha: 0.45),
          onTap: () {
            if (hasAnsweredCurrent) {
              onShowSolution();
            } else {
              _showAnswerFirstHint(context);
            }
          },
        ),
        const SizedBox(width: 16),
        _GlassCircleButton(
          icon: Icons.close,
          iconColor: AppTheme.textPrimary.withValues(alpha: 0.4),
          onTap: onFinish,
        ),
      ],
    );
  }

  void _showAnswerFirstHint(BuildContext context) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _AnswerFirstTooltip(
        label: answerFirstLabel,
        onDismiss: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
  }
}

class _GlassCircleButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _GlassCircleButton({
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: GlassContainer(
            sigma: 18,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.overlay.withValues(alpha: 0.06),
                    AppTheme.overlay.withValues(alpha: 0.02),
                  ],
                ),
                border: Border.all(
                  color: AppTheme.overlay.withValues(alpha: 0.08),
                  width: 0.5,
                ),
              ),
              child: Icon(icon, color: iconColor, size: 16),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnswerFirstTooltip extends StatefulWidget {
  final String label;
  final VoidCallback onDismiss;

  const _AnswerFirstTooltip({
    required this.label,
    required this.onDismiss,
  });

  @override
  State<_AnswerFirstTooltip> createState() => _AnswerFirstTooltipState();
}

class _AnswerFirstTooltipState extends State<_AnswerFirstTooltip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 15),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 55),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
    ]).animate(_controller);
    _slide = Tween<Offset>(
      begin: const Offset(0.3, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
    ));
    _controller.forward().then((_) => widget.onDismiss());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Positioned(
      top: topPadding + 16,
      right: 96,
      child: SlideTransition(
        position: _slide,
        child: FadeTransition(
          opacity: _opacity,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.overlay.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.overlay.withValues(alpha: 0.1),
                  ),
                ),
                child: Text(
                  widget.label,
                  style: TextStyle(
                    color: AppTheme.textPrimary.withValues(alpha: 0.7),
                    fontSize: 13,
                    decoration: TextDecoration.none,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              CustomPaint(
                size: const Size(6, 10),
                painter: _TrianglePainter(
                  color: AppTheme.overlay.withValues(alpha: 0.15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  final Color color;

  const _TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, size.height / 2)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter old) => old.color != color;
}
