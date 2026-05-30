// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppSettings _$AppSettingsFromJson(Map<String, dynamic> json) => _AppSettings(
  language: json['language'] as String? ?? 'en',
  themeMode: json['themeMode'] as String? ?? 'auto',
  soundEnabled: json['soundEnabled'] as bool? ?? true,
  hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
  ageConfirmed: json['ageConfirmed'] as bool? ?? false,
  aiProcessingConsent: json['aiProcessingConsent'] as bool? ?? false,
  aiProcessingConsentShown: json['aiProcessingConsentShown'] as bool? ?? false,
  textScale: (json['textScale'] as num?)?.toDouble() ?? 1.0,
  dailyQuestionsGoal: (json['dailyQuestionsGoal'] as num?)?.toInt() ?? 20,
  lastCelebratedStreak: (json['lastCelebratedStreak'] as num?)?.toInt() ?? 0,
  continueStudyingDismissedAt: json['continueStudyingDismissedAt'] == null
      ? null
      : DateTime.parse(json['continueStudyingDismissedAt'] as String),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$AppSettingsToJson(_AppSettings instance) =>
    <String, dynamic>{
      'language': instance.language,
      'themeMode': instance.themeMode,
      'soundEnabled': instance.soundEnabled,
      'hapticsEnabled': instance.hapticsEnabled,
      'ageConfirmed': instance.ageConfirmed,
      'aiProcessingConsent': instance.aiProcessingConsent,
      'aiProcessingConsentShown': instance.aiProcessingConsentShown,
      'textScale': instance.textScale,
      'dailyQuestionsGoal': instance.dailyQuestionsGoal,
      'lastCelebratedStreak': instance.lastCelebratedStreak,
      'continueStudyingDismissedAt': instance.continueStudyingDismissedAt
          ?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };
