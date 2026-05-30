import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/localization/translations.dart';
import '../../../../core/services/platform/haptic_service.dart';

/// Full-page language selector shown as the first onboarding screen.
class OnboardingLanguagePage extends StatefulWidget {
  final String currentLanguage;
  final ValueChanged<String> onLanguageChanged;
  final IHapticService? hapticService;

  const OnboardingLanguagePage({
    super.key,
    required this.currentLanguage,
    required this.onLanguageChanged,
    this.hapticService,
  });

  @override
  State<OnboardingLanguagePage> createState() => _OnboardingLanguagePageState();
}

class _OnboardingLanguagePageState extends State<OnboardingLanguagePage> {
  late final List<AppLanguage> _languages;

  @override
  void initState() {
    super.initState();
    _languages = AppLanguage.values.toList()
      ..sort((a, b) {
        if (a.code == widget.currentLanguage) return -1;
        if (b.code == widget.currentLanguage) return 1;
        return 0;
      });
  }

  @override
  Widget build(BuildContext context) {
    final fadeColor = AppTheme.background;

    return Column(
      children: [
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.globe,
                color: AppTheme.primaryCyan,
                size: 28,
              ),
              const SizedBox(width: 10),
              Text(
                Translations.get('onboarding_choose_language', widget.currentLanguage),
                style: AppTheme.headingMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: Stack(
            children: [
              ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 16),
                itemCount: _languages.length,
                separatorBuilder: (_, _) => const SizedBox(height: 2),
                itemBuilder: (context, index) {
                  final lang = _languages[index];
                  final isSelected = widget.currentLanguage == lang.code;
                  return GestureDetector(
                    onTap: () {
                      widget.hapticService?.optionSelect();
                      widget.onLanguageChanged(lang.code);
                    },
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primaryCyan.withValues(alpha: 0.12)
                            : Colors.transparent,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  stops: const [0.0, 0.15, 0.85, 1.0],
                                  colors: [
                                    Colors.black.withValues(alpha: 0.03),
                                    Colors.transparent,
                                    Colors.transparent,
                                    Colors.white.withValues(alpha: 0.02),
                                  ],
                                )
                              : null,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 36,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Text(
                                lang.emoji,
                                style: const TextStyle(fontSize: 24),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  lang.nativeName,
                                  style: AppTheme.bodyLarge.copyWith(
                                    color: isSelected
                                        ? AppTheme.primaryCyan
                                        : AppTheme.textPrimary,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                              AnimatedOpacity(
                                opacity: isSelected ? 1.0 : 0.0,
                                duration: const Duration(milliseconds: 200),
                                child: Icon(
                                  Icons.check_rounded,
                                  color: AppTheme.primaryCyan,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
                // Top fade
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 32,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            fadeColor,
                            fadeColor.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Bottom fade
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: 32,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            fadeColor,
                            fadeColor.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
