import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/app_theme.dart';
import '../../../core/constants/constants.dart';
import '../../../core/localization/translations.dart';
import '../../../core/services/progress/xp_service.dart';
import '../glass_container_widget.dart';

/// Modern frosted-glass XP notification displayed in the top right corner.
///
/// Shows XP gained with a clean bolt icon. Level up appears as a subtle
/// second row below the XP text. Dismissible by tap or swipe right.
/// Auto-dismisses after [AppConstants.xpNotificationDuration].
class XPNotificationWidget extends StatefulWidget {
  final XPGainResult xpResult;
  final VoidCallback onDismiss;
  final String language;

  const XPNotificationWidget({
    super.key,
    required this.xpResult,
    required this.onDismiss,
    this.language = 'en',
  });

  @override
  State<XPNotificationWidget> createState() => _XPNotificationWidgetState();
}

class _XPNotificationWidgetState extends State<XPNotificationWidget>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _boltController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _boltPulse;
  late Animation<double> _levelScale;
  Timer? _autoDismissTimer;
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();

    _slideController = AnimationController(
      duration: AppTheme.animationNormal,
      vsync: this,
    );

    _slideAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOut),
    );

    // Bolt glow pulse
    _boltController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _boltPulse = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 60),
    ]).animate(CurvedAnimation(parent: _boltController, curve: Curves.easeOut));

    _levelScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _slideController,
        curve: const Interval(0.5, 1.0, curve: Curves.elasticOut),
      ),
    );

    _slideController.forward();
    _boltController.forward();

    _autoDismissTimer = Timer(AppConstants.xpNotificationDuration, _dismiss);
  }

  void _dismiss() {
    if (_dismissing) return;
    _dismissing = true;
    _autoDismissTimer?.cancel();
    _slideController.reverse().then((_) {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _slideController.dispose();
    _boltController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return AnimatedBuilder(
      animation: Listenable.merge([_slideController, _boltController]),
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_slideAnimation.value * 80, 0),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: child,
          ),
        );
      },
      child: Material(
        type: MaterialType.transparency,
        child: GestureDetector(
          onTap: _dismiss,
          onHorizontalDragEnd: (details) {
            if (details.velocity.pixelsPerSecond.dx > 100) _dismiss();
          },
          child: Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: EdgeInsets.only(top: topPadding + 12, right: 16),
            child: GlassContainer(
              sigma: 20,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.overlay.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.overlay.withValues(alpha: 0.12),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // XP row
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedBuilder(
                          animation: _boltPulse,
                          builder: (context, child) => Transform.scale(
                            scale: _boltPulse.value,
                            child: child,
                          ),
                          child: Icon(
                            Icons.bolt_rounded,
                            color: AppTheme.primaryYellow,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '+${widget.xpResult.totalXP} ${Translations.get('xp', widget.language)}',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    // Level up row
                    if (widget.xpResult.leveledUp) ...[
                      const SizedBox(height: 4),
                      AnimatedBuilder(
                        animation: _levelScale,
                        builder: (context, child) => Transform.scale(
                          scale: _levelScale.value,
                          child: Opacity(
                            opacity: _levelScale.value.clamp(0.0, 1.0),
                            child: child,
                          ),
                        ),
                        child: Text(
                          '${Translations.get('level_short', widget.language)} ${widget.xpResult.newLevel}',
                          style: const TextStyle(
                            color: AppTheme.xpPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}
