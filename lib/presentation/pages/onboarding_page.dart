import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
import '../../core/localization/translations.dart';
import '../../core/providers/app_state_provider.dart';
import '../../core/providers/bridge_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/config/profile_service.dart';
import '../../core/services/config/settings_service.dart';
import '../../core/services/platform/haptic_service.dart';
import '../../core/services/platform/sound_service.dart';
import '../../core/utils/snackbar_helper.dart';
import '../widgets/shared/avatar_picker_sheet.dart';
import '../widgets/shared/avatar_widget.dart';
import '../widgets/shared/name_input_field_widget.dart';
import 'onboarding/widgets/widgets.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  final VoidCallback onComplete;
  final String language;
  final ValueChanged<String> onLanguageChanged;

  const OnboardingPage({
    super.key,
    required this.onComplete,
    required this.language,
    required this.onLanguageChanged,
  });

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final FocusNode _firstNameFocusNode = FocusNode();
  final FocusNode _lastNameFocusNode = FocusNode();

  int _currentPage = 0;
  int _selectedGoal = 20;
  String? _selectedAvatarId;
  bool _isSaving = false;
  bool _showWelcome = false;

  late AnimationController _fadeController;
  AnimationController? _welcomeController;
  AnimationController? _welcomeParticleController;
  AnimationController? _welcomePulseController;
  AnimationController? _welcomeRingController;

  IHapticService get _haptics => ref.read(hapticServiceProvider);
  IProfileService get _profile => ref.read(profileServiceProvider);
  ISettingsService get _settings => ref.read(settingsServiceProvider);
  ISoundService get _sound => ref.read(soundServiceProvider);

  String _language() => ref.watch(onboardingLanguageProvider);
  String t(String key) => Translations.get(key, _language());

  // Pages: language(0) + theme(1) + goal(2) + profile(3) + hook(4)
  static const int _totalPages = 5;
  bool get _isProfilePage => _currentPage == 3;
  bool get _isHookPage => _currentPage == 4;
  bool _profileCompleted = false;
  bool _hookCompleted = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _lastNameController.dispose();
    _fadeController.dispose();
    _welcomeController?.dispose();
    _welcomeParticleController?.dispose();
    _welcomePulseController?.dispose();
    _welcomeRingController?.dispose();
    _firstNameFocusNode.dispose();
    _lastNameFocusNode.dispose();
    super.dispose();
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _nextPage() {
    if (_isProfilePage && !_profileCompleted) return;
    if (_isHookPage && !_hookCompleted) return;
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  Future<void> _saveProfileAndContinue() async {
    if (_isSaving) return;
    FocusScope.of(context).unfocus();

    final name = _nameController.text.trim();
    final lastName = _lastNameController.text.trim();

    if (name.isEmpty) {
      _showSnackBar(t('onboarding_enter_first_name'));
      return;
    }

    setState(() => _isSaving = true);
    try {
      await _profile.setName(name);
      if (lastName.isNotEmpty) {
        await _profile.setLastName(lastName);
      }
      if (_selectedAvatarId != null) {
        await _profile.setAvatar(_selectedAvatarId!);
      }
      await _settings.setDailyQuestionsGoal(_selectedGoal);
      await _settings.setAgeConfirmed(true);
      await _settings.setAiProcessingConsent(true);
      if (mounted) {
        _profileCompleted = true;
        _nextPage();
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar(t('onboarding_save_error'));
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _completeOnboarding() async {
    if (!mounted) return;

    _welcomeController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2000));
    _welcomeParticleController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 4000));
    _welcomePulseController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1500));
    _welcomeRingController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2500));
    setState(() => _showWelcome = true);
    _welcomeController!.forward();
    _welcomeParticleController!.repeat();
    _welcomePulseController!.repeat(reverse: true);
    _welcomeRingController!.forward();
    try { _sound.welcome(); } catch (_) {}

    await Future.delayed(const Duration(milliseconds: 3200));
    if (mounted) {
      widget.onComplete();
    }
  }

  Future<void> _pickAvatar() async {
    _haptics.buttonTap();
    final result = await AvatarPickerSheet.show(
      context,
      currentAvatarId: _selectedAvatarId,
    );
    if (result != null && mounted) {
      setState(() => _selectedAvatarId = result);
    }
  }

  void _showSnackBar(String message) {
    SnackBarHelper.showInfo(context, message);
  }

  @override
  Widget build(BuildContext context) {
    if (_showWelcome) {
      return WelcomeScreen(
        firstName: _nameController.text.trim(),
        helloText: t('onboarding_hello'),
        taglineText: t('onboarding_welcome_tagline'),
        welcomeController: _welcomeController!,
        particleController: _welcomeParticleController!,
        pulseController: _welcomePulseController!,
        ringController: _welcomeRingController!,
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeController,
            child: Stack(
            children: [
              Column(
                children: [
                  if (!_isHookPage)
                    const SizedBox(height: 16),
                  Expanded(
                    key: const ValueKey('onboarding-pages'),
                    child: PageView.builder(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      onPageChanged: (index) {
                        _haptics.buttonTap();
                        setState(() => _currentPage = index);
                      },
                      itemCount: _totalPages,
                      itemBuilder: (context, index) => switch (index) {
                        0 => OnboardingLanguagePage(
                              currentLanguage: _language(),
                              onLanguageChanged: widget.onLanguageChanged,
                              hapticService: _haptics,
                            ),
                        1 => ThemeChooserPage(
                              themeMode: ref.watch(settingsProvider).themeMode,
                              onThemeChanged: (mode) {
                                _haptics.buttonTap();
                                ref.read(settingsProvider.notifier)
                                    .setThemeMode(mode);
                              },
                              t: t,
                            ),
                        2 => GoalPickerPage(
                              selectedGoal: _selectedGoal,
                              onGoalChanged: (goal) {
                                _haptics.buttonTap();
                                setState(() => _selectedGoal = goal);
                              },
                              t: t,
                            ),
                        3 => _buildProfilePage(),
                        4 => HookMiniAppPage(
                              t: t,
                              language: _language(),
                              displayName: _nameController.text.trim(),
                              avatarId: _selectedAvatarId,
                              onComplete: () {
                                setState(() => _hookCompleted = true);
                                _nextPage();
                              },
                              onSkip: () {
                                setState(() => _hookCompleted = true);
                                _nextPage();
                              },
                            ),
                        _ => const SizedBox.shrink(),
                      },
                    ),
                  ),
                  if (_isHookPage)
                    Builder(builder: (context) {
                      final padding = MediaQuery.of(context).viewPadding;
                      final imbalance = padding.top - padding.bottom;
                      return SizedBox(height: math.max(0.0, imbalance));
                    }),
                  if (!_isHookPage)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                      child: _isProfilePage
                          ? ValueListenableBuilder<TextEditingValue>(
                              valueListenable: _nameController,
                              builder: (_, value, _) => GetStartedButton(
                                onPressed: _saveProfileAndContinue,
                                isSaving: _isSaving,
                                enabled: value.text.trim().isNotEmpty,
                                label: t('agreement_accept'),
                              ),
                            )
                          : ContinueButton(
                              onPressed: _nextPage,
                              accentColor: AppTheme.primaryCyan,
                              label: t('onboarding_continue'),
                            ),
                    ),
                ],
              ),
              Positioned(
                top: 8,
                left: 16,
                child: AnimatedOpacity(
                  opacity: _currentPage > 0 && !_isHookPage ? 1.0 : 0.0,
                  duration: AppTheme.animationNormal,
                  child: IgnorePointer(
                    ignoring: _currentPage == 0 || _isHookPage,
                    child: GestureDetector(
                      onTap: _previousPage,
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Icon(
                          CupertinoIcons.chevron_back,
                          color: AppTheme.textSecondary,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildProfilePage() {
    final screenHeight = MediaQuery.of(context).size.height;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final overlap = keyboardHeight > 0
        ? math.max(0.0, keyboardHeight - screenHeight / 2 + 170)
        : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: _pickAvatar,
            child: AnimatedOpacity(
              opacity: _isSaving ? 0.5 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.primaryCyan.withValues(alpha: 0.3),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryCyan.withValues(alpha: 0.15),
                      blurRadius: 30,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: AvatarWidget(
                    avatarId: _selectedAvatarId,
                    size: 116,
                    borderRadius: 58,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: GestureDetector(
              onTap: _pickAvatar,
              child: Text(
                _selectedAvatarId != null
                    ? t('onboarding_tap_to_change')
                    : t('onboarding_add_avatar'),
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.primaryCyan,
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            t('onboarding_profile_title'),
            style: AppTheme.headingLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            t('onboarding_profile_subtitle'),
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textTertiary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(0, -overlap, 0),
            child: NameInputRow(
              firstNameController: _nameController,
              lastNameController: _lastNameController,
              firstNameHint: t('onboarding_first_name'),
              lastNameHint: t('onboarding_last_name'),
              firstNameFocusNode: _firstNameFocusNode,
              lastNameFocusNode: _lastNameFocusNode,
              textAlign: TextAlign.center,
              onLastNameSubmitted: () =>
                  FocusScope.of(context).unfocus(),
            ),
          ),
        ],
      ),
    );
  }
}
