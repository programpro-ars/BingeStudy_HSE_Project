import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../core/app_theme.dart';

class _ThemeOption {
  final String mode;
  final String titleKey;
  final String descKey;
  final IconData icon;
  final Color color;

  const _ThemeOption({
    required this.mode,
    required this.titleKey,
    required this.descKey,
    required this.icon,
    required this.color,
  });
}

final _themeOptions = [
  _ThemeOption(
    mode: 'auto',
    titleKey: 'theme_auto',
    descKey: 'theme_auto_desc',
    icon: CupertinoIcons.circle_lefthalf_fill,
    color: AppTheme.primaryCyan,
  ),
  _ThemeOption(
    mode: 'dark',
    titleKey: 'theme_dark',
    descKey: 'theme_dark_desc',
    icon: CupertinoIcons.moon_fill,
    color: AppTheme.primaryPurple,
  ),
  _ThemeOption(
    mode: 'light',
    titleKey: 'theme_light',
    descKey: 'theme_light_desc',
    icon: CupertinoIcons.sun_max_fill,
    color: AppTheme.primaryAmber,
  ),
];

/// Theme chooser page shown during onboarding
class ThemeChooserPage extends StatelessWidget {
  final String themeMode;
  final ValueChanged<String> onThemeChanged;
  final String Function(String) t;

  const ThemeChooserPage({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
    required this.t,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
            Text(
              t('theme_title'),
              style: AppTheme.headingLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              t('theme_subtitle'),
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textTertiary,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            // Theme option cards
            ...List.generate(_themeOptions.length, (index) {
              final option = _themeOptions[index];
              final isSelected = themeMode == option.mode;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ThemeOptionCard(
                  option: option,
                  isSelected: isSelected,
                  onTap: () => onThemeChanged(option.mode),
                  titleLabel: t(option.titleKey),
                  descLabel: t(option.descKey),
                ),
              );
            }),
            const SizedBox(height: 40),
          ],
        ),
      ),
    ),
    );
  }
}

class _ThemeOptionCard extends StatelessWidget {
  final _ThemeOption option;
  final bool isSelected;
  final VoidCallback onTap;
  final String titleLabel;
  final String descLabel;

  const _ThemeOptionCard({
    required this.option,
    required this.isSelected,
    required this.onTap,
    required this.titleLabel,
    required this.descLabel,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: isSelected ? 1.02 : 1.0,
        duration: AppTheme.animationNormal,
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: AppTheme.animationNormal,
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected
                ? option.color.withValues(alpha: 0.12)
                : AppTheme.overlay.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(
              color: isSelected
                  ? option.color.withValues(alpha: 0.4)
                  : AppTheme.overlay.withValues(alpha: 0.1),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              // Icon container
              AnimatedContainer(
                duration: AppTheme.animationNormal,
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? option.color.withValues(alpha: 0.2)
                      : AppTheme.overlay.withValues(alpha: 0.06),
                ),
                child: Icon(
                  option.icon,
                  color: isSelected ? option.color : AppTheme.textTertiary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              // Text content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titleLabel,
                      style: AppTheme.bodyLarge.copyWith(
                        color: isSelected
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      descLabel,
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              // Check indicator
              AnimatedContainer(
                duration: AppTheme.animationNormal,
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? option.color : Colors.transparent,
                  border: Border.all(
                    color: isSelected
                        ? option.color
                        : AppTheme.overlay.withValues(alpha: 0.2),
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 16,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
