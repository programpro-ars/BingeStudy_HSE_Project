import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_theme.dart';
import '../../../core/localization/translations.dart';
import '../../../core/providers/bridge_providers.dart';
import '../../../core/services/platform/haptic_service.dart';
import 'settings_widgets.dart';

/// Inline expandable language picker for the settings page.
class LanguagePicker extends ConsumerStatefulWidget {
  final String currentLanguage;
  final ValueChanged<String> onLanguageSelected;

  const LanguagePicker({
    super.key,
    required this.currentLanguage,
    required this.onLanguageSelected,
  });

  @override
  ConsumerState<LanguagePicker> createState() => _LanguagePickerState();
}

class _LanguagePickerState extends ConsumerState<LanguagePicker> {
  bool _isExpanded = false;

  String _t(String key) => Translations.get(key, widget.currentLanguage);

  @override
  Widget build(BuildContext context) {
    final haptics = ref.read(hapticServiceProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SettingsTapItem(
          icon: Icons.language_rounded,
          label: _t('language'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLanguage.fromCode(widget.currentLanguage).emoji,
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(width: 8),
              AnimatedRotation(
                turns: _isExpanded ? 0.25 : 0,
                duration: AppTheme.animationNormal,
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: AppTheme.textDisabled,
                  size: 20,
                ),
              ),
            ],
          ),
          onTap: () {
            haptics.buttonTap();
            setState(() => _isExpanded = !_isExpanded);
          },
        ),
        AnimatedCrossFade(
          duration: AppTheme.animationNormal,
          sizeCurve: Curves.easeOutCubic,
          crossFadeState: _isExpanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          firstChild: const SizedBox(width: double.infinity),
          secondChild: _buildLanguageList(haptics),
        ),
      ],
    );
  }

  Widget _buildLanguageList(IHapticService haptics) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8).copyWith(bottom: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: AppLanguage.codes.map((lang) {
          final isSelected = lang == widget.currentLanguage;
          final langData = AppLanguage.fromCode(lang);

          return GestureDetector(
            onTap: () {
              haptics.buttonTap();
              widget.onLanguageSelected(lang);
            },
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: AppTheme.animationFast,
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.withOpacity(AppTheme.textPrimary, 0.08)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Text(langData.emoji, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      langData.nativeName,
                      style: TextStyle(
                        color: isSelected
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary,
                        fontSize: 15,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (isSelected)
                    Icon(Icons.check_rounded,
                        color: AppTheme.textTertiary, size: 20),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
