import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings.freezed.dart';
part 'app_settings.g.dart';

@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    @Default('en') String language,
    @Default('auto') String themeMode,
    @Default(true) bool soundEnabled,
    @Default(true) bool hapticsEnabled,
    /// Whether the user has confirmed they are 13 or older (COPPA compliance).
    @Default(false) bool ageConfirmed,
    /// Whether the user has consented to AI data processing (Apple Nov 2025).
    @Default(false) bool aiProcessingConsent,
    /// Whether the user has been shown the AI processing consent prompt.
    @Default(false) bool aiProcessingConsentShown,
    /// Text scale factor for question/answer text (0.8 – 1.4, default 1.0).
    @Default(1.0) double textScale,
    /// Daily questions goal set by user during onboarding (default 20 = "Regular").
    @Default(20) int dailyQuestionsGoal,
    /// Last streak value for which the celebration overlay was shown.
    /// Device-local only — not synced to cloud.
    @Default(0) int lastCelebratedStreak,
    /// When the "Continue Studying" card was last dismissed.
    /// Device-local only — not synced to cloud.
    DateTime? continueStudyingDismissedAt,
    /// Last time any setting was changed locally. Used for cloud merge
    /// conflict resolution (newer timestamp wins).
    DateTime? updatedAt,
  }) = _AppSettings;

  factory AppSettings.fromJson(Map<String, dynamic> json) =>
      _$AppSettingsFromJson(json);
}
