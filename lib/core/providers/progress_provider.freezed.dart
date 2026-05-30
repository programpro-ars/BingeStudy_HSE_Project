// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'progress_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProgressState {

 int get currentStreak; int get longestStreak; int get totalSessions; int get totalQuestions; int get totalCorrect; double get overallAccuracy; int get totalXP; int get currentLevel; String get currentLevelTitle; double get progressToNextLevel; int get xpForNextLevel;
/// Create a copy of ProgressState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProgressStateCopyWith<ProgressState> get copyWith => _$ProgressStateCopyWithImpl<ProgressState>(this as ProgressState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProgressState&&(identical(other.currentStreak, currentStreak) || other.currentStreak == currentStreak)&&(identical(other.longestStreak, longestStreak) || other.longestStreak == longestStreak)&&(identical(other.totalSessions, totalSessions) || other.totalSessions == totalSessions)&&(identical(other.totalQuestions, totalQuestions) || other.totalQuestions == totalQuestions)&&(identical(other.totalCorrect, totalCorrect) || other.totalCorrect == totalCorrect)&&(identical(other.overallAccuracy, overallAccuracy) || other.overallAccuracy == overallAccuracy)&&(identical(other.totalXP, totalXP) || other.totalXP == totalXP)&&(identical(other.currentLevel, currentLevel) || other.currentLevel == currentLevel)&&(identical(other.currentLevelTitle, currentLevelTitle) || other.currentLevelTitle == currentLevelTitle)&&(identical(other.progressToNextLevel, progressToNextLevel) || other.progressToNextLevel == progressToNextLevel)&&(identical(other.xpForNextLevel, xpForNextLevel) || other.xpForNextLevel == xpForNextLevel));
}


@override
int get hashCode => Object.hash(runtimeType,currentStreak,longestStreak,totalSessions,totalQuestions,totalCorrect,overallAccuracy,totalXP,currentLevel,currentLevelTitle,progressToNextLevel,xpForNextLevel);

@override
String toString() {
  return 'ProgressState(currentStreak: $currentStreak, longestStreak: $longestStreak, totalSessions: $totalSessions, totalQuestions: $totalQuestions, totalCorrect: $totalCorrect, overallAccuracy: $overallAccuracy, totalXP: $totalXP, currentLevel: $currentLevel, currentLevelTitle: $currentLevelTitle, progressToNextLevel: $progressToNextLevel, xpForNextLevel: $xpForNextLevel)';
}


}

/// @nodoc
abstract mixin class $ProgressStateCopyWith<$Res>  {
  factory $ProgressStateCopyWith(ProgressState value, $Res Function(ProgressState) _then) = _$ProgressStateCopyWithImpl;
@useResult
$Res call({
 int currentStreak, int longestStreak, int totalSessions, int totalQuestions, int totalCorrect, double overallAccuracy, int totalXP, int currentLevel, String currentLevelTitle, double progressToNextLevel, int xpForNextLevel
});




}
/// @nodoc
class _$ProgressStateCopyWithImpl<$Res>
    implements $ProgressStateCopyWith<$Res> {
  _$ProgressStateCopyWithImpl(this._self, this._then);

  final ProgressState _self;
  final $Res Function(ProgressState) _then;

/// Create a copy of ProgressState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentStreak = null,Object? longestStreak = null,Object? totalSessions = null,Object? totalQuestions = null,Object? totalCorrect = null,Object? overallAccuracy = null,Object? totalXP = null,Object? currentLevel = null,Object? currentLevelTitle = null,Object? progressToNextLevel = null,Object? xpForNextLevel = null,}) {
  return _then(_self.copyWith(
currentStreak: null == currentStreak ? _self.currentStreak : currentStreak // ignore: cast_nullable_to_non_nullable
as int,longestStreak: null == longestStreak ? _self.longestStreak : longestStreak // ignore: cast_nullable_to_non_nullable
as int,totalSessions: null == totalSessions ? _self.totalSessions : totalSessions // ignore: cast_nullable_to_non_nullable
as int,totalQuestions: null == totalQuestions ? _self.totalQuestions : totalQuestions // ignore: cast_nullable_to_non_nullable
as int,totalCorrect: null == totalCorrect ? _self.totalCorrect : totalCorrect // ignore: cast_nullable_to_non_nullable
as int,overallAccuracy: null == overallAccuracy ? _self.overallAccuracy : overallAccuracy // ignore: cast_nullable_to_non_nullable
as double,totalXP: null == totalXP ? _self.totalXP : totalXP // ignore: cast_nullable_to_non_nullable
as int,currentLevel: null == currentLevel ? _self.currentLevel : currentLevel // ignore: cast_nullable_to_non_nullable
as int,currentLevelTitle: null == currentLevelTitle ? _self.currentLevelTitle : currentLevelTitle // ignore: cast_nullable_to_non_nullable
as String,progressToNextLevel: null == progressToNextLevel ? _self.progressToNextLevel : progressToNextLevel // ignore: cast_nullable_to_non_nullable
as double,xpForNextLevel: null == xpForNextLevel ? _self.xpForNextLevel : xpForNextLevel // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ProgressState].
extension ProgressStatePatterns on ProgressState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProgressState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProgressState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProgressState value)  $default,){
final _that = this;
switch (_that) {
case _ProgressState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProgressState value)?  $default,){
final _that = this;
switch (_that) {
case _ProgressState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int currentStreak,  int longestStreak,  int totalSessions,  int totalQuestions,  int totalCorrect,  double overallAccuracy,  int totalXP,  int currentLevel,  String currentLevelTitle,  double progressToNextLevel,  int xpForNextLevel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProgressState() when $default != null:
return $default(_that.currentStreak,_that.longestStreak,_that.totalSessions,_that.totalQuestions,_that.totalCorrect,_that.overallAccuracy,_that.totalXP,_that.currentLevel,_that.currentLevelTitle,_that.progressToNextLevel,_that.xpForNextLevel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int currentStreak,  int longestStreak,  int totalSessions,  int totalQuestions,  int totalCorrect,  double overallAccuracy,  int totalXP,  int currentLevel,  String currentLevelTitle,  double progressToNextLevel,  int xpForNextLevel)  $default,) {final _that = this;
switch (_that) {
case _ProgressState():
return $default(_that.currentStreak,_that.longestStreak,_that.totalSessions,_that.totalQuestions,_that.totalCorrect,_that.overallAccuracy,_that.totalXP,_that.currentLevel,_that.currentLevelTitle,_that.progressToNextLevel,_that.xpForNextLevel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int currentStreak,  int longestStreak,  int totalSessions,  int totalQuestions,  int totalCorrect,  double overallAccuracy,  int totalXP,  int currentLevel,  String currentLevelTitle,  double progressToNextLevel,  int xpForNextLevel)?  $default,) {final _that = this;
switch (_that) {
case _ProgressState() when $default != null:
return $default(_that.currentStreak,_that.longestStreak,_that.totalSessions,_that.totalQuestions,_that.totalCorrect,_that.overallAccuracy,_that.totalXP,_that.currentLevel,_that.currentLevelTitle,_that.progressToNextLevel,_that.xpForNextLevel);case _:
  return null;

}
}

}

/// @nodoc


class _ProgressState implements ProgressState {
  const _ProgressState({this.currentStreak = 0, this.longestStreak = 0, this.totalSessions = 0, this.totalQuestions = 0, this.totalCorrect = 0, this.overallAccuracy = 0.0, this.totalXP = 0, this.currentLevel = 1, this.currentLevelTitle = '', this.progressToNextLevel = 0.0, this.xpForNextLevel = 0});
  

@override@JsonKey() final  int currentStreak;
@override@JsonKey() final  int longestStreak;
@override@JsonKey() final  int totalSessions;
@override@JsonKey() final  int totalQuestions;
@override@JsonKey() final  int totalCorrect;
@override@JsonKey() final  double overallAccuracy;
@override@JsonKey() final  int totalXP;
@override@JsonKey() final  int currentLevel;
@override@JsonKey() final  String currentLevelTitle;
@override@JsonKey() final  double progressToNextLevel;
@override@JsonKey() final  int xpForNextLevel;

/// Create a copy of ProgressState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProgressStateCopyWith<_ProgressState> get copyWith => __$ProgressStateCopyWithImpl<_ProgressState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProgressState&&(identical(other.currentStreak, currentStreak) || other.currentStreak == currentStreak)&&(identical(other.longestStreak, longestStreak) || other.longestStreak == longestStreak)&&(identical(other.totalSessions, totalSessions) || other.totalSessions == totalSessions)&&(identical(other.totalQuestions, totalQuestions) || other.totalQuestions == totalQuestions)&&(identical(other.totalCorrect, totalCorrect) || other.totalCorrect == totalCorrect)&&(identical(other.overallAccuracy, overallAccuracy) || other.overallAccuracy == overallAccuracy)&&(identical(other.totalXP, totalXP) || other.totalXP == totalXP)&&(identical(other.currentLevel, currentLevel) || other.currentLevel == currentLevel)&&(identical(other.currentLevelTitle, currentLevelTitle) || other.currentLevelTitle == currentLevelTitle)&&(identical(other.progressToNextLevel, progressToNextLevel) || other.progressToNextLevel == progressToNextLevel)&&(identical(other.xpForNextLevel, xpForNextLevel) || other.xpForNextLevel == xpForNextLevel));
}


@override
int get hashCode => Object.hash(runtimeType,currentStreak,longestStreak,totalSessions,totalQuestions,totalCorrect,overallAccuracy,totalXP,currentLevel,currentLevelTitle,progressToNextLevel,xpForNextLevel);

@override
String toString() {
  return 'ProgressState(currentStreak: $currentStreak, longestStreak: $longestStreak, totalSessions: $totalSessions, totalQuestions: $totalQuestions, totalCorrect: $totalCorrect, overallAccuracy: $overallAccuracy, totalXP: $totalXP, currentLevel: $currentLevel, currentLevelTitle: $currentLevelTitle, progressToNextLevel: $progressToNextLevel, xpForNextLevel: $xpForNextLevel)';
}


}

/// @nodoc
abstract mixin class _$ProgressStateCopyWith<$Res> implements $ProgressStateCopyWith<$Res> {
  factory _$ProgressStateCopyWith(_ProgressState value, $Res Function(_ProgressState) _then) = __$ProgressStateCopyWithImpl;
@override @useResult
$Res call({
 int currentStreak, int longestStreak, int totalSessions, int totalQuestions, int totalCorrect, double overallAccuracy, int totalXP, int currentLevel, String currentLevelTitle, double progressToNextLevel, int xpForNextLevel
});




}
/// @nodoc
class __$ProgressStateCopyWithImpl<$Res>
    implements _$ProgressStateCopyWith<$Res> {
  __$ProgressStateCopyWithImpl(this._self, this._then);

  final _ProgressState _self;
  final $Res Function(_ProgressState) _then;

/// Create a copy of ProgressState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentStreak = null,Object? longestStreak = null,Object? totalSessions = null,Object? totalQuestions = null,Object? totalCorrect = null,Object? overallAccuracy = null,Object? totalXP = null,Object? currentLevel = null,Object? currentLevelTitle = null,Object? progressToNextLevel = null,Object? xpForNextLevel = null,}) {
  return _then(_ProgressState(
currentStreak: null == currentStreak ? _self.currentStreak : currentStreak // ignore: cast_nullable_to_non_nullable
as int,longestStreak: null == longestStreak ? _self.longestStreak : longestStreak // ignore: cast_nullable_to_non_nullable
as int,totalSessions: null == totalSessions ? _self.totalSessions : totalSessions // ignore: cast_nullable_to_non_nullable
as int,totalQuestions: null == totalQuestions ? _self.totalQuestions : totalQuestions // ignore: cast_nullable_to_non_nullable
as int,totalCorrect: null == totalCorrect ? _self.totalCorrect : totalCorrect // ignore: cast_nullable_to_non_nullable
as int,overallAccuracy: null == overallAccuracy ? _self.overallAccuracy : overallAccuracy // ignore: cast_nullable_to_non_nullable
as double,totalXP: null == totalXP ? _self.totalXP : totalXP // ignore: cast_nullable_to_non_nullable
as int,currentLevel: null == currentLevel ? _self.currentLevel : currentLevel // ignore: cast_nullable_to_non_nullable
as int,currentLevelTitle: null == currentLevelTitle ? _self.currentLevelTitle : currentLevelTitle // ignore: cast_nullable_to_non_nullable
as String,progressToNextLevel: null == progressToNextLevel ? _self.progressToNextLevel : progressToNextLevel // ignore: cast_nullable_to_non_nullable
as double,xpForNextLevel: null == xpForNextLevel ? _self.xpForNextLevel : xpForNextLevel // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
