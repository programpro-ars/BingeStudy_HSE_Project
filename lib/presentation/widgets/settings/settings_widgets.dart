import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';

/// Reusable settings UI components.
///
/// Extracted from SettingsPage to provide consistent styling
/// and reduce duplication.

/// Section label shown above a card group (e.g. "ACCOUNT", "GENERAL").
class SettingsSectionLabel extends StatelessWidget {
  final String label;

  const SettingsSectionLabel(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: AppTheme.textDisabled,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

/// Card container for a group of settings items.
class SettingsSectionCard extends StatelessWidget {
  final List<Widget> children;

  const SettingsSectionCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.withOpacity(AppTheme.textPrimary, 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

/// Horizontal divider between settings items within a card.
class SettingsDivider extends StatelessWidget {
  const SettingsDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 14),
      color: AppTheme.borderLight,
    );
  }
}

/// A tappable settings row with icon, label, and trailing widget.
class SettingsTapItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget trailing;
  final VoidCallback? onTap;

  const SettingsTapItem({
    super.key,
    required this.icon,
    required this.label,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.textDisabled, size: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

/// A settings row with icon, label, and a toggle switch.
class SettingsToggleItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isEnabled;
  final VoidCallback onToggle;

  const SettingsToggleItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isEnabled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.textDisabled, size: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SettingsToggleSwitch(isEnabled: isEnabled),
          ],
        ),
      ),
    );
  }
}

/// Animated toggle switch used in settings.
class SettingsToggleSwitch extends StatelessWidget {
  final bool isEnabled;

  const SettingsToggleSwitch({super.key, required this.isEnabled});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppTheme.animationNormal,
      width: 44,
      height: 26,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        color: isEnabled
            ? AppTheme.withOpacity(AppTheme.textPrimary, 0.2)
            : AppTheme.withOpacity(
                AppTheme.textPrimary, AppTheme.opacitySuperLow),
        border: Border.all(
          color: isEnabled ? AppTheme.textDisabled : AppTheme.borderLight,
        ),
      ),
      child: AnimatedAlign(
        duration: AppTheme.animationNormal,
        curve: Curves.easeOutCubic,
        alignment: isEnabled ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
        child: Container(
          width: 20,
          height: 20,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isEnabled ? AppTheme.textPrimary : AppTheme.textDisabled,
          ),
        ),
      ),
    );
  }
}

/// Small spinner used as a trailing indicator in settings items.
class SettingsSpinner extends StatelessWidget {
  const SettingsSpinner({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation(AppTheme.textTertiary),
      ),
    );
  }
}

/// A settings row with icon, label, and a minimal 5-stop snapping slider.
class SettingsSliderItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  static const List<double> stops = [0.8, 0.9, 1.0, 1.1, 1.2];

  const SettingsSliderItem({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  State<SettingsSliderItem> createState() => _SettingsSliderItemState();
}

class _SettingsSliderItemState extends State<SettingsSliderItem> {
  late int _activeIndex;

  @override
  void initState() {
    super.initState();
    _activeIndex = _nearestIndex(widget.value);
  }

  @override
  void didUpdateWidget(covariant SettingsSliderItem old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _activeIndex = _nearestIndex(widget.value);
    }
  }

  int _nearestIndex(double v) {
    int best = 0;
    double bestDist = (v - SettingsSliderItem.stops[0]).abs();
    for (int i = 1; i < SettingsSliderItem.stops.length; i++) {
      final d = (v - SettingsSliderItem.stops[i]).abs();
      if (d < bestDist) {
        bestDist = d;
        best = i;
      }
    }
    return best;
  }

  void _onTap(int index) {
    setState(() => _activeIndex = index);
    widget.onChanged(SettingsSliderItem.stops[index]);
  }

  @override
  Widget build(BuildContext context) {
    // Use _activeIndex (updates immediately on tap/drag) for all visuals,
    // not widget.value (lags behind due to async persistence chain).
    final currentValue = SettingsSliderItem.stops[_activeIndex];
    final percentage = '${(currentValue * 100).round()}%';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Column(
        children: [
          Row(
            children: [
              Icon(widget.icon, color: AppTheme.textDisabled, size: 20),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                percentage,
                style: TextStyle(
                  color: AppTheme.textDisabled,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(builder: (context, constraints) {
            const double dotInactive = 6;
            const double dotActive = 10;
            const double hPad = dotActive / 2 + 2;
            const double trackH = 2;
            final trackW = constraints.maxWidth - hPad * 2;
            final count = SettingsSliderItem.stops.length;

            final positions = List.generate(count, (i) {
              return trackW * i / (count - 1);
            });

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) {
                final frac =
                    ((d.localPosition.dx - hPad) / trackW).clamp(0.0, 1.0);
                final v = SettingsSliderItem.stops.first +
                    frac *
                        (SettingsSliderItem.stops.last -
                            SettingsSliderItem.stops.first);
                _onTap(_nearestIndex(v));
              },
              onHorizontalDragUpdate: (d) {
                final frac =
                    ((d.localPosition.dx - hPad) / trackW).clamp(0.0, 1.0);
                final v = SettingsSliderItem.stops.first +
                    frac *
                        (SettingsSliderItem.stops.last -
                            SettingsSliderItem.stops.first);
                final idx = _nearestIndex(v);
                if (idx != _activeIndex) _onTap(idx);
              },
              child: SizedBox(
                height: dotActive + 2,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Track
                    Positioned(
                      left: hPad,
                      right: hPad,
                      child: Container(
                        height: trackH,
                        decoration: BoxDecoration(
                          color: AppTheme.withOpacity(
                              AppTheme.textPrimary, 0.08),
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ),
                    // Dots
                    for (int i = 0; i < count; i++)
                      Positioned(
                        left: hPad +
                            positions[i] -
                            (i == _activeIndex
                                ? dotActive / 2
                                : dotInactive / 2),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          curve: Curves.easeOut,
                          width: i == _activeIndex ? dotActive : dotInactive,
                          height: i == _activeIndex ? dotActive : dotInactive,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == _activeIndex
                                ? AppTheme.primaryCyan
                                : AppTheme.withOpacity(
                                    AppTheme.textPrimary, 0.15),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          // 1-to-1 preview at actual quiz question font size
          Text(
            'Aa',
            style: TextStyle(
              color: AppTheme.textTertiary,
              fontSize: 18 * currentValue,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
