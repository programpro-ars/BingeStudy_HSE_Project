part of 'learn_page.dart';

extension _LearnPageDialogs on _LearnPageState {
  void _openSettings() {
    SettingsPage.show(context, haptics: ref.read(hapticServiceProvider));
  }

  Future<void> _initializeWithConsentCheck() async {
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    if (await _checkAiConsent()) {
      controller.initialize();
    }
  }

  Future<bool> _checkAiConsent() async {
    return ref.read(settingsServiceProvider).aiProcessingConsent;
  }
}
