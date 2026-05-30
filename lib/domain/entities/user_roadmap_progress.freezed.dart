// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_roadmap_progress.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserRoadmapProgress {

 String get roadmapId; DateTime? get lastStudiedAt; Map<String, SubtopicProgress> get subtopicProgress; int get totalQuestionsAnswered; int get totalCorrectAnswers;
/// Create a copy of UserRoadmapProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserRoadmapProgressCopyWith<UserRoadmapProgress> get copyWith => _$UserRoadmapProgressCopyWithImpl<UserRoadmapProgress>(this as UserRoadmapProgress, _$identity);

  /// Serializes this UserRoadmapProgress to a JSON map.
  Map<String, dynamic> toJson();




@override
String toString() {
  return 'UserRoadmapProgress(roadmapId: $roadmapId, lastStudiedAt: $lastStudiedAt, subtopicProgress: $subtopicProgress, totalQuestionsAnswered: $totalQuestionsAnswered, totalCorrectAnswers: $totalCorrectAnswers)';
}


}

/// @nodoc
abstract mixin class $UserRoadmapProgressCopyWith<$Res>  {
  factory $UserRoadmapProgressCopyWith(UserRoadmapProgress value, $Res Function(UserRoadmapProgress) _then) = _$UserRoadmapProgressCopyWithImpl;
@useResult
$Res call({
 String roadmapId, DateTime? lastStudiedAt, Map<String, SubtopicProgress> subtopicProgress, int totalQuestionsAnswered, int totalCorrectAnswers
});




}
/// @nodoc
class _$UserRoadmapProgressCopyWithImpl<$Res>
    implements $UserRoadmapProgressCopyWith<$Res> {
  _$UserRoadmapProgressCopyWithImpl(this._self, this._then);

  final UserRoadmapProgress _self;
  final $Res Function(UserRoadmapProgress) _then;

/// Create a copy of UserRoadmapProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roadmapId = null,Object? lastStudiedAt = freezed,Object? subtopicProgress = null,Object? totalQuestionsAnswered = null,Object? totalCorrectAnswers = null,}) {
  return _then(_self.copyWith(
roadmapId: null == roadmapId ? _self.roadmapId : roadmapId // ignore: cast_nullable_to_non_nullable
as String,lastStudiedAt: freezed == lastStudiedAt ? _self.lastStudiedAt : lastStudiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,subtopicProgress: null == subtopicProgress ? _self.subtopicProgress : subtopicProgress // ignore: cast_nullable_to_non_nullable
as Map<String, SubtopicProgress>,totalQuestionsAnswered: null == totalQuestionsAnswered ? _self.totalQuestionsAnswered : totalQuestionsAnswered // ignore: cast_nullable_to_non_nullable
as int,totalCorrectAnswers: null == totalCorrectAnswers ? _self.totalCorrectAnswers : totalCorrectAnswers // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [UserRoadmapProgress].
extension UserRoadmapProgressPatterns on UserRoadmapProgress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserRoadmapProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserRoadmapProgress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserRoadmapProgress value)  $default,){
final _that = this;
switch (_that) {
case _UserRoadmapProgress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserRoadmapProgress value)?  $default,){
final _that = this;
switch (_that) {
case _UserRoadmapProgress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String roadmapId,  DateTime? lastStudiedAt,  Map<String, SubtopicProgress> subtopicProgress,  int totalQuestionsAnswered,  int totalCorrectAnswers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserRoadmapProgress() when $default != null:
return $default(_that.roadmapId,_that.lastStudiedAt,_that.subtopicProgress,_that.totalQuestionsAnswered,_that.totalCorrectAnswers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String roadmapId,  DateTime? lastStudiedAt,  Map<String, SubtopicProgress> subtopicProgress,  int totalQuestionsAnswered,  int totalCorrectAnswers)  $default,) {final _that = this;
switch (_that) {
case _UserRoadmapProgress():
return $default(_that.roadmapId,_that.lastStudiedAt,_that.subtopicProgress,_that.totalQuestionsAnswered,_that.totalCorrectAnswers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String roadmapId,  DateTime? lastStudiedAt,  Map<String, SubtopicProgress> subtopicProgress,  int totalQuestionsAnswered,  int totalCorrectAnswers)?  $default,) {final _that = this;
switch (_that) {
case _UserRoadmapProgress() when $default != null:
return $default(_that.roadmapId,_that.lastStudiedAt,_that.subtopicProgress,_that.totalQuestionsAnswered,_that.totalCorrectAnswers);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _UserRoadmapProgress extends UserRoadmapProgress {
  const _UserRoadmapProgress({required this.roadmapId, this.lastStudiedAt, final  Map<String, SubtopicProgress> subtopicProgress = const {}, this.totalQuestionsAnswered = 0, this.totalCorrectAnswers = 0}): _subtopicProgress = subtopicProgress,super._();
  factory _UserRoadmapProgress.fromJson(Map<String, dynamic> json) => _$UserRoadmapProgressFromJson(json);

@override final  String roadmapId;
@override final  DateTime? lastStudiedAt;
 final  Map<String, SubtopicProgress> _subtopicProgress;
@override@JsonKey() Map<String, SubtopicProgress> get subtopicProgress {
  if (_subtopicProgress is EqualUnmodifiableMapView) return _subtopicProgress;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_subtopicProgress);
}

@override@JsonKey() final  int totalQuestionsAnswered;
@override@JsonKey() final  int totalCorrectAnswers;

/// Create a copy of UserRoadmapProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserRoadmapProgressCopyWith<_UserRoadmapProgress> get copyWith => __$UserRoadmapProgressCopyWithImpl<_UserRoadmapProgress>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserRoadmapProgressToJson(this, );
}



@override
String toString() {
  return 'UserRoadmapProgress(roadmapId: $roadmapId, lastStudiedAt: $lastStudiedAt, subtopicProgress: $subtopicProgress, totalQuestionsAnswered: $totalQuestionsAnswered, totalCorrectAnswers: $totalCorrectAnswers)';
}


}

/// @nodoc
abstract mixin class _$UserRoadmapProgressCopyWith<$Res> implements $UserRoadmapProgressCopyWith<$Res> {
  factory _$UserRoadmapProgressCopyWith(_UserRoadmapProgress value, $Res Function(_UserRoadmapProgress) _then) = __$UserRoadmapProgressCopyWithImpl;
@override @useResult
$Res call({
 String roadmapId, DateTime? lastStudiedAt, Map<String, SubtopicProgress> subtopicProgress, int totalQuestionsAnswered, int totalCorrectAnswers
});




}
/// @nodoc
class __$UserRoadmapProgressCopyWithImpl<$Res>
    implements _$UserRoadmapProgressCopyWith<$Res> {
  __$UserRoadmapProgressCopyWithImpl(this._self, this._then);

  final _UserRoadmapProgress _self;
  final $Res Function(_UserRoadmapProgress) _then;

/// Create a copy of UserRoadmapProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? roadmapId = null,Object? lastStudiedAt = freezed,Object? subtopicProgress = null,Object? totalQuestionsAnswered = null,Object? totalCorrectAnswers = null,}) {
  return _then(_UserRoadmapProgress(
roadmapId: null == roadmapId ? _self.roadmapId : roadmapId // ignore: cast_nullable_to_non_nullable
as String,lastStudiedAt: freezed == lastStudiedAt ? _self.lastStudiedAt : lastStudiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,subtopicProgress: null == subtopicProgress ? _self._subtopicProgress : subtopicProgress // ignore: cast_nullable_to_non_nullable
as Map<String, SubtopicProgress>,totalQuestionsAnswered: null == totalQuestionsAnswered ? _self.totalQuestionsAnswered : totalQuestionsAnswered // ignore: cast_nullable_to_non_nullable
as int,totalCorrectAnswers: null == totalCorrectAnswers ? _self.totalCorrectAnswers : totalCorrectAnswers // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$SubtopicProgress {

 String get subtopicId; int get questionsAnswered; int get correctAnswers; DateTime? get lastStudiedAt; int get currentDifficultyIndex;
/// Create a copy of SubtopicProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubtopicProgressCopyWith<SubtopicProgress> get copyWith => _$SubtopicProgressCopyWithImpl<SubtopicProgress>(this as SubtopicProgress, _$identity);

  /// Serializes this SubtopicProgress to a JSON map.
  Map<String, dynamic> toJson();




@override
String toString() {
  return 'SubtopicProgress(subtopicId: $subtopicId, questionsAnswered: $questionsAnswered, correctAnswers: $correctAnswers, lastStudiedAt: $lastStudiedAt, currentDifficultyIndex: $currentDifficultyIndex)';
}


}

/// @nodoc
abstract mixin class $SubtopicProgressCopyWith<$Res>  {
  factory $SubtopicProgressCopyWith(SubtopicProgress value, $Res Function(SubtopicProgress) _then) = _$SubtopicProgressCopyWithImpl;
@useResult
$Res call({
 String subtopicId, int questionsAnswered, int correctAnswers, DateTime? lastStudiedAt, int currentDifficultyIndex
});




}
/// @nodoc
class _$SubtopicProgressCopyWithImpl<$Res>
    implements $SubtopicProgressCopyWith<$Res> {
  _$SubtopicProgressCopyWithImpl(this._self, this._then);

  final SubtopicProgress _self;
  final $Res Function(SubtopicProgress) _then;

/// Create a copy of SubtopicProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? subtopicId = null,Object? questionsAnswered = null,Object? correctAnswers = null,Object? lastStudiedAt = freezed,Object? currentDifficultyIndex = null,}) {
  return _then(_self.copyWith(
subtopicId: null == subtopicId ? _self.subtopicId : subtopicId // ignore: cast_nullable_to_non_nullable
as String,questionsAnswered: null == questionsAnswered ? _self.questionsAnswered : questionsAnswered // ignore: cast_nullable_to_non_nullable
as int,correctAnswers: null == correctAnswers ? _self.correctAnswers : correctAnswers // ignore: cast_nullable_to_non_nullable
as int,lastStudiedAt: freezed == lastStudiedAt ? _self.lastStudiedAt : lastStudiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,currentDifficultyIndex: null == currentDifficultyIndex ? _self.currentDifficultyIndex : currentDifficultyIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SubtopicProgress].
extension SubtopicProgressPatterns on SubtopicProgress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubtopicProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubtopicProgress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubtopicProgress value)  $default,){
final _that = this;
switch (_that) {
case _SubtopicProgress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubtopicProgress value)?  $default,){
final _that = this;
switch (_that) {
case _SubtopicProgress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String subtopicId,  int questionsAnswered,  int correctAnswers,  DateTime? lastStudiedAt,  int currentDifficultyIndex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubtopicProgress() when $default != null:
return $default(_that.subtopicId,_that.questionsAnswered,_that.correctAnswers,_that.lastStudiedAt,_that.currentDifficultyIndex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String subtopicId,  int questionsAnswered,  int correctAnswers,  DateTime? lastStudiedAt,  int currentDifficultyIndex)  $default,) {final _that = this;
switch (_that) {
case _SubtopicProgress():
return $default(_that.subtopicId,_that.questionsAnswered,_that.correctAnswers,_that.lastStudiedAt,_that.currentDifficultyIndex);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String subtopicId,  int questionsAnswered,  int correctAnswers,  DateTime? lastStudiedAt,  int currentDifficultyIndex)?  $default,) {final _that = this;
switch (_that) {
case _SubtopicProgress() when $default != null:
return $default(_that.subtopicId,_that.questionsAnswered,_that.correctAnswers,_that.lastStudiedAt,_that.currentDifficultyIndex);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SubtopicProgress extends SubtopicProgress {
  const _SubtopicProgress({required this.subtopicId, this.questionsAnswered = 0, this.correctAnswers = 0, this.lastStudiedAt, this.currentDifficultyIndex = 0}): super._();
  factory _SubtopicProgress.fromJson(Map<String, dynamic> json) => _$SubtopicProgressFromJson(json);

@override final  String subtopicId;
@override@JsonKey() final  int questionsAnswered;
@override@JsonKey() final  int correctAnswers;
@override final  DateTime? lastStudiedAt;
@override@JsonKey() final  int currentDifficultyIndex;

/// Create a copy of SubtopicProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubtopicProgressCopyWith<_SubtopicProgress> get copyWith => __$SubtopicProgressCopyWithImpl<_SubtopicProgress>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubtopicProgressToJson(this, );
}



@override
String toString() {
  return 'SubtopicProgress(subtopicId: $subtopicId, questionsAnswered: $questionsAnswered, correctAnswers: $correctAnswers, lastStudiedAt: $lastStudiedAt, currentDifficultyIndex: $currentDifficultyIndex)';
}


}

/// @nodoc
abstract mixin class _$SubtopicProgressCopyWith<$Res> implements $SubtopicProgressCopyWith<$Res> {
  factory _$SubtopicProgressCopyWith(_SubtopicProgress value, $Res Function(_SubtopicProgress) _then) = __$SubtopicProgressCopyWithImpl;
@override @useResult
$Res call({
 String subtopicId, int questionsAnswered, int correctAnswers, DateTime? lastStudiedAt, int currentDifficultyIndex
});




}
/// @nodoc
class __$SubtopicProgressCopyWithImpl<$Res>
    implements _$SubtopicProgressCopyWith<$Res> {
  __$SubtopicProgressCopyWithImpl(this._self, this._then);

  final _SubtopicProgress _self;
  final $Res Function(_SubtopicProgress) _then;

/// Create a copy of SubtopicProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? subtopicId = null,Object? questionsAnswered = null,Object? correctAnswers = null,Object? lastStudiedAt = freezed,Object? currentDifficultyIndex = null,}) {
  return _then(_SubtopicProgress(
subtopicId: null == subtopicId ? _self.subtopicId : subtopicId // ignore: cast_nullable_to_non_nullable
as String,questionsAnswered: null == questionsAnswered ? _self.questionsAnswered : questionsAnswered // ignore: cast_nullable_to_non_nullable
as int,correctAnswers: null == correctAnswers ? _self.correctAnswers : correctAnswers // ignore: cast_nullable_to_non_nullable
as int,lastStudiedAt: freezed == lastStudiedAt ? _self.lastStudiedAt : lastStudiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,currentDifficultyIndex: null == currentDifficultyIndex ? _self.currentDifficultyIndex : currentDifficultyIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
