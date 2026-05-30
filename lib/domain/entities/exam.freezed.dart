// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'exam.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Exam {

 String get id; String get name; DateTime? get examDate; List<String> get subtopics; DateTime get createdAt; DateTime? get lastStudiedAt; int get colorIndex; List<TopicConcept>? get keyConcepts; Map<String, List<String>>? get topicTerminology; DifficultyIndicators? get difficultyIndicators; List<String>? get testableTopics; String? get documentContext; List<ExamAttachment>? get attachments;
/// Create a copy of Exam
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExamCopyWith<Exam> get copyWith => _$ExamCopyWithImpl<Exam>(this as Exam, _$identity);

  /// Serializes this Exam to a JSON map.
  Map<String, dynamic> toJson();




@override
String toString() {
  return 'Exam(id: $id, name: $name, examDate: $examDate, subtopics: $subtopics, createdAt: $createdAt, lastStudiedAt: $lastStudiedAt, colorIndex: $colorIndex, keyConcepts: $keyConcepts, topicTerminology: $topicTerminology, difficultyIndicators: $difficultyIndicators, testableTopics: $testableTopics, documentContext: $documentContext, attachments: $attachments)';
}


}

/// @nodoc
abstract mixin class $ExamCopyWith<$Res>  {
  factory $ExamCopyWith(Exam value, $Res Function(Exam) _then) = _$ExamCopyWithImpl;
@useResult
$Res call({
 String id, String name, DateTime? examDate, List<String> subtopics, DateTime createdAt, DateTime? lastStudiedAt, int colorIndex, List<TopicConcept>? keyConcepts, Map<String, List<String>>? topicTerminology, DifficultyIndicators? difficultyIndicators, List<String>? testableTopics, String? documentContext, List<ExamAttachment>? attachments
});


$DifficultyIndicatorsCopyWith<$Res>? get difficultyIndicators;

}
/// @nodoc
class _$ExamCopyWithImpl<$Res>
    implements $ExamCopyWith<$Res> {
  _$ExamCopyWithImpl(this._self, this._then);

  final Exam _self;
  final $Res Function(Exam) _then;

/// Create a copy of Exam
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? examDate = freezed,Object? subtopics = null,Object? createdAt = null,Object? lastStudiedAt = freezed,Object? colorIndex = null,Object? keyConcepts = freezed,Object? topicTerminology = freezed,Object? difficultyIndicators = freezed,Object? testableTopics = freezed,Object? documentContext = freezed,Object? attachments = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,examDate: freezed == examDate ? _self.examDate : examDate // ignore: cast_nullable_to_non_nullable
as DateTime?,subtopics: null == subtopics ? _self.subtopics : subtopics // ignore: cast_nullable_to_non_nullable
as List<String>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastStudiedAt: freezed == lastStudiedAt ? _self.lastStudiedAt : lastStudiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,colorIndex: null == colorIndex ? _self.colorIndex : colorIndex // ignore: cast_nullable_to_non_nullable
as int,keyConcepts: freezed == keyConcepts ? _self.keyConcepts : keyConcepts // ignore: cast_nullable_to_non_nullable
as List<TopicConcept>?,topicTerminology: freezed == topicTerminology ? _self.topicTerminology : topicTerminology // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>?,difficultyIndicators: freezed == difficultyIndicators ? _self.difficultyIndicators : difficultyIndicators // ignore: cast_nullable_to_non_nullable
as DifficultyIndicators?,testableTopics: freezed == testableTopics ? _self.testableTopics : testableTopics // ignore: cast_nullable_to_non_nullable
as List<String>?,documentContext: freezed == documentContext ? _self.documentContext : documentContext // ignore: cast_nullable_to_non_nullable
as String?,attachments: freezed == attachments ? _self.attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<ExamAttachment>?,
  ));
}
/// Create a copy of Exam
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DifficultyIndicatorsCopyWith<$Res>? get difficultyIndicators {
    if (_self.difficultyIndicators == null) {
    return null;
  }

  return $DifficultyIndicatorsCopyWith<$Res>(_self.difficultyIndicators!, (value) {
    return _then(_self.copyWith(difficultyIndicators: value));
  });
}
}


/// Adds pattern-matching-related methods to [Exam].
extension ExamPatterns on Exam {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Exam value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Exam() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Exam value)  $default,){
final _that = this;
switch (_that) {
case _Exam():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Exam value)?  $default,){
final _that = this;
switch (_that) {
case _Exam() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  DateTime? examDate,  List<String> subtopics,  DateTime createdAt,  DateTime? lastStudiedAt,  int colorIndex,  List<TopicConcept>? keyConcepts,  Map<String, List<String>>? topicTerminology,  DifficultyIndicators? difficultyIndicators,  List<String>? testableTopics,  String? documentContext,  List<ExamAttachment>? attachments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Exam() when $default != null:
return $default(_that.id,_that.name,_that.examDate,_that.subtopics,_that.createdAt,_that.lastStudiedAt,_that.colorIndex,_that.keyConcepts,_that.topicTerminology,_that.difficultyIndicators,_that.testableTopics,_that.documentContext,_that.attachments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  DateTime? examDate,  List<String> subtopics,  DateTime createdAt,  DateTime? lastStudiedAt,  int colorIndex,  List<TopicConcept>? keyConcepts,  Map<String, List<String>>? topicTerminology,  DifficultyIndicators? difficultyIndicators,  List<String>? testableTopics,  String? documentContext,  List<ExamAttachment>? attachments)  $default,) {final _that = this;
switch (_that) {
case _Exam():
return $default(_that.id,_that.name,_that.examDate,_that.subtopics,_that.createdAt,_that.lastStudiedAt,_that.colorIndex,_that.keyConcepts,_that.topicTerminology,_that.difficultyIndicators,_that.testableTopics,_that.documentContext,_that.attachments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  DateTime? examDate,  List<String> subtopics,  DateTime createdAt,  DateTime? lastStudiedAt,  int colorIndex,  List<TopicConcept>? keyConcepts,  Map<String, List<String>>? topicTerminology,  DifficultyIndicators? difficultyIndicators,  List<String>? testableTopics,  String? documentContext,  List<ExamAttachment>? attachments)?  $default,) {final _that = this;
switch (_that) {
case _Exam() when $default != null:
return $default(_that.id,_that.name,_that.examDate,_that.subtopics,_that.createdAt,_that.lastStudiedAt,_that.colorIndex,_that.keyConcepts,_that.topicTerminology,_that.difficultyIndicators,_that.testableTopics,_that.documentContext,_that.attachments);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class _Exam extends Exam {
  const _Exam({required this.id, required this.name, this.examDate, required final  List<String> subtopics, required this.createdAt, this.lastStudiedAt, this.colorIndex = 0, final  List<TopicConcept>? keyConcepts, final  Map<String, List<String>>? topicTerminology, this.difficultyIndicators, final  List<String>? testableTopics, this.documentContext, final  List<ExamAttachment>? attachments}): _subtopics = subtopics,_keyConcepts = keyConcepts,_topicTerminology = topicTerminology,_testableTopics = testableTopics,_attachments = attachments,super._();
  factory _Exam.fromJson(Map<String, dynamic> json) => _$ExamFromJson(json);

@override final  String id;
@override final  String name;
@override final  DateTime? examDate;
 final  List<String> _subtopics;
@override List<String> get subtopics {
  if (_subtopics is EqualUnmodifiableListView) return _subtopics;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_subtopics);
}

@override final  DateTime createdAt;
@override final  DateTime? lastStudiedAt;
@override@JsonKey() final  int colorIndex;
 final  List<TopicConcept>? _keyConcepts;
@override List<TopicConcept>? get keyConcepts {
  final value = _keyConcepts;
  if (value == null) return null;
  if (_keyConcepts is EqualUnmodifiableListView) return _keyConcepts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  Map<String, List<String>>? _topicTerminology;
@override Map<String, List<String>>? get topicTerminology {
  final value = _topicTerminology;
  if (value == null) return null;
  if (_topicTerminology is EqualUnmodifiableMapView) return _topicTerminology;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override final  DifficultyIndicators? difficultyIndicators;
 final  List<String>? _testableTopics;
@override List<String>? get testableTopics {
  final value = _testableTopics;
  if (value == null) return null;
  if (_testableTopics is EqualUnmodifiableListView) return _testableTopics;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? documentContext;
 final  List<ExamAttachment>? _attachments;
@override List<ExamAttachment>? get attachments {
  final value = _attachments;
  if (value == null) return null;
  if (_attachments is EqualUnmodifiableListView) return _attachments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of Exam
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExamCopyWith<_Exam> get copyWith => __$ExamCopyWithImpl<_Exam>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExamToJson(this, );
}



@override
String toString() {
  return 'Exam(id: $id, name: $name, examDate: $examDate, subtopics: $subtopics, createdAt: $createdAt, lastStudiedAt: $lastStudiedAt, colorIndex: $colorIndex, keyConcepts: $keyConcepts, topicTerminology: $topicTerminology, difficultyIndicators: $difficultyIndicators, testableTopics: $testableTopics, documentContext: $documentContext, attachments: $attachments)';
}


}

/// @nodoc
abstract mixin class _$ExamCopyWith<$Res> implements $ExamCopyWith<$Res> {
  factory _$ExamCopyWith(_Exam value, $Res Function(_Exam) _then) = __$ExamCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, DateTime? examDate, List<String> subtopics, DateTime createdAt, DateTime? lastStudiedAt, int colorIndex, List<TopicConcept>? keyConcepts, Map<String, List<String>>? topicTerminology, DifficultyIndicators? difficultyIndicators, List<String>? testableTopics, String? documentContext, List<ExamAttachment>? attachments
});


@override $DifficultyIndicatorsCopyWith<$Res>? get difficultyIndicators;

}
/// @nodoc
class __$ExamCopyWithImpl<$Res>
    implements _$ExamCopyWith<$Res> {
  __$ExamCopyWithImpl(this._self, this._then);

  final _Exam _self;
  final $Res Function(_Exam) _then;

/// Create a copy of Exam
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? examDate = freezed,Object? subtopics = null,Object? createdAt = null,Object? lastStudiedAt = freezed,Object? colorIndex = null,Object? keyConcepts = freezed,Object? topicTerminology = freezed,Object? difficultyIndicators = freezed,Object? testableTopics = freezed,Object? documentContext = freezed,Object? attachments = freezed,}) {
  return _then(_Exam(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,examDate: freezed == examDate ? _self.examDate : examDate // ignore: cast_nullable_to_non_nullable
as DateTime?,subtopics: null == subtopics ? _self._subtopics : subtopics // ignore: cast_nullable_to_non_nullable
as List<String>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastStudiedAt: freezed == lastStudiedAt ? _self.lastStudiedAt : lastStudiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,colorIndex: null == colorIndex ? _self.colorIndex : colorIndex // ignore: cast_nullable_to_non_nullable
as int,keyConcepts: freezed == keyConcepts ? _self._keyConcepts : keyConcepts // ignore: cast_nullable_to_non_nullable
as List<TopicConcept>?,topicTerminology: freezed == topicTerminology ? _self._topicTerminology : topicTerminology // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>?,difficultyIndicators: freezed == difficultyIndicators ? _self.difficultyIndicators : difficultyIndicators // ignore: cast_nullable_to_non_nullable
as DifficultyIndicators?,testableTopics: freezed == testableTopics ? _self._testableTopics : testableTopics // ignore: cast_nullable_to_non_nullable
as List<String>?,documentContext: freezed == documentContext ? _self.documentContext : documentContext // ignore: cast_nullable_to_non_nullable
as String?,attachments: freezed == attachments ? _self._attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<ExamAttachment>?,
  ));
}

/// Create a copy of Exam
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DifficultyIndicatorsCopyWith<$Res>? get difficultyIndicators {
    if (_self.difficultyIndicators == null) {
    return null;
  }

  return $DifficultyIndicatorsCopyWith<$Res>(_self.difficultyIndicators!, (value) {
    return _then(_self.copyWith(difficultyIndicators: value));
  });
}
}

// dart format on
