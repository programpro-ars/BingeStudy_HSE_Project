import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';
import '../glass_container_widget.dart';

class _ThemeModeOption {
  final String mode;
  final String titleKey;
  final IconData icon;
  final Color color;

  const _ThemeModeOption({
    required this.mode,
    required this.titleKey,
    required this.icon,
    required this.color,
  });
}

final _options = [
  _ThemeModeOption(
    mode: 'auto',
    titleKey: 'theme_auto',
    icon: CupertinoIcons.circle_lefthalf_fill,
    color: AppTheme.primaryCyan,
  ),
  _ThemeModeOption(
    mode: 'dark',
    titleKey: 'theme_dark',
    icon: CupertinoIcons.moon_fill,
    color: AppTheme.primaryPurple,
  ),
  _ThemeModeOption(
    mode: 'light',
    titleKey: 'theme_light',
    icon: CupertinoIcons.sun_max_fill,
    color: AppTheme.primaryAmber,
  ),
];

/// Bottom sheet for picking theme mode from settings.
/// Returns the selected mode string or null if dismissed.
class ThemePickerSheet extends StatefulWidget {
  final String currentMode;
  final String Function(String) t;

  const ThemePickerSheet({
    super.key,
    required this.currentMode,
    required this.t,
  });

  @override
  State<ThemePickerSheet> createState() => _ThemePickerSheetState();
}

class _ThemePickerSheetState extends State<ThemePickerSheet> {
  late String _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.currentMode;
  }

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      sigma: 20,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.sheetBackground.withValues(alpha: 0.95),
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(
            color: AppTheme.overlay.withValues(alpha: 0.08),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                  // Handle
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.overlay.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    widget.t('theme_mode'),
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...List.generate(_options.length, (index) {
                    final opt = _options[index];
                    final isSelected = _selected == opt.mode;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _selected = opt.mode);
                          Navigator.of(context).pop(opt.mode);
                        },
                        child: AnimatedContainer(
                          duration: AppTheme.animationNormal,
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? opt.color.withValues(alpha: 0.12)
                                : AppTheme.overlay.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? opt.color.withValues(alpha: 0.4)
                                  : AppTheme.overlay.withValues(alpha: 0.08),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                opt.icon,
                                color: isSelected
                                    ? opt.color
                                    : AppTheme.textTertiary,
                                size: 22,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  widget.t(opt.titleKey),
                                  style: TextStyle(
                                    color: isSelected
                                        ? AppTheme.textPrimary
                                        : AppTheme.textSecondary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              AnimatedContainer(
                                duration: AppTheme.animationNormal,
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected
                                      ? opt.color
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: isSelected
                                        ? opt.color
                                        : AppTheme.overlay
                                            .withValues(alpha: 0.2),
                                    width: 2,
                                  ),
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check_rounded,
                                        color: Colors.black,
                                        size: 14,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
    );
  }
}
