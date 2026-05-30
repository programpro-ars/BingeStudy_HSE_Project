// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'topic_concept.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TopicConcept {

@JsonKey(defaultValue: '') String get name; String? get definition; String get importance;// high, medium, low
 List<String> get relatedTerms;@JsonKey(defaultValue: '') String get parentTopic;
/// Create a copy of TopicConcept
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TopicConceptCopyWith<TopicConcept> get copyWith => _$TopicConceptCopyWithImpl<TopicConcept>(this as TopicConcept, _$identity);

  /// Serializes this TopicConcept to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TopicConcept&&(identical(other.name, name) || other.name == name)&&(identical(other.definition, definition) || other.definition == definition)&&(identical(other.importance, importance) || other.importance == importance)&&const DeepCollectionEquality().equals(other.relatedTerms, relatedTerms)&&(identical(other.parentTopic, parentTopic) || other.parentTopic == parentTopic));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,definition,importance,const DeepCollectionEquality().hash(relatedTerms),parentTopic);

@override
String toString() {
  return 'TopicConcept(name: $name, definition: $definition, importance: $importance, relatedTerms: $relatedTerms, parentTopic: $parentTopic)';
}


}

/// @nodoc
abstract mixin class $TopicConceptCopyWith<$Res>  {
  factory $TopicConceptCopyWith(TopicConcept value, $Res Function(TopicConcept) _then) = _$TopicConceptCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: '') String name, String? definition, String importance, List<String> relatedTerms,@JsonKey(defaultValue: '') String parentTopic
});




}
/// @nodoc
class _$TopicConceptCopyWithImpl<$Res>
    implements $TopicConceptCopyWith<$Res> {
  _$TopicConceptCopyWithImpl(this._self, this._then);

  final TopicConcept _self;
  final $Res Function(TopicConcept) _then;

/// Create a copy of TopicConcept
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? definition = freezed,Object? importance = null,Object? relatedTerms = null,Object? parentTopic = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,definition: freezed == definition ? _self.definition : definition // ignore: cast_nullable_to_non_nullable
as String?,importance: null == importance ? _self.importance : importance // ignore: cast_nullable_to_non_nullable
as String,relatedTerms: null == relatedTerms ? _self.relatedTerms : relatedTerms // ignore: cast_nullable_to_non_nullable
as List<String>,parentTopic: null == parentTopic ? _self.parentTopic : parentTopic // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TopicConcept].
extension TopicConceptPatterns on TopicConcept {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TopicConcept value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TopicConcept() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TopicConcept value)  $default,){
final _that = this;
switch (_that) {
case _TopicConcept():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TopicConcept value)?  $default,){
final _that = this;
switch (_that) {
case _TopicConcept() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String name,  String? definition,  String importance,  List<String> relatedTerms, @JsonKey(defaultValue: '')  String parentTopic)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TopicConcept() when $default != null:
return $default(_that.name,_that.definition,_that.importance,_that.relatedTerms,_that.parentTopic);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String name,  String? definition,  String importance,  List<String> relatedTerms, @JsonKey(defaultValue: '')  String parentTopic)  $default,) {final _that = this;
switch (_that) {
case _TopicConcept():
return $default(_that.name,_that.definition,_that.importance,_that.relatedTerms,_that.parentTopic);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: '')  String name,  String? definition,  String importance,  List<String> relatedTerms, @JsonKey(defaultValue: '')  String parentTopic)?  $default,) {final _that = this;
switch (_that) {
case _TopicConcept() when $default != null:
return $default(_that.name,_that.definition,_that.importance,_that.relatedTerms,_that.parentTopic);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TopicConcept implements TopicConcept {
  const _TopicConcept({@JsonKey(defaultValue: '') required this.name, this.definition, this.importance = 'medium', final  List<String> relatedTerms = const [], @JsonKey(defaultValue: '') required this.parentTopic}): _relatedTerms = relatedTerms;
  factory _TopicConcept.fromJson(Map<String, dynamic> json) => _$TopicConceptFromJson(json);

@override@JsonKey(defaultValue: '') final  String name;
@override final  String? definition;
@override@JsonKey() final  String importance;
// high, medium, low
 final  List<String> _relatedTerms;
// high, medium, low
@override@JsonKey() List<String> get relatedTerms {
  if (_relatedTerms is EqualUnmodifiableListView) return _relatedTerms;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_relatedTerms);
}

@override@JsonKey(defaultValue: '') final  String parentTopic;

/// Create a copy of TopicConcept
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TopicConceptCopyWith<_TopicConcept> get copyWith => __$TopicConceptCopyWithImpl<_TopicConcept>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TopicConceptToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TopicConcept&&(identical(other.name, name) || other.name == name)&&(identical(other.definition, definition) || other.definition == definition)&&(identical(other.importance, importance) || other.importance == importance)&&const DeepCollectionEquality().equals(other._relatedTerms, _relatedTerms)&&(identical(other.parentTopic, parentTopic) || other.parentTopic == parentTopic));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,definition,importance,const DeepCollectionEquality().hash(_relatedTerms),parentTopic);

@override
String toString() {
  return 'TopicConcept(name: $name, definition: $definition, importance: $importance, relatedTerms: $relatedTerms, parentTopic: $parentTopic)';
}


}

/// @nodoc
abstract mixin class _$TopicConceptCopyWith<$Res> implements $TopicConceptCopyWith<$Res> {
  factory _$TopicConceptCopyWith(_TopicConcept value, $Res Function(_TopicConcept) _then) = __$TopicConceptCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: '') String name, String? definition, String importance, List<String> relatedTerms,@JsonKey(defaultValue: '') String parentTopic
});




}
/// @nodoc
class __$TopicConceptCopyWithImpl<$Res>
    implements _$TopicConceptCopyWith<$Res> {
  __$TopicConceptCopyWithImpl(this._self, this._then);

  final _TopicConcept _self;
  final $Res Function(_TopicConcept) _then;

/// Create a copy of TopicConcept
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? definition = freezed,Object? importance = null,Object? relatedTerms = null,Object? parentTopic = null,}) {
  return _then(_TopicConcept(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,definition: freezed == definition ? _self.definition : definition // ignore: cast_nullable_to_non_nullable
as String?,importance: null == importance ? _self.importance : importance // ignore: cast_nullable_to_non_nullable
as String,relatedTerms: null == relatedTerms ? _self._relatedTerms : relatedTerms // ignore: cast_nullable_to_non_nullable
as List<String>,parentTopic: null == parentTopic ? _self.parentTopic : parentTopic // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$DifficultyIndicators {

 int get technicalDepth;// 1-5 scale
 List<String> get prerequisiteKnowledge; List<String> get complexityMarkers;
/// Create a copy of DifficultyIndicators
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DifficultyIndicatorsCopyWith<DifficultyIndicators> get copyWith => _$DifficultyIndicatorsCopyWithImpl<DifficultyIndicators>(this as DifficultyIndicators, _$identity);

  /// Serializes this DifficultyIndicators to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DifficultyIndicators&&(identical(other.technicalDepth, technicalDepth) || other.technicalDepth == technicalDepth)&&const DeepCollectionEquality().equals(other.prerequisiteKnowledge, prerequisiteKnowledge)&&const DeepCollectionEquality().equals(other.complexityMarkers, complexityMarkers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,technicalDepth,const DeepCollectionEquality().hash(prerequisiteKnowledge),const DeepCollectionEquality().hash(complexityMarkers));

@override
String toString() {
  return 'DifficultyIndicators(technicalDepth: $technicalDepth, prerequisiteKnowledge: $prerequisiteKnowledge, complexityMarkers: $complexityMarkers)';
}


}

/// @nodoc
abstract mixin class $DifficultyIndicatorsCopyWith<$Res>  {
  factory $DifficultyIndicatorsCopyWith(DifficultyIndicators value, $Res Function(DifficultyIndicators) _then) = _$DifficultyIndicatorsCopyWithImpl;
@useResult
$Res call({
 int technicalDepth, List<String> prerequisiteKnowledge, List<String> complexityMarkers
});




}
/// @nodoc
class _$DifficultyIndicatorsCopyWithImpl<$Res>
    implements $DifficultyIndicatorsCopyWith<$Res> {
  _$DifficultyIndicatorsCopyWithImpl(this._self, this._then);

  final DifficultyIndicators _self;
  final $Res Function(DifficultyIndicators) _then;

/// Create a copy of DifficultyIndicators
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? technicalDepth = null,Object? prerequisiteKnowledge = null,Object? complexityMarkers = null,}) {
  return _then(_self.copyWith(
technicalDepth: null == technicalDepth ? _self.technicalDepth : technicalDepth // ignore: cast_nullable_to_non_nullable
as int,prerequisiteKnowledge: null == prerequisiteKnowledge ? _self.prerequisiteKnowledge : prerequisiteKnowledge // ignore: cast_nullable_to_non_nullable
as List<String>,complexityMarkers: null == complexityMarkers ? _self.complexityMarkers : complexityMarkers // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [DifficultyIndicators].
extension DifficultyIndicatorsPatterns on DifficultyIndicators {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DifficultyIndicators value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DifficultyIndicators() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DifficultyIndicators value)  $default,){
final _that = this;
switch (_that) {
case _DifficultyIndicators():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DifficultyIndicators value)?  $default,){
final _that = this;
switch (_that) {
case _DifficultyIndicators() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int technicalDepth,  List<String> prerequisiteKnowledge,  List<String> complexityMarkers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DifficultyIndicators() when $default != null:
return $default(_that.technicalDepth,_that.prerequisiteKnowledge,_that.complexityMarkers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int technicalDepth,  List<String> prerequisiteKnowledge,  List<String> complexityMarkers)  $default,) {final _that = this;
switch (_that) {
case _DifficultyIndicators():
return $default(_that.technicalDepth,_that.prerequisiteKnowledge,_that.complexityMarkers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int technicalDepth,  List<String> prerequisiteKnowledge,  List<String> complexityMarkers)?  $default,) {final _that = this;
switch (_that) {
case _DifficultyIndicators() when $default != null:
return $default(_that.technicalDepth,_that.prerequisiteKnowledge,_that.complexityMarkers);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DifficultyIndicators extends DifficultyIndicators {
  const _DifficultyIndicators({this.technicalDepth = 3, final  List<String> prerequisiteKnowledge = const [], final  List<String> complexityMarkers = const []}): _prerequisiteKnowledge = prerequisiteKnowledge,_complexityMarkers = complexityMarkers,super._();
  factory _DifficultyIndicators.fromJson(Map<String, dynamic> json) => _$DifficultyIndicatorsFromJson(json);

@override@JsonKey() final  int technicalDepth;
// 1-5 scale
 final  List<String> _prerequisiteKnowledge;
// 1-5 scale
@override@JsonKey() List<String> get prerequisiteKnowledge {
  if (_prerequisiteKnowledge is EqualUnmodifiableListView) return _prerequisiteKnowledge;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_prerequisiteKnowledge);
}

 final  List<String> _complexityMarkers;
@override@JsonKey() List<String> get complexityMarkers {
  if (_complexityMarkers is EqualUnmodifiableListView) return _complexityMarkers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_complexityMarkers);
}


/// Create a copy of DifficultyIndicators
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DifficultyIndicatorsCopyWith<_DifficultyIndicators> get copyWith => __$DifficultyIndicatorsCopyWithImpl<_DifficultyIndicators>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DifficultyIndicatorsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DifficultyIndicators&&(identical(other.technicalDepth, technicalDepth) || other.technicalDepth == technicalDepth)&&const DeepCollectionEquality().equals(other._prerequisiteKnowledge, _prerequisiteKnowledge)&&const DeepCollectionEquality().equals(other._complexityMarkers, _complexityMarkers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,technicalDepth,const DeepCollectionEquality().hash(_prerequisiteKnowledge),const DeepCollectionEquality().hash(_complexityMarkers));

@override
String toString() {
  return 'DifficultyIndicators(technicalDepth: $technicalDepth, prerequisiteKnowledge: $prerequisiteKnowledge, complexityMarkers: $complexityMarkers)';
}


}

/// @nodoc
abstract mixin class _$DifficultyIndicatorsCopyWith<$Res> implements $DifficultyIndicatorsCopyWith<$Res> {
  factory _$DifficultyIndicatorsCopyWith(_DifficultyIndicators value, $Res Function(_DifficultyIndicators) _then) = __$DifficultyIndicatorsCopyWithImpl;
@override @useResult
$Res call({
 int technicalDepth, List<String> prerequisiteKnowledge, List<String> complexityMarkers
});




}
/// @nodoc
class __$DifficultyIndicatorsCopyWithImpl<$Res>
    implements _$DifficultyIndicatorsCopyWith<$Res> {
  __$DifficultyIndicatorsCopyWithImpl(this._self, this._then);

  final _DifficultyIndicators _self;
  final $Res Function(_DifficultyIndicators) _then;

/// Create a copy of DifficultyIndicators
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? technicalDepth = null,Object? prerequisiteKnowledge = null,Object? complexityMarkers = null,}) {
  return _then(_DifficultyIndicators(
technicalDepth: null == technicalDepth ? _self.technicalDepth : technicalDepth // ignore: cast_nullable_to_non_nullable
as int,prerequisiteKnowledge: null == prerequisiteKnowledge ? _self._prerequisiteKnowledge : prerequisiteKnowledge // ignore: cast_nullable_to_non_nullable
as List<String>,complexityMarkers: null == complexityMarkers ? _self._complexityMarkers : complexityMarkers // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
