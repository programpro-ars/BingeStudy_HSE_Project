// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_card.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewCard {

 String get id; String get questionHash; String? get examId; String get subtopic; double get easeFactor; int get interval; int get repetitions; DateTime get nextReviewDate; DateTime? get lastReviewDate; int get totalReviews; int get correctReviews; String get questionText; List<String> get options; int get correctIndex; List<int>? get correctIndices; QuestionType get type; String? get correctAnswer; List<String>? get acceptableKeywords; Map<String, String>? get matchPairs; List<String>? get orderedItems; String? get cognitiveLevel; String? get misconceptionAddressed; DateTime get createdAt; DateTime get updatedAt; bool get suspended;
/// Create a copy of ReviewCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewCardCopyWith<ReviewCard> get copyWith => _$ReviewCardCopyWithImpl<ReviewCard>(this as ReviewCard, _$identity);





@override
String toString() {
  return 'ReviewCard(id: $id, questionHash: $questionHash, examId: $examId, subtopic: $subtopic, easeFactor: $easeFactor, interval: $interval, repetitions: $repetitions, nextReviewDate: $nextReviewDate, lastReviewDate: $lastReviewDate, totalReviews: $totalReviews, correctReviews: $correctReviews, questionText: $questionText, options: $options, correctIndex: $correctIndex, correctIndices: $correctIndices, type: $type, correctAnswer: $correctAnswer, acceptableKeywords: $acceptableKeywords, matchPairs: $matchPairs, orderedItems: $orderedItems, cognitiveLevel: $cognitiveLevel, misconceptionAddressed: $misconceptionAddressed, createdAt: $createdAt, updatedAt: $updatedAt, suspended: $suspended)';
}


}

/// @nodoc
abstract mixin class $ReviewCardCopyWith<$Res>  {
  factory $ReviewCardCopyWith(ReviewCard value, $Res Function(ReviewCard) _then) = _$ReviewCardCopyWithImpl;
@useResult
$Res call({
 String id, String questionHash, String? examId, String subtopic, double easeFactor, int interval, int repetitions, DateTime nextReviewDate, DateTime? lastReviewDate, int totalReviews, int correctReviews, String questionText, List<String> options, int correctIndex, List<int>? correctIndices, QuestionType type, String? correctAnswer, List<String>? acceptableKeywords, Map<String, String>? matchPairs, List<String>? orderedItems, String? cognitiveLevel, String? misconceptionAddressed, DateTime createdAt, DateTime updatedAt, bool suspended
});




}
/// @nodoc
class _$ReviewCardCopyWithImpl<$Res>
    implements $ReviewCardCopyWith<$Res> {
  _$ReviewCardCopyWithImpl(this._self, this._then);

  final ReviewCard _self;
  final $Res Function(ReviewCard) _then;

/// Create a copy of ReviewCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? questionHash = null,Object? examId = freezed,Object? subtopic = null,Object? easeFactor = null,Object? interval = null,Object? repetitions = null,Object? nextReviewDate = null,Object? lastReviewDate = freezed,Object? totalReviews = null,Object? correctReviews = null,Object? questionText = null,Object? options = null,Object? correctIndex = null,Object? correctIndices = freezed,Object? type = null,Object? correctAnswer = freezed,Object? acceptableKeywords = freezed,Object? matchPairs = freezed,Object? orderedItems = freezed,Object? cognitiveLevel = freezed,Object? misconceptionAddressed = freezed,Object? createdAt = null,Object? updatedAt = null,Object? suspended = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,questionHash: null == questionHash ? _self.questionHash : questionHash // ignore: cast_nullable_to_non_nullable
as String,examId: freezed == examId ? _self.examId : examId // ignore: cast_nullable_to_non_nullable
as String?,subtopic: null == subtopic ? _self.subtopic : subtopic // ignore: cast_nullable_to_non_nullable
as String,easeFactor: null == easeFactor ? _self.easeFactor : easeFactor // ignore: cast_nullable_to_non_nullable
as double,interval: null == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as int,repetitions: null == repetitions ? _self.repetitions : repetitions // ignore: cast_nullable_to_non_nullable
as int,nextReviewDate: null == nextReviewDate ? _self.nextReviewDate : nextReviewDate // ignore: cast_nullable_to_non_nullable
as DateTime,lastReviewDate: freezed == lastReviewDate ? _self.lastReviewDate : lastReviewDate // ignore: cast_nullable_to_non_nullable
as DateTime?,totalReviews: null == totalReviews ? _self.totalReviews : totalReviews // ignore: cast_nullable_to_non_nullable
as int,correctReviews: null == correctReviews ? _self.correctReviews : correctReviews // ignore: cast_nullable_to_non_nullable
as int,questionText: null == questionText ? _self.questionText : questionText // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<String>,correctIndex: null == correctIndex ? _self.correctIndex : correctIndex // ignore: cast_nullable_to_non_nullable
as int,correctIndices: freezed == correctIndices ? _self.correctIndices : correctIndices // ignore: cast_nullable_to_non_nullable
as List<int>?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as QuestionType,correctAnswer: freezed == correctAnswer ? _self.correctAnswer : correctAnswer // ignore: cast_nullable_to_non_nullable
as String?,acceptableKeywords: freezed == acceptableKeywords ? _self.acceptableKeywords : acceptableKeywords // ignore: cast_nullable_to_non_nullable
as List<String>?,matchPairs: freezed == matchPairs ? _self.matchPairs : matchPairs // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,orderedItems: freezed == orderedItems ? _self.orderedItems : orderedItems // ignore: cast_nullable_to_non_nullable
as List<String>?,cognitiveLevel: freezed == cognitiveLevel ? _self.cognitiveLevel : cognitiveLevel // ignore: cast_nullable_to_non_nullable
as String?,misconceptionAddressed: freezed == misconceptionAddressed ? _self.misconceptionAddressed : misconceptionAddressed // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,suspended: null == suspended ? _self.suspended : suspended // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewCard].
extension ReviewCardPatterns on ReviewCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewCard value)  $default,){
final _that = this;
switch (_that) {
case _ReviewCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewCard value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String questionHash,  String? examId,  String subtopic,  double easeFactor,  int interval,  int repetitions,  DateTime nextReviewDate,  DateTime? lastReviewDate,  int totalReviews,  int correctReviews,  String questionText,  List<String> options,  int correctIndex,  List<int>? correctIndices,  QuestionType type,  String? correctAnswer,  List<String>? acceptableKeywords,  Map<String, String>? matchPairs,  List<String>? orderedItems,  String? cognitiveLevel,  String? misconceptionAddressed,  DateTime createdAt,  DateTime updatedAt,  bool suspended)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewCard() when $default != null:
return $default(_that.id,_that.questionHash,_that.examId,_that.subtopic,_that.easeFactor,_that.interval,_that.repetitions,_that.nextReviewDate,_that.lastReviewDate,_that.totalReviews,_that.correctReviews,_that.questionText,_that.options,_that.correctIndex,_that.correctIndices,_that.type,_that.correctAnswer,_that.acceptableKeywords,_that.matchPairs,_that.orderedItems,_that.cognitiveLevel,_that.misconceptionAddressed,_that.createdAt,_that.updatedAt,_that.suspended);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String questionHash,  String? examId,  String subtopic,  double easeFactor,  int interval,  int repetitions,  DateTime nextReviewDate,  DateTime? lastReviewDate,  int totalReviews,  int correctReviews,  String questionText,  List<String> options,  int correctIndex,  List<int>? correctIndices,  QuestionType type,  String? correctAnswer,  List<String>? acceptableKeywords,  Map<String, String>? matchPairs,  List<String>? orderedItems,  String? cognitiveLevel,  String? misconceptionAddressed,  DateTime createdAt,  DateTime updatedAt,  bool suspended)  $default,) {final _that = this;
switch (_that) {
case _ReviewCard():
return $default(_that.id,_that.questionHash,_that.examId,_that.subtopic,_that.easeFactor,_that.interval,_that.repetitions,_that.nextReviewDate,_that.lastReviewDate,_that.totalReviews,_that.correctReviews,_that.questionText,_that.options,_that.correctIndex,_that.correctIndices,_that.type,_that.correctAnswer,_that.acceptableKeywords,_that.matchPairs,_that.orderedItems,_that.cognitiveLevel,_that.misconceptionAddressed,_that.createdAt,_that.updatedAt,_that.suspended);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String questionHash,  String? examId,  String subtopic,  double easeFactor,  int interval,  int repetitions,  DateTime nextReviewDate,  DateTime? lastReviewDate,  int totalReviews,  int correctReviews,  String questionText,  List<String> options,  int correctIndex,  List<int>? correctIndices,  QuestionType type,  String? correctAnswer,  List<String>? acceptableKeywords,  Map<String, String>? matchPairs,  List<String>? orderedItems,  String? cognitiveLevel,  String? misconceptionAddressed,  DateTime createdAt,  DateTime updatedAt,  bool suspended)?  $default,) {final _that = this;
switch (_that) {
case _ReviewCard() when $default != null:
return $default(_that.id,_that.questionHash,_that.examId,_that.subtopic,_that.easeFactor,_that.interval,_that.repetitions,_that.nextReviewDate,_that.lastReviewDate,_that.totalReviews,_that.correctReviews,_that.questionText,_that.options,_that.correctIndex,_that.correctIndices,_that.type,_that.correctAnswer,_that.acceptableKeywords,_that.matchPairs,_that.orderedItems,_that.cognitiveLevel,_that.misconceptionAddressed,_that.createdAt,_that.updatedAt,_that.suspended);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewCard extends ReviewCard {
  const _ReviewCard({required this.id, required this.questionHash, this.examId, required this.subtopic, this.easeFactor = AppConstants.sm2DefaultEaseFactor, this.interval = 0, this.repetitions = 0, required this.nextReviewDate, this.lastReviewDate, this.totalReviews = 0, this.correctReviews = 0, required this.questionText, required final  List<String> options, required this.correctIndex, final  List<int>? correctIndices, required this.type, this.correctAnswer, final  List<String>? acceptableKeywords, final  Map<String, String>? matchPairs, final  List<String>? orderedItems, this.cognitiveLevel, this.misconceptionAddressed, required this.createdAt, required this.updatedAt, this.suspended = false}): _options = options,_correctIndices = correctIndices,_acceptableKeywords = acceptableKeywords,_matchPairs = matchPairs,_orderedItems = orderedItems,super._();
  

@override final  String id;
@override final  String questionHash;
@override final  String? examId;
@override final  String subtopic;
@override@JsonKey() final  double easeFactor;
@override@JsonKey() final  int interval;
@override@JsonKey() final  int repetitions;
@override final  DateTime nextReviewDate;
@override final  DateTime? lastReviewDate;
@override@JsonKey() final  int totalReviews;
@override@JsonKey() final  int correctReviews;
@override final  String questionText;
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

@override final  QuestionType type;
@override final  String? correctAnswer;
 final  List<String>? _acceptableKeywords;
@override List<String>? get acceptableKeywords {
  final value = _acceptableKeywords;
  if (value == null) return null;
  if (_acceptableKeywords is EqualUnmodifiableListView) return _acceptableKeywords;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  Map<String, String>? _matchPairs;
@override Map<String, String>? get matchPairs {
  final value = _matchPairs;
  if (value == null) return null;
  if (_matchPairs is EqualUnmodifiableMapView) return _matchPairs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  List<String>? _orderedItems;
@override List<String>? get orderedItems {
  final value = _orderedItems;
  if (value == null) return null;
  if (_orderedItems is EqualUnmodifiableListView) return _orderedItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? cognitiveLevel;
@override final  String? misconceptionAddressed;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override@JsonKey() final  bool suspended;

/// Create a copy of ReviewCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewCardCopyWith<_ReviewCard> get copyWith => __$ReviewCardCopyWithImpl<_ReviewCard>(this, _$identity);





@override
String toString() {
  return 'ReviewCard(id: $id, questionHash: $questionHash, examId: $examId, subtopic: $subtopic, easeFactor: $easeFactor, interval: $interval, repetitions: $repetitions, nextReviewDate: $nextReviewDate, lastReviewDate: $lastReviewDate, totalReviews: $totalReviews, correctReviews: $correctReviews, questionText: $questionText, options: $options, correctIndex: $correctIndex, correctIndices: $correctIndices, type: $type, correctAnswer: $correctAnswer, acceptableKeywords: $acceptableKeywords, matchPairs: $matchPairs, orderedItems: $orderedItems, cognitiveLevel: $cognitiveLevel, misconceptionAddressed: $misconceptionAddressed, createdAt: $createdAt, updatedAt: $updatedAt, suspended: $suspended)';
}


}

/// @nodoc
abstract mixin class _$ReviewCardCopyWith<$Res> implements $ReviewCardCopyWith<$Res> {
  factory _$ReviewCardCopyWith(_ReviewCard value, $Res Function(_ReviewCard) _then) = __$ReviewCardCopyWithImpl;
@override @useResult
$Res call({
 String id, String questionHash, String? examId, String subtopic, double easeFactor, int interval, int repetitions, DateTime nextReviewDate, DateTime? lastReviewDate, int totalReviews, int correctReviews, String questionText, List<String> options, int correctIndex, List<int>? correctIndices, QuestionType type, String? correctAnswer, List<String>? acceptableKeywords, Map<String, String>? matchPairs, List<String>? orderedItems, String? cognitiveLevel, String? misconceptionAddressed, DateTime createdAt, DateTime updatedAt, bool suspended
});




}
/// @nodoc
class __$ReviewCardCopyWithImpl<$Res>
    implements _$ReviewCardCopyWith<$Res> {
  __$ReviewCardCopyWithImpl(this._self, this._then);

  final _ReviewCard _self;
  final $Res Function(_ReviewCard) _then;

/// Create a copy of ReviewCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? questionHash = null,Object? examId = freezed,Object? subtopic = null,Object? easeFactor = null,Object? interval = null,Object? repetitions = null,Object? nextReviewDate = null,Object? lastReviewDate = freezed,Object? totalReviews = null,Object? correctReviews = null,Object? questionText = null,Object? options = null,Object? correctIndex = null,Object? correctIndices = freezed,Object? type = null,Object? correctAnswer = freezed,Object? acceptableKeywords = freezed,Object? matchPairs = freezed,Object? orderedItems = freezed,Object? cognitiveLevel = freezed,Object? misconceptionAddressed = freezed,Object? createdAt = null,Object? updatedAt = null,Object? suspended = null,}) {
  return _then(_ReviewCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,questionHash: null == questionHash ? _self.questionHash : questionHash // ignore: cast_nullable_to_non_nullable
as String,examId: freezed == examId ? _self.examId : examId // ignore: cast_nullable_to_non_nullable
as String?,subtopic: null == subtopic ? _self.subtopic : subtopic // ignore: cast_nullable_to_non_nullable
as String,easeFactor: null == easeFactor ? _self.easeFactor : easeFactor // ignore: cast_nullable_to_non_nullable
as double,interval: null == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as int,repetitions: null == repetitions ? _self.repetitions : repetitions // ignore: cast_nullable_to_non_nullable
as int,nextReviewDate: null == nextReviewDate ? _self.nextReviewDate : nextReviewDate // ignore: cast_nullable_to_non_nullable
as DateTime,lastReviewDate: freezed == lastReviewDate ? _self.lastReviewDate : lastReviewDate // ignore: cast_nullable_to_non_nullable
as DateTime?,totalReviews: null == totalReviews ? _self.totalReviews : totalReviews // ignore: cast_nullable_to_non_nullable
as int,correctReviews: null == correctReviews ? _self.correctReviews : correctReviews // ignore: cast_nullable_to_non_nullable
as int,questionText: null == questionText ? _self.questionText : questionText // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<String>,correctIndex: null == correctIndex ? _self.correctIndex : correctIndex // ignore: cast_nullable_to_non_nullable
as int,correctIndices: freezed == correctIndices ? _self._correctIndices : correctIndices // ignore: cast_nullable_to_non_nullable
as List<int>?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as QuestionType,correctAnswer: freezed == correctAnswer ? _self.correctAnswer : correctAnswer // ignore: cast_nullable_to_non_nullable
as String?,acceptableKeywords: freezed == acceptableKeywords ? _self._acceptableKeywords : acceptableKeywords // ignore: cast_nullable_to_non_nullable
as List<String>?,matchPairs: freezed == matchPairs ? _self._matchPairs : matchPairs // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,orderedItems: freezed == orderedItems ? _self._orderedItems : orderedItems // ignore: cast_nullable_to_non_nullable
as List<String>?,cognitiveLevel: freezed == cognitiveLevel ? _self.cognitiveLevel : cognitiveLevel // ignore: cast_nullable_to_non_nullable
as String?,misconceptionAddressed: freezed == misconceptionAddressed ? _self.misconceptionAddressed : misconceptionAddressed // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,suspended: null == suspended ? _self.suspended : suspended // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
