import 'package:flutter/foundation.dart' show ValueChanged, VoidCallback;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks the app's initialization phase for router redirects.
enum AppInitPhase { splash, onboarding, ready }

/// Updated by the init logic in main.dart as services finish loading.
final appInitPhaseProvider =
    NotifierProvider<AppInitPhaseNotifier, AppInitPhase>(
        AppInitPhaseNotifier.new);

class AppInitPhaseNotifier extends Notifier<AppInitPhase> {
  @override
  AppInitPhase build() => AppInitPhase.splash;
  void set(AppInitPhase value) => state = value;
}

/// Current language during onboarding (before settings are loaded).
final onboardingLanguageProvider =
    NotifierProvider<OnboardingLanguageNotifier, String>(
        OnboardingLanguageNotifier.new);

class OnboardingLanguageNotifier extends Notifier<String> {
  @override
  String build() => 'en';
  void set(String value) => state = value;
}

/// Callbacks set by [_BingeStudyAppState] and read by GoRouter route builders.
/// These use callbacks (not Streams) because they are one-shot lifecycle events:
/// splash → ready, onboarding → done. Streams would add unnecessary complexity
/// (subscriptions, disposal) for fire-once signals between the app shell and routes.
final splashCompleteCallbackProvider =
    NotifierProvider<SplashCompleteCallbackNotifier, VoidCallback?>(
        SplashCompleteCallbackNotifier.new);

class SplashCompleteCallbackNotifier extends Notifier<VoidCallback?> {
  @override
  VoidCallback? build() => null;
  void set(VoidCallback? value) => state = value;
}

final onboardingCompleteCallbackProvider =
    NotifierProvider<OnboardingCompleteCallbackNotifier, VoidCallback?>(
        OnboardingCompleteCallbackNotifier.new);

class OnboardingCompleteCallbackNotifier extends Notifier<VoidCallback?> {
  @override
  VoidCallback? build() => null;
  void set(VoidCallback? value) => state = value;
}

final onboardingLanguageCallbackProvider =
    NotifierProvider<OnboardingLanguageCallbackNotifier, ValueChanged<String>?>(
        OnboardingLanguageCallbackNotifier.new);

class OnboardingLanguageCallbackNotifier
    extends Notifier<ValueChanged<String>?> {
  @override
  ValueChanged<String>? build() => null;
  void set(ValueChanged<String>? value) => state = value;
}

/// Stores a deep link / push notification route that arrived during splash or
/// onboarding so it can be replayed once [AppInitPhase.ready] is reached.
final deferredDeepLinkProvider =
    NotifierProvider<DeferredDeepLinkNotifier, String?>(
        DeferredDeepLinkNotifier.new);

class DeferredDeepLinkNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? value) => state = value;
  String? consume() {
    final value = state;
    state = null;
    return value;
  }
}
