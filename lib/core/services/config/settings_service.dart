import '../../../data/local/settings_repository.dart';
import '../../constants/constants.dart';
import '../platform/logger_service.dart';
import '../platform/notification_service.dart';
import '../platform/push_notification_service.dart';
import 'app_settings.dart';
export 'app_settings.dart';

abstract class ISettingsService {
  void Function()? get onDataChanged;
  set onDataChanged(void Function()? callback);

  AppSettings get settings;
  String get language;
  bool get soundEnabled;
  bool get hapticsEnabled;
  bool get ageConfirmed;
  bool get aiProcessingConsent;
  bool get aiProcessingConsentShown;
  double get textScale;
  int get dailyQuestionsGoal;
  int get lastCelebratedStreak;
  DateTime? get continueStudyingDismissedAt;
  String get themeMode;

  Future<void> setLanguage(String language);
  Future<void> setSoundEnabled(bool enabled);
  Future<void> setHapticsEnabled(bool enabled);
  Future<void> setAgeConfirmed(bool confirmed);
  Future<void> setAiProcessingConsent(bool consent);
  Future<void> setTextScale(double scale);
  Future<void> setDailyQuestionsGoal(int goal);
  Future<void> setLastCelebratedStreak(int streak);
  Future<void> setContinueStudyingDismissedAt(DateTime? dismissedAt);
  Future<void> setThemeMode(String mode);
  Future<void> loadFromCloud(Map<String, dynamic> json);

  // Lifecycle
  Future<void> init();
}

class SettingsService implements ISettingsService {
  final SettingsRepository _repository;
  AppSettings _settings = const AppSettings();
  bool _initialized = false;

  /// Callback for cloud sync — called after every local save.
  @override
  void Function()? onDataChanged;

  final INotificationService _notificationService;
  final IPushNotificationService? _pushNotificationService;

  SettingsService({
    required INotificationService notificationService,
    IPushNotificationService? pushNotificationService,
    SettingsRepository? repository,
  })  : _notificationService = notificationService,
        _pushNotificationService = pushNotificationService,
        _repository = repository ?? SettingsRepository() {
    _repository.onDataChanged = () => onDataChanged?.call();
  }

  @override
  Future<void> init() async {
    if (_initialized) return;
    final data = await _repository.load();
    _settings = data.settings;
    _initialized = true;
  }

  @override
  AppSettings get settings {
    assert(_initialized, 'SettingsService.settings accessed before init()');
    return _settings;
  }

  @override
  String get language => _settings.language;
  @override
  bool get soundEnabled => _settings.soundEnabled;
  @override
  bool get hapticsEnabled => _settings.hapticsEnabled;

  /// Whether the user has confirmed they are 13 or older
  @override
  bool get ageConfirmed => _settings.ageConfirmed;

  /// Whether the user has consented to AI data processing
  @override
  bool get aiProcessingConsent => _settings.aiProcessingConsent;

  /// Whether the user has been shown the AI processing consent prompt
  @override
  bool get aiProcessingConsentShown => _settings.aiProcessingConsentShown;

  /// Text scale factor for question/answer text
  @override
  double get textScale => _settings.textScale;

  /// Daily questions goal set by user
  @override
  int get dailyQuestionsGoal => _settings.dailyQuestionsGoal;

  /// Last streak value for which the celebration overlay was shown
  @override
  int get lastCelebratedStreak => _settings.lastCelebratedStreak;

  /// When the "Continue Studying" card was last dismissed
  @override
  DateTime? get continueStudyingDismissedAt =>
      _settings.continueStudyingDismissedAt;

  @override
  String get themeMode => _settings.themeMode;

  @override
  Future<void> setLanguage(String language) async {
    await init();
    final oldLanguage = _settings.language;
    _settings = _settings.copyWith(language: language);
    await _saveSettings();
    // Keep notification text in sync with app language
    _notificationService.setLanguage(language);
    // Update FCM language topic subscription
    _pushNotificationService?.updateLanguageTopic(oldLanguage, language);
  }

  @override
  Future<void> setSoundEnabled(bool enabled) async {
    await init();
    _settings = _settings.copyWith(soundEnabled: enabled);
    await _saveSettings();
  }

  @override
  Future<void> setHapticsEnabled(bool enabled) async {
    await init();
    _settings = _settings.copyWith(hapticsEnabled: enabled);
    await _saveSettings();
  }

  /// Set age confirmation (COPPA compliance)
  @override
  Future<void> setAgeConfirmed(bool confirmed) async {
    await init();
    _settings = _settings.copyWith(ageConfirmed: confirmed);
    await _saveSettings();
  }

  /// Set AI processing consent and mark prompt as shown
  @override
  Future<void> setAiProcessingConsent(bool consent) async {
    await init();
    _settings = _settings.copyWith(
      aiProcessingConsent: consent,
      aiProcessingConsentShown: true,
    );
    await _saveSettings();
    logger.info(
      'AI processing consent updated: ${consent ? "granted" : "denied"}',
      tag: 'SettingsService',
    );
  }

  /// Set text scale factor for question/answer text
  @override
  Future<void> setTextScale(double scale) async {
    await init();
    _settings = _settings.copyWith(
      textScale: scale.clamp(AppConstants.textScaleMin, AppConstants.textScaleMax),
    );
    await _saveSettings();
  }

  /// Set daily questions goal
  @override
  Future<void> setDailyQuestionsGoal(int goal) async {
    await init();
    _settings = _settings.copyWith(dailyQuestionsGoal: goal.clamp(10, 50));
    await _saveSettings();
  }

  /// Update the last celebrated streak value (device-local, not synced)
  @override
  Future<void> setLastCelebratedStreak(int streak) async {
    await init();
    _settings = _settings.copyWith(lastCelebratedStreak: streak);
    await _saveSettings();
  }

  /// Record when the "Continue Studying" card was dismissed
  @override
  Future<void> setContinueStudyingDismissedAt(DateTime? dismissedAt) async {
    await init();
    _settings = _settings.copyWith(continueStudyingDismissedAt: dismissedAt);
    await _saveSettings();
  }

  @override
  Future<void> setThemeMode(String mode) async {
    await init();
    _settings = _settings.copyWith(themeMode: mode);
    await _saveSettings();
  }

  /// Load settings from cloud sync.
  /// Applies cloud preferences (language, toggles) but preserves device-specific
  /// privacy settings (analytics consent) which should stay per-device.
  @override
  Future<void> loadFromCloud(Map<String, dynamic> json) async {
    await init();
    // Migration: convert legacy isDarkMode bool → themeMode string
    if (json.containsKey('isDarkMode') && !json.containsKey('themeMode')) {
      json['themeMode'] = json['isDarkMode'] == true ? 'dark' : 'light';
    }
    final cloud = AppSettings.fromJson(json);

    // Compare timestamps: only apply cloud settings if cloud is strictly newer.
    // If local has a timestamp and cloud doesn't (or is older), keep local.
    // If neither has a timestamp (legacy), let cloud win for backward compat.
    final localUpdatedAt = _settings.updatedAt;
    final cloudUpdatedAt = cloud.updatedAt;
    if (localUpdatedAt != null &&
        (cloudUpdatedAt == null || !cloudUpdatedAt.isAfter(localUpdatedAt))) {
      // Local is newer or same age — keep local, push local to cloud
      logger.info(
        'Keeping local settings (local: $localUpdatedAt, cloud: $cloudUpdatedAt)',
        tag: 'SettingsService',
      );
      return;
    }

    // Cloud is newer — apply cloud preferences, preserve device-specific settings
    _settings = _settings.copyWith(
      language: cloud.language,
      soundEnabled: cloud.soundEnabled,
      hapticsEnabled: cloud.hapticsEnabled,
      textScale: cloud.textScale,
      dailyQuestionsGoal: cloud.dailyQuestionsGoal,
      themeMode: cloud.themeMode,
      updatedAt: cloudUpdatedAt,
    );
    // Preserve local ageConfirmed, aiProcessingConsent, aiProcessingConsentShown,
    // lastCelebratedStreak (all device-specific)

    await _saveSettings();
  }

  Future<void> _saveSettings() async {
    // Stamp current time so cloud merge can compare timestamps
    _settings = _settings.copyWith(updatedAt: DateTime.now().toUtc());
    await _repository.save(SettingsData(settings: _settings));
  }
}
