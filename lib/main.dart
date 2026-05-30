import 'dart:async';
import 'dart:io' show Platform;
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/app_init.dart';
import 'core/app_router.dart';
import 'core/app_theme.dart';
import 'core/providers/app_state_provider.dart';
import 'core/providers/bridge_providers.dart';
import 'core/providers/progress_provider.dart';
import 'core/providers/settings_provider.dart';
import 'core/providers/usecase_providers.dart';
import 'core/services/platform/logger_service.dart';

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      logger.error(
        'Flutter framework error',
        tag: 'FlutterError',
        error: details.exception,
        stackTrace: details.stack,
      );
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      logger.error(
        'Platform dispatcher error',
        tag: 'PlatformError',
        error: error,
        stackTrace: stack,
      );
      return true;
    };

    if (kReleaseMode) {
      ErrorWidget.builder = (FlutterErrorDetails details) {
        return Container(
          color: Colors.transparent,
          child: const Center(
            child: Icon(Icons.error_outline, color: Colors.grey, size: 32),
          ),
        );
      };
    }

    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    runApp(const ProviderScope(child: BingeStudyApp()));
  }, (error, stackTrace) {
    logger.error(
      'Uncaught error in zone',
      tag: 'ZoneError',
      error: error,
      stackTrace: stackTrace,
    );
  });
}

class BingeStudyApp extends ConsumerStatefulWidget {
  const BingeStudyApp({super.key});

  @override
  ConsumerState<BingeStudyApp> createState() => _BingeStudyAppState();
}

class _BingeStudyAppState extends ConsumerState<BingeStudyApp> {
  bool _showOnboarding = true;
  bool _initialized = false;
  bool _splashMinimumDurationComplete = false;
  bool _splashTransitionScheduled = false;
  late String _currentLanguage;

  Function()? _languageListenerDispose;

  @override
  void initState() {
    super.initState();
    _currentLanguage = 'en';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final sub = ref.listenManual(settingsProvider.select((s) => s.language),
          (prev, next) {
        if (mounted && next != _currentLanguage) {
          setState(() => _currentLanguage = next);
        }
      });
      _languageListenerDispose = sub.close;
      ref.read(splashCompleteCallbackProvider.notifier).set(
          _onSplashComplete);
      ref.read(onboardingCompleteCallbackProvider.notifier).set(
          _onOnboardingComplete);
      ref.read(onboardingLanguageCallbackProvider.notifier).set(
          _onLanguageChanged);
      _initialize();
    });
  }

  @override
  void dispose() {
    _languageListenerDispose?.call();
    super.dispose();
  }

  Future<void> _initialize() async {
    try {
      await initializeEssential(ref.read);
      if (mounted) {
        final onboarding = ref.read(onboardingServiceProvider);
        final profile = ref.read(profileServiceProvider);
        final hasLocalOnboarding = onboarding.hasCompletedOnboarding && profile.hasProfile;
        final isNewUser = !hasLocalOnboarding;

        ref.read(settingsProvider.notifier).refreshFromService();
        final themeMode = ref.read(settingsServiceProvider).themeMode;
        AppTheme.isDark = switch (themeMode) {
          'light' => false,
          'auto' => PlatformDispatcher.instance.platformBrightness == Brightness.dark,
          _ => true,
        };
        ref.read(progressProvider.notifier).refresh();

        final settings = ref.read(settingsServiceProvider);
        String language = settings.language;

        if (isNewUser) {
          language = _detectDeviceLanguage();
          await settings.setLanguage(language);
        }

        if (!isNewUser && !settings.aiProcessingConsentShown) {
          await settings.setAgeConfirmed(true);
          await settings.setAiProcessingConsent(true);
        }

        _initialized = true;
        _showOnboarding = isNewUser;
        _currentLanguage = language;
        ref.read(onboardingLanguageProvider.notifier).set(language);
        _checkSplashTransition();

        initializeDeferred(
          read: ref.read,
          generateUseCase: ref.read(generateStudySessionProvider),
          skipNotifications: isNewUser,
        ).catchError((e, stackTrace) {
          logger.error(
            'Phase 2 deferred initialization failed',
            tag: 'Init',
            error: e,
            stackTrace: stackTrace,
          );
        });
      }
    } catch (e, stackTrace) {
      logger.error(
        'Critical initialization failure',
        tag: 'Init',
        error: e,
        stackTrace: stackTrace,
      );
      if (mounted) {
        _initialized = true;
        _showOnboarding = true;
        _checkSplashTransition();
      }
    }
  }

  String _detectDeviceLanguage() {
    const supportedLanguages = ['en', 'ru', 'zh', 'es', 'de', 'fr', 'ja', 'cs', 'hi', 'ar'];
    try {
      final localeName = Platform.localeName;
      final languageCode = localeName.split('_').first.toLowerCase();

      if (supportedLanguages.contains(languageCode)) {
        return languageCode;
      }
    } catch (e) {
      logger.warning('Failed to detect device language',
          tag: 'BingeStudyApp', error: e);
    }
    return 'en';
  }

  Future<void> _onLanguageChanged(String language) async {
    setState(() {
      _currentLanguage = language;
    });
    ref.read(onboardingLanguageProvider.notifier).set(language);
    await ref.read(settingsProvider.notifier).setLanguage(language);
  }

  void _onSplashComplete() {
    if (!mounted) return;
    _splashMinimumDurationComplete = true;
    _checkSplashTransition();
  }

  void _checkSplashTransition() {
    if (!_initialized || !_splashMinimumDurationComplete || !mounted) return;
    if (_splashTransitionScheduled) return;
    _splashTransitionScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(appInitPhaseProvider.notifier).set(
          _showOnboarding ? AppInitPhase.onboarding : AppInitPhase.ready);
    });
  }

  Future<void> _onOnboardingComplete() async {
    try {
      await ref.read(onboardingServiceProvider).completeOnboarding();
      await Future.wait([
        ref.read(settingsProvider.notifier).setLanguage(_currentLanguage),
      ]).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          logger.warning(
            'Onboarding settings timed out — forcing transition',
            tag: 'Init',
          );
          return [];
        },
      );
    } catch (e, stackTrace) {
      logger.error(
        'Error during onboarding completion',
        tag: 'Init',
        error: e,
        stackTrace: stackTrace,
      );
    }
    if (mounted) {
      _showOnboarding = false;
      ref.read(appInitPhaseProvider.notifier).set(AppInitPhase.ready);
      initializeNotifications(ref.read);
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));

    final isDark = switch (themeMode) {
      'light' => false,
      'auto' => MediaQuery.platformBrightnessOf(context) == Brightness.dark,
      _ => true,
    };

    AppTheme.isDark = isDark;

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
    ));

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: isDark ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: AppTheme.background,
        fontFamily: Platform.isIOS ? '.SF Pro Display' : GoogleFonts.inter().fontFamily,
        scrollbarTheme: const ScrollbarThemeData(
          trackColor: WidgetStatePropertyAll(Colors.transparent),
          trackBorderColor: WidgetStatePropertyAll(Colors.transparent),
        ),
      ),
      routerConfig: router,
    );
  }
}
