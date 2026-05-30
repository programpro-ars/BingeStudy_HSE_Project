import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';
import '../../pages/learn/learn_page_state.dart';

/// Floating XP coin popup that animates upward on each correct answer.
///
/// Replaces the old static badge with individual "+N" popups that
/// scale in, float upward, and fade out.
class XPFeedBadge extends StatefulWidget {
  final int estimatedSessionXP;
  final AnswerFeedbackEvent? lastFeedback;

  const XPFeedBadge({
    super.key,
    required this.estimatedSessionXP,
    this.lastFeedback,
  });

  @override
  State<XPFeedBadge> createState() => _XPFeedBadgeState();
}

class _PopupEntry {
  final int xp;
  final AnimationController controller;
  final UniqueKey key;

  _PopupEntry({
    required this.xp,
    required this.controller,
  }) : key = UniqueKey();
}

class _XPFeedBadgeState extends State<XPFeedBadge>
    with TickerProviderStateMixin {
  final List<_PopupEntry> _entries = [];
  DateTime? _lastEventTimestamp;

  @override
  void initState() {
    super.initState();
    _lastEventTimestamp = widget.lastFeedback?.timestamp;
  }

  @override
  void didUpdateWidget(XPFeedBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    final feedback = widget.lastFeedback;
    if (feedback != null &&
        feedback.isCorrect &&
        feedback.timestamp != _lastEventTimestamp) {
      _lastEventTimestamp = feedback.timestamp;
      _spawnPopup(feedback.estimatedXP);
    }
  }

  void _spawnPopup(int xp) {
    if (xp <= 0) return;

    final controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    final entry = _PopupEntry(xp: xp, controller: controller);

    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (mounted) {
          setState(() => _entries.remove(entry));
        }
        controller.dispose();
      }
    });

    setState(() => _entries.add(entry));
    controller.forward();
  }

  @override
  void dispose() {
    for (final entry in _entries) {
      entry.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60,
      height: 50,
      child: Stack(
        clipBehavior: Clip.none,
        children: _entries.map(_buildPopup).toList(),
      ),
    );
  }

  Widget _buildPopup(_PopupEntry entry) {
    final controller = entry.controller;

    // Scale: 0 → 1.0 in first 25%
    final scale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: controller,
        curve: const Interval(0.0, 0.25, curve: Curves.elasticOut),
      ),
    );

    // Float upward: 0 → -40px over full duration
    final translateY = Tween<double>(begin: 0.0, end: -40.0).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeOut),
    );

    // Fade out: 1.0 → 0.0 in last 40%
    final opacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: controller,
        curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
      ),
    );

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, translateY.value),
          child: Opacity(
            opacity: opacity.value.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: scale.value.clamp(0.0, 1.5),
              child: child,
            ),
          ),
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.bolt_rounded,
            color: AppTheme.primaryYellow,
            size: 16,
          ),
          const SizedBox(width: 2),
          Text(
            '+${entry.xp}',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
