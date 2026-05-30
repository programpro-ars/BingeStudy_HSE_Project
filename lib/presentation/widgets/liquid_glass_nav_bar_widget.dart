import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
import '../../core/providers/bridge_providers.dart';
import '../../core/utils/responsive_utils.dart';
import 'glass_container_widget.dart';

class LiquidGlassNavBar extends ConsumerStatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final String Function(String) t;
  final PageController? pageController;

  const LiquidGlassNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.t,
    this.pageController,
  });

  static List<Color> get tabColors => [
    AppTheme.primaryCyan,
    AppTheme.primaryPurple,
    AppTheme.primaryGreen,
    AppTheme.primaryAmber,
  ];

  @override
  ConsumerState<LiquidGlassNavBar> createState() => _LiquidGlassNavBarState();
}

class _LiquidGlassNavBarState extends ConsumerState<LiquidGlassNavBar>
    with TickerProviderStateMixin {
  // Drag state
  bool _isDragging = false;
  bool _isSnapping = false;
  int _dragStartIndex = 0;
  final ValueNotifier<double> _dragPageNotifier = ValueNotifier(0.0);

  // Cached from LayoutBuilder
  double _itemSlotWidth = 0;

  // Scale animation: 1.0 → 1.08 on long press
  late final AnimationController _scaleController;
  late final Animation<double> _scaleAnimation;

  // Spring snap: unbounded controller driven by SpringSimulation
  late final AnimationController _snapController;

  static const _spring = SpringDescription(mass: 0.5, stiffness: 200, damping: 18);

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeOutCubic),
    );

    _snapController = AnimationController.unbounded(vsync: this);
    _snapController.addListener(_onSnapTick);
    _snapController.addStatusListener(_onSnapStatus);
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _snapController.dispose();
    _dragPageNotifier.dispose();
    super.dispose();
  }

  void _onSnapTick() {
    _dragPageNotifier.value = _snapController.value;
  }

  void _onSnapStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed || status == AnimationStatus.dismissed) {
      _isDragging = false;
      _isSnapping = false;
    }
  }

  void _onIndicatorLongPressStart(LongPressStartDetails details) {
    _isDragging = true;
    _isSnapping = false;
    _dragStartIndex = widget.currentIndex;
    _dragPageNotifier.value = widget.currentIndex.toDouble();
    _scaleController.forward();
    ref.read(hapticServiceProvider).navTap();
  }

  void _onIndicatorLongPressMoveUpdate(LongPressMoveUpdateDetails details) {
    if (!_isDragging) return;
    final pageDelta = details.offsetFromOrigin.dx / _itemSlotWidth;
    _dragPageNotifier.value =
        (_dragStartIndex + pageDelta).clamp(0.0, 3.0);
  }

  void _onIndicatorLongPressEnd(LongPressEndDetails details) {
    if (!_isDragging) return;
    _scaleController.reverse();

    final targetIndex = _dragPageNotifier.value.round().clamp(0, 3);

    // Spring snap to target
    _isSnapping = true;
    final simulation = SpringSimulation(
      _spring,
      _dragPageNotifier.value,
      targetIndex.toDouble(),
      0, // velocity
    );
    _snapController.animateWith(simulation);

    ref.read(hapticServiceProvider).navTap();

    if (targetIndex != widget.currentIndex) {
      widget.onTap(targetIndex);
    }
  }

  void _onIndicatorLongPressCancel() {
    if (!_isDragging) return;
    _scaleController.reverse();

    // Spring back to original tab
    _isSnapping = true;
    final simulation = SpringSimulation(
      _spring,
      _dragPageNotifier.value,
      _dragStartIndex.toDouble(),
      0,
    );
    _snapController.animateWith(simulation);
  }

  Color _getInterpolatedColor(double page) {
    final colors = LiquidGlassNavBar.tabColors;
    final int lowerIndex = page.floor().clamp(0, colors.length - 1);
    final int upperIndex = page.ceil().clamp(0, colors.length - 1);
    final double t = page - page.floor();
    return Color.lerp(colors[lowerIndex], colors[upperIndex], t)!;
  }

  double _getCurrentPage() {
    if (widget.pageController?.hasClients ?? false) {
      return widget.pageController!.page ?? widget.currentIndex.toDouble();
    }
    return widget.currentIndex.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final screenWidth = ResponsiveUtils.screenWidth(context);
    final navWidth = ResponsiveUtils.navBarWidth(context);
    final navHeight = ResponsiveUtils.navBarHeight(context);
    final haptics = ref.read(hapticServiceProvider);

    return Container(
      margin: EdgeInsets.only(
        left: (screenWidth - navWidth) / 2,
        right: (screenWidth - navWidth) / 2,
        bottom: bottomPadding + 16,
      ),
      child: SizedBox(
        height: navHeight,
        width: navWidth,
        child: LayoutBuilder(
          builder: (context, constraints) {
            _itemSlotWidth = (constraints.maxWidth - 12) / 4; // minus padding

            final listenable = Listenable.merge([
              if (widget.pageController != null) widget.pageController!,
              _dragPageNotifier,
              _scaleController,
            ]);

            return AnimatedBuilder(
              animation: listenable,
              builder: (context, child) {
                final currentPage = (_isDragging || _isSnapping)
                    ? _dragPageNotifier.value
                    : _getCurrentPage();
                return _buildContent(
                    currentPage, _itemSlotWidth, haptics, navHeight, navWidth);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(double currentPage, double itemSlotWidth,
      dynamic haptics, double navHeight, double navWidth) {
    final indicatorLeft = currentPage * itemSlotWidth + 6; // +6 for padding
    final indicatorColor = _getInterpolatedColor(currentPage);

    // Motion factor: 0.0 when resting on a tab, 1.0 when halfway between tabs
    final double fractional = currentPage % 1.0;
    final double motionFactor =
        fractional <= 0.5 ? fractional * 2.0 : (1.0 - fractional) * 2.0;

    // Wider when static (margin 1), shrinks while moving (margin 8)
    final double horizontalMargin = lerpDouble(1.0, 8.0, motionFactor)!;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Glass background container
        Positioned.fill(
          child: GlassContainer(
            borderRadius: AppTheme.borderRadiusLarge,
            sigma: 15,
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.isDark
                    ? Colors.black.withValues(alpha: 0.7)
                    : Colors.white.withValues(alpha: 0.92),
                borderRadius: AppTheme.borderRadiusLarge,
                border: Border.all(
                  color: AppTheme.overlay
                      .withValues(alpha: AppTheme.isDark ? 0.1 : 0.08),
                  width: AppTheme.isDark ? 1 : 0.5,
                ),
                boxShadow: AppTheme.elevatedShadow,
              ),
            ),
          ),
        ),
        // Indicator — rendered outside GlassContainer so it can overflow
        Positioned(
          left: indicatorLeft,
          top: 6,
          bottom: 6,
          width: itemSlotWidth,
          child: Transform.scale(
            scaleY: _scaleAnimation.value,
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: horizontalMargin),
              decoration: BoxDecoration(
                color: indicatorColor.withValues(
                    alpha: _isDragging ? 0.22 : 0.15),
                borderRadius: AppTheme.borderRadiusMedium,
                boxShadow: _isDragging
                    ? [
                        BoxShadow(
                          color: indicatorColor.withValues(alpha: 0.15),
                          blurRadius: 12,
                        ),
                      ]
                    : null,
              ),
            ),
          ),
        ),
        // Nav items
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Row(
              children: [
                _buildNavItem(0, Icons.auto_stories_rounded,
                    widget.t('nav_learn'), currentPage, haptics),
                _buildNavItem(1, Icons.school_rounded, widget.t('nav_exams'),
                    currentPage, haptics),
                _buildNavItem(2, Icons.route_rounded, widget.t('nav_maps'),
                    currentPage, haptics),
                _buildNavItem(3, Icons.emoji_events_rounded,
                    widget.t('nav_trophies'), currentPage, haptics),
              ],
            ),
          ),
        ),
        // Drag gesture layer on top of indicator — catches long press (150ms)
        Positioned(
          left: indicatorLeft,
          top: 0,
          bottom: 0,
          width: itemSlotWidth,
          child: RawGestureDetector(
            behavior: HitTestBehavior.translucent,
            gestures: <Type, GestureRecognizerFactory>{
              LongPressGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<
                      LongPressGestureRecognizer>(
                () => LongPressGestureRecognizer(
                  duration: const Duration(milliseconds: 150),
                ),
                (LongPressGestureRecognizer instance) {
                  instance.onLongPressStart = _onIndicatorLongPressStart;
                  instance.onLongPressMoveUpdate = _onIndicatorLongPressMoveUpdate;
                  instance.onLongPressEnd = _onIndicatorLongPressEnd;
                  instance.onLongPressCancel = _onIndicatorLongPressCancel;
                },
              ),
            },
            child: const SizedBox.expand(),
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label,
      double currentPage, dynamic haptics) {
    // Calculate activation level (1.0 when fully on this tab, 0.0 when far away)
    final double distance = (currentPage - index).abs();
    final double activation = (1.0 - distance).clamp(0.0, 1.0);

    // Get the color for this tab
    final Color tabColor = LiquidGlassNavBar.tabColors[index];
    final Color inactiveColor = AppTheme.textPrimary.withValues(alpha: 0.4);

    // Interpolate color based on activation
    final Color currentColor =
        Color.lerp(inactiveColor, tabColor, activation)!;

    // During drag: scale the closest icon slightly
    final double iconScale =
        _isDragging ? 1.0 + (activation * 0.08) : 1.0;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (widget.currentIndex != index) {
            haptics.navTap();
            widget.onTap(index);
          }
        },
        behavior: HitTestBehavior.opaque,
        child: SizedBox.expand(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.scale(
                scale: iconScale,
                child: Icon(
                  icon,
                  size: 24,
                  color: currentColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: currentColor,
                  fontSize: 9,
                  fontWeight:
                      activation > 0.5 ? FontWeight.w600 : FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
