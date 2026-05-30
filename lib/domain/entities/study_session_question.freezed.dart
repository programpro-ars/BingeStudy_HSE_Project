// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'study_session_question.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StudySessionQuestion {

 String get question; List<String> get options; int get correctIndex; List<int>? get correctIndices; String get subtopic; QuestionType get type; String? get correctAnswer; List<String>? get acceptableKeywords;// New question type fields
 Map<String, String>? get matchPairs;// matching: term → definition
 List<String>? get orderedItems;// ordering: items in correct sequence
// AI-generated metadata for learning analytics
 String? get cognitiveLevel;// Bloom's taxonomy level (remember/understand/apply/analyze/evaluate/create)
 String? get misconceptionAddressed;// Common misconception the distractors reveal
@JsonKey(includeFromJson: false, includeToJson: false) String? get reviewCardId;
/// Create a copy of StudySessionQuestion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudySessionQuestionCopyWith<StudySessionQuestion> get copyWith => _$StudySessionQuestionCopyWithImpl<StudySessionQuestion>(this as StudySessionQuestion, _$identity);

  /// Serializes this StudySessionQuestion to a JSON map.
  Map<String, dynamic> toJson();




@override
String toString() {
  return 'StudySessionQuestion(question: $question, options: $options, correctIndex: $correctIndex, correctIndices: $correctIndices, subtopic: $subtopic, type: $type, correctAnswer: $correctAnswer, acceptableKeywords: $acceptableKeywords, matchPairs: $matchPairs, orderedItems: $orderedItems, cognitiveLevel: $cognitiveLevel, misconceptionAddressed: $misconceptionAddressed, reviewCardId: $reviewCardId)';
}


}

/// @nodoc
abstract mixin class $StudySessionQuestionCopyWith<$Res>  {
  factory $StudySessionQuestionCopyWith(StudySessionQuestion value, $Res Function(StudySessionQuestion) _then) = _$StudySessionQuestionCopyWithImpl;
@useResult
$Res call({
 String question, List<String> options, int correctIndex, List<int>? correctIndices, String subtopic, QuestionType type, String? correctAnswer, List<String>? acceptableKeywords, Map<String, String>? matchPairs, List<String>? orderedItems, String? cognitiveLevel, String? misconceptionAddressed,@JsonKey(includeFromJson: false, includeToJson: false) String? reviewCardId
});




}
/// @nodoc
class _$StudySessionQuestionCopyWithImpl<$Res>
    implements $StudySessionQuestionCopyWith<$Res> {
  _$StudySessionQuestionCopyWithImpl(this._self, this._then);

  final StudySessionQuestion _self;
  final $Res Function(StudySessionQuestion) _then;

/// Create a copy of StudySessionQuestion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? question = null,Object? options = null,Object? correctIndex = null,Object? correctIndices = freezed,Object? subtopic = null,Object? type = null,Object? correctAnswer = freezed,Object? acceptableKeywords = freezed,Object? matchPairs = freezed,Object? orderedItems = freezed,Object? cognitiveLevel = freezed,Object? misconceptionAddressed = freezed,Object? reviewCardId = freezed,}) {
  return _then(_self.copyWith(
question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<String>,correctIndex: null == correctIndex ? _self.correctIndex : correctIndex // ignore: cast_nullable_to_non_nullable
as int,correctIndices: freezed == correctIndices ? _self.correctIndices : correctIndices // ignore: cast_nullable_to_non_nullable
as List<int>?,subtopic: null == subtopic ? _self.subtopic : subtopic // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as QuestionType,correctAnswer: freezed == correctAnswer ? _self.correctAnswer : correctAnswer // ignore: cast_nullable_to_non_nullable
as String?,acceptableKeywords: freezed == acceptableKeywords ? _self.acceptableKeywords : acceptableKeywords // ignore: cast_nullable_to_non_nullable
as List<String>?,matchPairs: freezed == matchPairs ? _self.matchPairs : matchPairs // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,orderedItems: freezed == orderedItems ? _self.orderedItems : orderedItems // ignore: cast_nullable_to_non_nullable
as List<String>?,cognitiveLevel: freezed == cognitiveLevel ? _self.cognitiveLevel : cognitiveLevel // ignore: cast_nullable_to_non_nullable
as String?,misconceptionAddressed: freezed == misconceptionAddressed ? _self.misconceptionAddressed : misconceptionAddressed // ignore: cast_nullable_to_non_nullable
as String?,reviewCardId: freezed == reviewCardId ? _self.reviewCardId : reviewCardId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StudySessionQuestion].
extension StudySessionQuestionPatterns on StudySessionQuestion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudySessionQuestion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudySessionQuestion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudySessionQuestion value)  $default,){
final _that = this;
switch (_that) {
case _StudySessionQuestion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudySessionQuestion value)?  $default,){
final _that = this;
switch (_that) {
case _StudySessionQuestion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String question,  List<String> options,  int correctIndex,  List<int>? correctIndices,  String subtopic,  QuestionType type,  String? correctAnswer,  List<String>? acceptableKeywords,  Map<String, String>? matchPairs,  List<String>? orderedItems,  String? cognitiveLevel,  String? misconceptionAddressed, @JsonKey(includeFromJson: false, includeToJson: false)  String? reviewCardId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudySessionQuestion() when $default != null:
return $default(_that.question,_that.options,_that.correctIndex,_that.correctIndices,_that.subtopic,_that.type,_that.correctAnswer,_that.acceptableKeywords,_that.matchPairs,_that.orderedItems,_that.cognitiveLevel,_that.misconceptionAddressed,_that.reviewCardId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String question,  List<String> options,  int correctIndex,  List<int>? correctIndices,  String subtopic,  QuestionType type,  String? correctAnswer,  List<String>? acceptableKeywords,  Map<String, String>? matchPairs,  List<String>? orderedItems,  String? cognitiveLevel,  String? misconceptionAddressed, @JsonKey(includeFromJson: false, includeToJson: false)  String? reviewCardId)  $default,) {final _that = this;
switch (_that) {
case _StudySessionQuestion():
return $default(_that.question,_that.options,_that.correctIndex,_that.correctIndices,_that.subtopic,_that.type,_that.correctAnswer,_that.acceptableKeywords,_that.matchPairs,_that.orderedItems,_that.cognitiveLevel,_that.misconceptionAddressed,_that.reviewCardId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String question,  List<String> options,  int correctIndex,  List<int>? correctIndices,  String subtopic,  QuestionType type,  String? correctAnswer,  List<String>? acceptableKeywords,  Map<String, String>? matchPairs,  List<String>? orderedItems,  String? cognitiveLevel,  String? misconceptionAddressed, @JsonKey(includeFromJson: false, includeToJson: false)  String? reviewCardId)?  $default,) {final _that = this;
switch (_that) {
case _StudySessionQuestion() when $default != null:
return $default(_that.question,_that.options,_that.correctIndex,_that.correctIndices,_that.subtopic,_that.type,_that.correctAnswer,_that.acceptableKeywords,_that.matchPairs,_that.orderedItems,_that.cognitiveLevel,_that.misconceptionAddressed,_that.reviewCardId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StudySessionQuestion extends StudySessionQuestion {
  const _StudySessionQuestion({required this.question, required final  List<String> options, required this.correctIndex, final  List<int>? correctIndices, required this.subtopic, this.type = QuestionType.multipleChoice, this.correctAnswer, final  List<String>? acceptableKeywords, final  Map<String, String>? matchPairs, final  List<String>? orderedItems, this.cognitiveLevel, this.misconceptionAddressed, @JsonKey(includeFromJson: false, includeToJson: false) this.reviewCardId}): _options = options,_correctIndices = correctIndices,_acceptableKeywords = acceptableKeywords,_matchPairs = matchPairs,_orderedItems = orderedItems,super._();
  factory _StudySessionQuestion.fromJson(Map<String, dynamic> json) => _$StudySessionQuestionFromJson(json);

@override final  String question;
 final  List<String> _options;
@override List<String> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

@override final  int correctIndex;
 final  List<int>? _correctIndices;
@override List<int>? get correctIndices {
  final value = _correctIndices;
  if (value == null) return null;
  if (_correctIndices is EqualUnmodifiableListView) return _correctIndices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String subtopic;
@override@JsonKey() final  QuestionType type;
@override final  String? correctAnswer;
 final  List<String>? _acceptableKeywords;
@override List<String>? get acceptableKeywords {
  final value = _acceptableKeywords;
  if (value == null) return null;
  if (_acceptableKeywords is EqualUnmodifiableListView) return _acceptableKeywords;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

// New question type fields
 final  Map<String, String>? _matchPairs;
// New question type fields
@override Map<String, String>? get matchPairs {
  final value = _matchPairs;
  if (value == null) return null;
  if (_matchPairs is EqualUnmodifiableMapView) return _matchPairs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

// matching: term → definition
 final  List<String>? _orderedItems;
// matching: term → definition
@override List<String>? get orderedItems {
  final value = _orderedItems;
  if (value == null) return null;
  if (_orderedItems is EqualUnmodifiableListView) return _orderedItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

// ordering: items in correct sequence
// AI-generated metadata for learning analytics
@override final  String? cognitiveLevel;
// Bloom's taxonomy level (remember/understand/apply/analyze/evaluate/create)
@override final  String? misconceptionAddressed;
// Common misconception the distractors reveal
@override@JsonKey(includeFromJson: false, includeToJson: false) final  String? reviewCardId;

/// Create a copy of StudySessionQuestion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudySessionQuestionCopyWith<_StudySessionQuestion> get copyWith => __$StudySessionQuestionCopyWithImpl<_StudySessionQuestion>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StudySessionQuestionToJson(this, );
}



@override
String toString() {
  return 'StudySessionQuestion(question: $question, options: $options, correctIndex: $correctIndex, correctIndices: $correctIndices, subtopic: $subtopic, type: $type, correctAnswer: $correctAnswer, acceptableKeywords: $acceptableKeywords, matchPairs: $matchPairs, orderedItems: $orderedItems, cognitiveLevel: $cognitiveLevel, misconceptionAddressed: $misconceptionAddressed, reviewCardId: $reviewCardId)';
}


}

/// @nodoc
abstract mixin class _$StudySessionQuestionCopyWith<$Res> implements $StudySessionQuestionCopyWith<$Res> {
  factory _$StudySessionQuestionCopyWith(_StudySessionQuestion value, $Res Function(_StudySessionQuestion) _then) = __$StudySessionQuestionCopyWithImpl;
@override @useResult
$Res call({
 String question, List<String> options, int correctIndex, List<int>? correctIndices, String subtopic, QuestionType type, String? correctAnswer, List<String>? acceptableKeywords, Map<String, String>? matchPairs, List<String>? orderedItems, String? cognitiveLevel, String? misconceptionAddressed,@JsonKey(includeFromJson: false, includeToJson: false) String? reviewCardId
});




}
/// @nodoc
class __$StudySessionQuestionCopyWithImpl<$Res>
    implements _$StudySessionQuestionCopyWith<$Res> {
  __$StudySessionQuestionCopyWithImpl(this._self, this._then);

  final _StudySessionQuestion _self;
  final $Res Function(_StudySessionQuestion) _then;

/// Create a copy of StudySessionQuestion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? question = null,Object? options = null,Object? correctIndex = null,Object? correctIndices = freezed,Object? subtopic = null,Object? type = null,Object? correctAnswer = freezed,Object? acceptableKeywords = freezed,Object? matchPairs = freezed,Object? orderedItems = freezed,Object? cognitiveLevel = freezed,Object? misconceptionAddressed = freezed,Object? reviewCardId = freezed,}) {
  return _then(_StudySessionQuestion(
question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<String>,correctIndex: null == correctIndex ? _self.correctIndex : correctIndex // ignore: cast_nullable_to_non_nullable
as int,correctIndices: freezed == correctIndices ? _self._correctIndices : correctIndices // ignore: cast_nullable_to_non_nullable
as List<int>?,subtopic: null == subtopic ? _self.subtopic : subtopic // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as QuestionType,correctAnswer: freezed == correctAnswer ? _self.correctAnswer : correctAnswer // ignore: cast_nullable_to_non_nullable
as String?,acceptableKeywords: freezed == acceptableKeywords ? _self._acceptableKeywords : acceptableKeywords // ignore: cast_nullable_to_non_nullable
as List<String>?,matchPairs: freezed == matchPairs ? _self._matchPairs : matchPairs // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,orderedItems: freezed == orderedItems ? _self._orderedItems : orderedItems // ignore: cast_nullable_to_non_nullable
as List<String>?,cognitiveLevel: freezed == cognitiveLevel ? _self.cognitiveLevel : cognitiveLevel // ignore: cast_nullable_to_non_nullable
as String?,misconceptionAddressed: freezed == misconceptionAddressed ? _self.misconceptionAddressed : misconceptionAddressed // ignore: cast_nullable_to_non_nullable
as String?,reviewCardId: freezed == reviewCardId ? _self.reviewCardId : reviewCardId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
