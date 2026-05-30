import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
import '../../core/providers/bridge_providers.dart';
import 'glass_container_widget.dart';

/// Achievement data for notification display
class AchievementNotificationData {
  final String id;
  final String title;
  final String description;
  final String imagePath;
  final Color categoryColor;
  final String unlockedLabel;
  final int tier;

  const AchievementNotificationData({
    required this.id,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.categoryColor,
    this.unlockedLabel = 'Achievement Unlocked!',
    this.tier = 1,
  });
}

/// Minimalistic achievement notification overlay
class AchievementNotification extends ConsumerStatefulWidget {
  final AchievementNotificationData achievement;
  final VoidCallback onDismiss;
  final bool hapticsEnabled;
  final bool soundEnabled;

  const AchievementNotification({
    super.key,
    required this.achievement,
    required this.onDismiss,
    this.hapticsEnabled = true,
    this.soundEnabled = true,
  });

  @override
  ConsumerState<AchievementNotification> createState() =>
      _AchievementNotificationState();
}

class _AchievementNotificationState extends ConsumerState<AchievementNotification>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _slideAnimation = Tween<double>(begin: -1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    // Trigger tier-aware haptic and sound celebration
    if (widget.hapticsEnabled) {
      ref.read(hapticServiceProvider).achievementUnlocked(widget.achievement.tier);
    }
    if (widget.soundEnabled) {
      ref.read(soundServiceProvider).achievementUnlocked(widget.achievement.tier);
    }

    // Start animation
    _controller.forward();

    // Auto-dismiss after delay
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        _dismiss();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _dismiss() {
    _controller.reverse().then((_) {
      if (mounted) {
        widget.onDismiss();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value * 100),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: child,
            ),
          ),
        );
      },
      child: Padding(
        padding: EdgeInsets.only(
          top: topPadding + 12,
          left: 16,
          right: 16,
        ),
        child: GestureDetector(
          onTap: _dismiss,
          onVerticalDragEnd: (details) {
            if (details.velocity.pixelsPerSecond.dy < -100) {
              _dismiss();
            }
          },
          child: GlassContainer(
            borderRadius: AppTheme.borderRadiusLarge,
            sigma: 20,
            child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      widget.achievement.categoryColor.withValues(alpha: 0.2),
                      widget.achievement.categoryColor.withValues(alpha: 0.08),
                    ],
                  ),
                  borderRadius: AppTheme.borderRadiusLarge,
                  border: Border.all(
                    color:
                        widget.achievement.categoryColor.withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.achievement.categoryColor
                          .withValues(alpha: 0.25),
                      blurRadius: 20,
                      spreadRadius: 0,
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Achievement image
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        borderRadius: AppTheme.borderRadiusMedium,
                        border: Border.all(
                          color: widget.achievement.categoryColor
                              .withValues(alpha: 0.5),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: widget.achievement.categoryColor
                                .withValues(alpha: 0.3),
                            blurRadius: 8,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          widget.achievement.imagePath,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Text content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.emoji_events_rounded,
                                color: AppTheme.primaryAmber,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                widget.achievement.unlockedLabel,
                                style: TextStyle(
                                  color: AppTheme.primaryAmber,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.achievement.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.achievement.description,
                            style: TextStyle(
                              color: AppTheme.textPrimary.withValues(alpha: 0.6),
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Dismiss hint
                    Icon(
                      CupertinoIcons.chevron_up,
                      color: AppTheme.textPrimary.withValues(alpha: 0.3),
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
  }
}




/// Overlay manager for showing achievement notifications
class AchievementNotificationOverlay {
  static OverlayEntry? _currentEntry;
  static final List<AchievementNotificationData> _queue = [];
  static const int _maxQueueSize = 20;
  static bool _isShowing = false;

  /// Show an achievement notification
  static void show(
    BuildContext context,
    AchievementNotificationData achievement, {
    bool hapticsEnabled = true,
    bool soundEnabled = true,
  }) {
    if (_queue.length >= _maxQueueSize) _queue.removeAt(0);
    _queue.add(achievement);
    _showNext(context,
        hapticsEnabled: hapticsEnabled, soundEnabled: soundEnabled);
  }

  /// Show multiple achievements in sequence
  static void showMultiple(
    BuildContext context,
    List<AchievementNotificationData> achievements, {
    bool hapticsEnabled = true,
    bool soundEnabled = true,
  }) {
    _queue.addAll(achievements);
    _showNext(context,
        hapticsEnabled: hapticsEnabled, soundEnabled: soundEnabled);
  }

  static void _showNext(BuildContext context,
      {bool hapticsEnabled = true, bool soundEnabled = true}) {
    if (_isShowing || _queue.isEmpty || !context.mounted) return;

    _isShowing = true;
    final achievement = _queue.removeAt(0);
    // Capture the caller's context for the dismiss callback.
    // The OverlayEntry's builder context becomes invalid after removal.
    final callerContext = context;

    _currentEntry = OverlayEntry(
      builder: (overlayContext) => Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: Material(
          color: Colors.transparent,
          child: AchievementNotification(
            achievement: achievement,
            hapticsEnabled: hapticsEnabled,
            soundEnabled: soundEnabled,
            onDismiss: () {
              _currentEntry?.remove();
              _currentEntry = null;
              _isShowing = false;
              // Show next in queue after a small delay
              Future.delayed(AppTheme.animationNormal, () {
                if (callerContext.mounted) {
                  _showNext(callerContext,
                      hapticsEnabled: hapticsEnabled,
                      soundEnabled: soundEnabled);
                }
              });
            },
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_currentEntry!);
  }

  /// Dismiss any currently showing notification
  static void dismiss() {
    _currentEntry?.remove();
    _currentEntry = null;
    _isShowing = false;
    _queue.clear();
  }
}
