// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppSettings {

 String get language; String get themeMode; bool get soundEnabled; bool get hapticsEnabled;/// Whether the user has confirmed they are 13 or older (COPPA compliance).
 bool get ageConfirmed;/// Whether the user has consented to AI data processing (Apple Nov 2025).
 bool get aiProcessingConsent;/// Whether the user has been shown the AI processing consent prompt.
 bool get aiProcessingConsentShown;/// Text scale factor for question/answer text (0.8 – 1.4, default 1.0).
 double get textScale;/// Daily questions goal set by user during onboarding (default 20 = "Regular").
 int get dailyQuestionsGoal;/// Last streak value for which the celebration overlay was shown.
/// Device-local only — not synced to cloud.
 int get lastCelebratedStreak;/// When the "Continue Studying" card was last dismissed.
/// Device-local only — not synced to cloud.
 DateTime? get continueStudyingDismissedAt;/// Last time any setting was changed locally. Used for cloud merge
/// conflict resolution (newer timestamp wins).
 DateTime? get updatedAt;
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingsCopyWith<AppSettings> get copyWith => _$AppSettingsCopyWithImpl<AppSettings>(this as AppSettings, _$identity);

  /// Serializes this AppSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettings&&(identical(other.language, language) || other.language == language)&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.soundEnabled, soundEnabled) || other.soundEnabled == soundEnabled)&&(identical(other.hapticsEnabled, hapticsEnabled) || other.hapticsEnabled == hapticsEnabled)&&(identical(other.ageConfirmed, ageConfirmed) || other.ageConfirmed == ageConfirmed)&&(identical(other.aiProcessingConsent, aiProcessingConsent) || other.aiProcessingConsent == aiProcessingConsent)&&(identical(other.aiProcessingConsentShown, aiProcessingConsentShown) || other.aiProcessingConsentShown == aiProcessingConsentShown)&&(identical(other.textScale, textScale) || other.textScale == textScale)&&(identical(other.dailyQuestionsGoal, dailyQuestionsGoal) || other.dailyQuestionsGoal == dailyQuestionsGoal)&&(identical(other.lastCelebratedStreak, lastCelebratedStreak) || other.lastCelebratedStreak == lastCelebratedStreak)&&(identical(other.continueStudyingDismissedAt, continueStudyingDismissedAt) || other.continueStudyingDismissedAt == continueStudyingDismissedAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,language,themeMode,soundEnabled,hapticsEnabled,ageConfirmed,aiProcessingConsent,aiProcessingConsentShown,textScale,dailyQuestionsGoal,lastCelebratedStreak,continueStudyingDismissedAt,updatedAt);

@override
String toString() {
  return 'AppSettings(language: $language, themeMode: $themeMode, soundEnabled: $soundEnabled, hapticsEnabled: $hapticsEnabled, ageConfirmed: $ageConfirmed, aiProcessingConsent: $aiProcessingConsent, aiProcessingConsentShown: $aiProcessingConsentShown, textScale: $textScale, dailyQuestionsGoal: $dailyQuestionsGoal, lastCelebratedStreak: $lastCelebratedStreak, continueStudyingDismissedAt: $continueStudyingDismissedAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $AppSettingsCopyWith<$Res>  {
  factory $AppSettingsCopyWith(AppSettings value, $Res Function(AppSettings) _then) = _$AppSettingsCopyWithImpl;
@useResult
$Res call({
 String language, String themeMode, bool soundEnabled, bool hapticsEnabled, bool ageConfirmed, bool aiProcessingConsent, bool aiProcessingConsentShown, double textScale, int dailyQuestionsGoal, int lastCelebratedStreak, DateTime? continueStudyingDismissedAt, DateTime? updatedAt
});




}
/// @nodoc
class _$AppSettingsCopyWithImpl<$Res>
    implements $AppSettingsCopyWith<$Res> {
  _$AppSettingsCopyWithImpl(this._self, this._then);

  final AppSettings _self;
  final $Res Function(AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? language = null,Object? themeMode = null,Object? soundEnabled = null,Object? hapticsEnabled = null,Object? ageConfirmed = null,Object? aiProcessingConsent = null,Object? aiProcessingConsentShown = null,Object? textScale = null,Object? dailyQuestionsGoal = null,Object? lastCelebratedStreak = null,Object? continueStudyingDismissedAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_self.copyWith(
language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as String,soundEnabled: null == soundEnabled ? _self.soundEnabled : soundEnabled // ignore: cast_nullable_to_non_nullable
as bool,hapticsEnabled: null == hapticsEnabled ? _self.hapticsEnabled : hapticsEnabled // ignore: cast_nullable_to_non_nullable
as bool,ageConfirmed: null == ageConfirmed ? _self.ageConfirmed : ageConfirmed // ignore: cast_nullable_to_non_nullable
as bool,aiProcessingConsent: null == aiProcessingConsent ? _self.aiProcessingConsent : aiProcessingConsent // ignore: cast_nullable_to_non_nullable
as bool,aiProcessingConsentShown: null == aiProcessingConsentShown ? _self.aiProcessingConsentShown : aiProcessingConsentShown // ignore: cast_nullable_to_non_nullable
as bool,textScale: null == textScale ? _self.textScale : textScale // ignore: cast_nullable_to_non_nullable
as double,dailyQuestionsGoal: null == dailyQuestionsGoal ? _self.dailyQuestionsGoal : dailyQuestionsGoal // ignore: cast_nullable_to_non_nullable
as int,lastCelebratedStreak: null == lastCelebratedStreak ? _self.lastCelebratedStreak : lastCelebratedStreak // ignore: cast_nullable_to_non_nullable
as int,continueStudyingDismissedAt: freezed == continueStudyingDismissedAt ? _self.continueStudyingDismissedAt : continueStudyingDismissedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppSettings].
extension AppSettingsPatterns on AppSettings {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppSettings value)  $default,){
final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppSettings value)?  $default,){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String language,  String themeMode,  bool soundEnabled,  bool hapticsEnabled,  bool ageConfirmed,  bool aiProcessingConsent,  bool aiProcessingConsentShown,  double textScale,  int dailyQuestionsGoal,  int lastCelebratedStreak,  DateTime? continueStudyingDismissedAt,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.language,_that.themeMode,_that.soundEnabled,_that.hapticsEnabled,_that.ageConfirmed,_that.aiProcessingConsent,_that.aiProcessingConsentShown,_that.textScale,_that.dailyQuestionsGoal,_that.lastCelebratedStreak,_that.continueStudyingDismissedAt,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String language,  String themeMode,  bool soundEnabled,  bool hapticsEnabled,  bool ageConfirmed,  bool aiProcessingConsent,  bool aiProcessingConsentShown,  double textScale,  int dailyQuestionsGoal,  int lastCelebratedStreak,  DateTime? continueStudyingDismissedAt,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that.language,_that.themeMode,_that.soundEnabled,_that.hapticsEnabled,_that.ageConfirmed,_that.aiProcessingConsent,_that.aiProcessingConsentShown,_that.textScale,_that.dailyQuestionsGoal,_that.lastCelebratedStreak,_that.continueStudyingDismissedAt,_that.updatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String language,  String themeMode,  bool soundEnabled,  bool hapticsEnabled,  bool ageConfirmed,  bool aiProcessingConsent,  bool aiProcessingConsentShown,  double textScale,  int dailyQuestionsGoal,  int lastCelebratedStreak,  DateTime? continueStudyingDismissedAt,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.language,_that.themeMode,_that.soundEnabled,_that.hapticsEnabled,_that.ageConfirmed,_that.aiProcessingConsent,_that.aiProcessingConsentShown,_that.textScale,_that.dailyQuestionsGoal,_that.lastCelebratedStreak,_that.continueStudyingDismissedAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppSettings implements AppSettings {
  const _AppSettings({this.language = 'en', this.themeMode = 'auto', this.soundEnabled = true, this.hapticsEnabled = true, this.ageConfirmed = false, this.aiProcessingConsent = false, this.aiProcessingConsentShown = false, this.textScale = 1.0, this.dailyQuestionsGoal = 20, this.lastCelebratedStreak = 0, this.continueStudyingDismissedAt, this.updatedAt});
  factory _AppSettings.fromJson(Map<String, dynamic> json) => _$AppSettingsFromJson(json);

@override@JsonKey() final  String language;
@override@JsonKey() final  String themeMode;
@override@JsonKey() final  bool soundEnabled;
@override@JsonKey() final  bool hapticsEnabled;
/// Whether the user has confirmed they are 13 or older (COPPA compliance).
@override@JsonKey() final  bool ageConfirmed;
/// Whether the user has consented to AI data processing (Apple Nov 2025).
@override@JsonKey() final  bool aiProcessingConsent;
/// Whether the user has been shown the AI processing consent prompt.
@override@JsonKey() final  bool aiProcessingConsentShown;
/// Text scale factor for question/answer text (0.8 – 1.4, default 1.0).
@override@JsonKey() final  double textScale;
/// Daily questions goal set by user during onboarding (default 20 = "Regular").
@override@JsonKey() final  int dailyQuestionsGoal;
/// Last streak value for which the celebration overlay was shown.
/// Device-local only — not synced to cloud.
@override@JsonKey() final  int lastCelebratedStreak;
/// When the "Continue Studying" card was last dismissed.
/// Device-local only — not synced to cloud.
@override final  DateTime? continueStudyingDismissedAt;
/// Last time any setting was changed locally. Used for cloud merge
/// conflict resolution (newer timestamp wins).
@override final  DateTime? updatedAt;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingsCopyWith<_AppSettings> get copyWith => __$AppSettingsCopyWithImpl<_AppSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.language, language) || other.language == language)&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.soundEnabled, soundEnabled) || other.soundEnabled == soundEnabled)&&(identical(other.hapticsEnabled, hapticsEnabled) || other.hapticsEnabled == hapticsEnabled)&&(identical(other.ageConfirmed, ageConfirmed) || other.ageConfirmed == ageConfirmed)&&(identical(other.aiProcessingConsent, aiProcessingConsent) || other.aiProcessingConsent == aiProcessingConsent)&&(identical(other.aiProcessingConsentShown, aiProcessingConsentShown) || other.aiProcessingConsentShown == aiProcessingConsentShown)&&(identical(other.textScale, textScale) || other.textScale == textScale)&&(identical(other.dailyQuestionsGoal, dailyQuestionsGoal) || other.dailyQuestionsGoal == dailyQuestionsGoal)&&(identical(other.lastCelebratedStreak, lastCelebratedStreak) || other.lastCelebratedStreak == lastCelebratedStreak)&&(identical(other.continueStudyingDismissedAt, continueStudyingDismissedAt) || other.continueStudyingDismissedAt == continueStudyingDismissedAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,language,themeMode,soundEnabled,hapticsEnabled,ageConfirmed,aiProcessingConsent,aiProcessingConsentShown,textScale,dailyQuestionsGoal,lastCelebratedStreak,continueStudyingDismissedAt,updatedAt);

@override
String toString() {
  return 'AppSettings(language: $language, themeMode: $themeMode, soundEnabled: $soundEnabled, hapticsEnabled: $hapticsEnabled, ageConfirmed: $ageConfirmed, aiProcessingConsent: $aiProcessingConsent, aiProcessingConsentShown: $aiProcessingConsentShown, textScale: $textScale, dailyQuestionsGoal: $dailyQuestionsGoal, lastCelebratedStreak: $lastCelebratedStreak, continueStudyingDismissedAt: $continueStudyingDismissedAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$AppSettingsCopyWith<$Res> implements $AppSettingsCopyWith<$Res> {
  factory _$AppSettingsCopyWith(_AppSettings value, $Res Function(_AppSettings) _then) = __$AppSettingsCopyWithImpl;
@override @useResult
$Res call({
 String language, String themeMode, bool soundEnabled, bool hapticsEnabled, bool ageConfirmed, bool aiProcessingConsent, bool aiProcessingConsentShown, double textScale, int dailyQuestionsGoal, int lastCelebratedStreak, DateTime? continueStudyingDismissedAt, DateTime? updatedAt
});




}
/// @nodoc
class __$AppSettingsCopyWithImpl<$Res>
    implements _$AppSettingsCopyWith<$Res> {
  __$AppSettingsCopyWithImpl(this._self, this._then);

  final _AppSettings _self;
  final $Res Function(_AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? language = null,Object? themeMode = null,Object? soundEnabled = null,Object? hapticsEnabled = null,Object? ageConfirmed = null,Object? aiProcessingConsent = null,Object? aiProcessingConsentShown = null,Object? textScale = null,Object? dailyQuestionsGoal = null,Object? lastCelebratedStreak = null,Object? continueStudyingDismissedAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_AppSettings(
language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as String,soundEnabled: null == soundEnabled ? _self.soundEnabled : soundEnabled // ignore: cast_nullable_to_non_nullable
as bool,hapticsEnabled: null == hapticsEnabled ? _self.hapticsEnabled : hapticsEnabled // ignore: cast_nullable_to_non_nullable
as bool,ageConfirmed: null == ageConfirmed ? _self.ageConfirmed : ageConfirmed // ignore: cast_nullable_to_non_nullable
as bool,aiProcessingConsent: null == aiProcessingConsent ? _self.aiProcessingConsent : aiProcessingConsent // ignore: cast_nullable_to_non_nullable
as bool,aiProcessingConsentShown: null == aiProcessingConsentShown ? _self.aiProcessingConsentShown : aiProcessingConsentShown // ignore: cast_nullable_to_non_nullable
as bool,textScale: null == textScale ? _self.textScale : textScale // ignore: cast_nullable_to_non_nullable
as double,dailyQuestionsGoal: null == dailyQuestionsGoal ? _self.dailyQuestionsGoal : dailyQuestionsGoal // ignore: cast_nullable_to_non_nullable
as int,lastCelebratedStreak: null == lastCelebratedStreak ? _self.lastCelebratedStreak : lastCelebratedStreak // ignore: cast_nullable_to_non_nullable
as int,continueStudyingDismissedAt: freezed == continueStudyingDismissedAt ? _self.continueStudyingDismissedAt : continueStudyingDismissedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
