import '../../core/services/config/app_settings.dart';
import 'local_json_storage.dart';

/// Data class for settings persistence state.
///
/// Wraps [AppSettings] to bridge between the Freezed model and
/// [LocalJsonStorage]'s data contract.
class SettingsData {
  final AppSettings settings;

  const SettingsData({this.settings = const AppSettings()});
}

/// Repository for persisting app settings (plain JSON, no integrity).
class SettingsRepository extends LocalJsonStorage<SettingsData> {
  SettingsRepository()
      : super(
          fileName: 'binge_study_settings.json',
          useIntegrity: false,
        );

  @override
  SettingsData get defaultValue => const SettingsData();

  @override
  SettingsData? fromJson(Map<String, dynamic> json) {
    // Migration: convert legacy isDarkMode bool -> themeMode string
    var data = json;
    if (data.containsKey('isDarkMode') && !data.containsKey('themeMode')) {
      data = {...data, 'themeMode': data['isDarkMode'] == true ? 'dark' : 'light'};
    }
    return SettingsData(settings: AppSettings.fromJson(data));
  }

  @override
  Map<String, dynamic> toJson(SettingsData data) => data.settings.toJson();
}
