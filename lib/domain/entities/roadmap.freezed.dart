// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'roadmap.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Roadmap {

 String get id; String get name; String get description; String get category; String get iconEmoji; String? get iconImage; List<RoadmapSection> get sections; int get estimatedHours; String get difficulty; List<String> get tags; int get manifestSectionCount; int get manifestSubtopicCount;
/// Create a copy of Roadmap
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoadmapCopyWith<Roadmap> get copyWith => _$RoadmapCopyWithImpl<Roadmap>(this as Roadmap, _$identity);





@override
String toString() {
  return 'Roadmap(id: $id, name: $name, description: $description, category: $category, iconEmoji: $iconEmoji, iconImage: $iconImage, sections: $sections, estimatedHours: $estimatedHours, difficulty: $difficulty, tags: $tags, manifestSectionCount: $manifestSectionCount, manifestSubtopicCount: $manifestSubtopicCount)';
}


}

/// @nodoc
abstract mixin class $RoadmapCopyWith<$Res>  {
  factory $RoadmapCopyWith(Roadmap value, $Res Function(Roadmap) _then) = _$RoadmapCopyWithImpl;
@useResult
$Res call({
 String id, String name, String description, String category, String iconEmoji, String? iconImage, List<RoadmapSection> sections, int estimatedHours, String difficulty, List<String> tags, int manifestSectionCount, int manifestSubtopicCount
});




}
/// @nodoc
class _$RoadmapCopyWithImpl<$Res>
    implements $RoadmapCopyWith<$Res> {
  _$RoadmapCopyWithImpl(this._self, this._then);

  final Roadmap _self;
  final $Res Function(Roadmap) _then;

/// Create a copy of Roadmap
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = null,Object? category = null,Object? iconEmoji = null,Object? iconImage = freezed,Object? sections = null,Object? estimatedHours = null,Object? difficulty = null,Object? tags = null,Object? manifestSectionCount = null,Object? manifestSubtopicCount = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,iconEmoji: null == iconEmoji ? _self.iconEmoji : iconEmoji // ignore: cast_nullable_to_non_nullable
as String,iconImage: freezed == iconImage ? _self.iconImage : iconImage // ignore: cast_nullable_to_non_nullable
as String?,sections: null == sections ? _self.sections : sections // ignore: cast_nullable_to_non_nullable
as List<RoadmapSection>,estimatedHours: null == estimatedHours ? _self.estimatedHours : estimatedHours // ignore: cast_nullable_to_non_nullable
as int,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,manifestSectionCount: null == manifestSectionCount ? _self.manifestSectionCount : manifestSectionCount // ignore: cast_nullable_to_non_nullable
as int,manifestSubtopicCount: null == manifestSubtopicCount ? _self.manifestSubtopicCount : manifestSubtopicCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Roadmap].
extension RoadmapPatterns on Roadmap {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Roadmap value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Roadmap() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Roadmap value)  $default,){
final _that = this;
switch (_that) {
case _Roadmap():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Roadmap value)?  $default,){
final _that = this;
switch (_that) {
case _Roadmap() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String description,  String category,  String iconEmoji,  String? iconImage,  List<RoadmapSection> sections,  int estimatedHours,  String difficulty,  List<String> tags,  int manifestSectionCount,  int manifestSubtopicCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Roadmap() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.category,_that.iconEmoji,_that.iconImage,_that.sections,_that.estimatedHours,_that.difficulty,_that.tags,_that.manifestSectionCount,_that.manifestSubtopicCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String description,  String category,  String iconEmoji,  String? iconImage,  List<RoadmapSection> sections,  int estimatedHours,  String difficulty,  List<String> tags,  int manifestSectionCount,  int manifestSubtopicCount)  $default,) {final _that = this;
switch (_that) {
case _Roadmap():
return $default(_that.id,_that.name,_that.description,_that.category,_that.iconEmoji,_that.iconImage,_that.sections,_that.estimatedHours,_that.difficulty,_that.tags,_that.manifestSectionCount,_that.manifestSubtopicCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String description,  String category,  String iconEmoji,  String? iconImage,  List<RoadmapSection> sections,  int estimatedHours,  String difficulty,  List<String> tags,  int manifestSectionCount,  int manifestSubtopicCount)?  $default,) {final _that = this;
switch (_that) {
case _Roadmap() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.category,_that.iconEmoji,_that.iconImage,_that.sections,_that.estimatedHours,_that.difficulty,_that.tags,_that.manifestSectionCount,_that.manifestSubtopicCount);case _:
  return null;

}
}

}

/// @nodoc


class _Roadmap extends Roadmap {
  const _Roadmap({required this.id, required this.name, required this.description, required this.category, required this.iconEmoji, this.iconImage, required final  List<RoadmapSection> sections, required this.estimatedHours, required this.difficulty, final  List<String> tags = const [], this.manifestSectionCount = 0, this.manifestSubtopicCount = 0}): _sections = sections,_tags = tags,super._();
  

@override final  String id;
@override final  String name;
@override final  String description;
@override final  String category;
@override final  String iconEmoji;
@override final  String? iconImage;
 final  List<RoadmapSection> _sections;
@override List<RoadmapSection> get sections {
  if (_sections is EqualUnmodifiableListView) return _sections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sections);
}

@override final  int estimatedHours;
@override final  String difficulty;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey() final  int manifestSectionCount;
@override@JsonKey() final  int manifestSubtopicCount;

/// Create a copy of Roadmap
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoadmapCopyWith<_Roadmap> get copyWith => __$RoadmapCopyWithImpl<_Roadmap>(this, _$identity);





@override
String toString() {
  return 'Roadmap(id: $id, name: $name, description: $description, category: $category, iconEmoji: $iconEmoji, iconImage: $iconImage, sections: $sections, estimatedHours: $estimatedHours, difficulty: $difficulty, tags: $tags, manifestSectionCount: $manifestSectionCount, manifestSubtopicCount: $manifestSubtopicCount)';
}


}

/// @nodoc
abstract mixin class _$RoadmapCopyWith<$Res> implements $RoadmapCopyWith<$Res> {
  factory _$RoadmapCopyWith(_Roadmap value, $Res Function(_Roadmap) _then) = __$RoadmapCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String description, String category, String iconEmoji, String? iconImage, List<RoadmapSection> sections, int estimatedHours, String difficulty, List<String> tags, int manifestSectionCount, int manifestSubtopicCount
});




}
/// @nodoc
class __$RoadmapCopyWithImpl<$Res>
    implements _$RoadmapCopyWith<$Res> {
  __$RoadmapCopyWithImpl(this._self, this._then);

  final _Roadmap _self;
  final $Res Function(_Roadmap) _then;

/// Create a copy of Roadmap
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = null,Object? category = null,Object? iconEmoji = null,Object? iconImage = freezed,Object? sections = null,Object? estimatedHours = null,Object? difficulty = null,Object? tags = null,Object? manifestSectionCount = null,Object? manifestSubtopicCount = null,}) {
  return _then(_Roadmap(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,iconEmoji: null == iconEmoji ? _self.iconEmoji : iconEmoji // ignore: cast_nullable_to_non_nullable
as String,iconImage: freezed == iconImage ? _self.iconImage : iconImage // ignore: cast_nullable_to_non_nullable
as String?,sections: null == sections ? _self._sections : sections // ignore: cast_nullable_to_non_nullable
as List<RoadmapSection>,estimatedHours: null == estimatedHours ? _self.estimatedHours : estimatedHours // ignore: cast_nullable_to_non_nullable
as int,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,manifestSectionCount: null == manifestSectionCount ? _self.manifestSectionCount : manifestSectionCount // ignore: cast_nullable_to_non_nullable
as int,manifestSubtopicCount: null == manifestSubtopicCount ? _self.manifestSubtopicCount : manifestSubtopicCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$RoadmapSection {

 String get id; String get name; String get description; int get orderIndex; List<RoadmapSubtopic> get subtopics;
/// Create a copy of RoadmapSection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoadmapSectionCopyWith<RoadmapSection> get copyWith => _$RoadmapSectionCopyWithImpl<RoadmapSection>(this as RoadmapSection, _$identity);





@override
String toString() {
  return 'RoadmapSection(id: $id, name: $name, description: $description, orderIndex: $orderIndex, subtopics: $subtopics)';
}


}

/// @nodoc
abstract mixin class $RoadmapSectionCopyWith<$Res>  {
  factory $RoadmapSectionCopyWith(RoadmapSection value, $Res Function(RoadmapSection) _then) = _$RoadmapSectionCopyWithImpl;
@useResult
$Res call({
 String id, String name, String description, int orderIndex, List<RoadmapSubtopic> subtopics
});




}
/// @nodoc
class _$RoadmapSectionCopyWithImpl<$Res>
    implements $RoadmapSectionCopyWith<$Res> {
  _$RoadmapSectionCopyWithImpl(this._self, this._then);

  final RoadmapSection _self;
  final $Res Function(RoadmapSection) _then;

/// Create a copy of RoadmapSection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = null,Object? orderIndex = null,Object? subtopics = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,orderIndex: null == orderIndex ? _self.orderIndex : orderIndex // ignore: cast_nullable_to_non_nullable
as int,subtopics: null == subtopics ? _self.subtopics : subtopics // ignore: cast_nullable_to_non_nullable
as List<RoadmapSubtopic>,
  ));
}

}


/// Adds pattern-matching-related methods to [RoadmapSection].
extension RoadmapSectionPatterns on RoadmapSection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoadmapSection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoadmapSection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoadmapSection value)  $default,){
final _that = this;
switch (_that) {
case _RoadmapSection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoadmapSection value)?  $default,){
final _that = this;
switch (_that) {
case _RoadmapSection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String description,  int orderIndex,  List<RoadmapSubtopic> subtopics)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoadmapSection() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.orderIndex,_that.subtopics);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String description,  int orderIndex,  List<RoadmapSubtopic> subtopics)  $default,) {final _that = this;
switch (_that) {
case _RoadmapSection():
return $default(_that.id,_that.name,_that.description,_that.orderIndex,_that.subtopics);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String description,  int orderIndex,  List<RoadmapSubtopic> subtopics)?  $default,) {final _that = this;
switch (_that) {
case _RoadmapSection() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.orderIndex,_that.subtopics);case _:
  return null;

}
}

}

/// @nodoc


class _RoadmapSection extends RoadmapSection {
  const _RoadmapSection({required this.id, required this.name, required this.description, required this.orderIndex, required final  List<RoadmapSubtopic> subtopics}): _subtopics = subtopics,super._();
  

@override final  String id;
@override final  String name;
@override final  String description;
@override final  int orderIndex;
 final  List<RoadmapSubtopic> _subtopics;
@override List<RoadmapSubtopic> get subtopics {
  if (_subtopics is EqualUnmodifiableListView) return _subtopics;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_subtopics);
}


/// Create a copy of RoadmapSection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoadmapSectionCopyWith<_RoadmapSection> get copyWith => __$RoadmapSectionCopyWithImpl<_RoadmapSection>(this, _$identity);





@override
String toString() {
  return 'RoadmapSection(id: $id, name: $name, description: $description, orderIndex: $orderIndex, subtopics: $subtopics)';
}


}

/// @nodoc
abstract mixin class _$RoadmapSectionCopyWith<$Res> implements $RoadmapSectionCopyWith<$Res> {
  factory _$RoadmapSectionCopyWith(_RoadmapSection value, $Res Function(_RoadmapSection) _then) = __$RoadmapSectionCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String description, int orderIndex, List<RoadmapSubtopic> subtopics
});




}
/// @nodoc
class __$RoadmapSectionCopyWithImpl<$Res>
    implements _$RoadmapSectionCopyWith<$Res> {
  __$RoadmapSectionCopyWithImpl(this._self, this._then);

  final _RoadmapSection _self;
  final $Res Function(_RoadmapSection) _then;

/// Create a copy of RoadmapSection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = null,Object? orderIndex = null,Object? subtopics = null,}) {
  return _then(_RoadmapSection(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,orderIndex: null == orderIndex ? _self.orderIndex : orderIndex // ignore: cast_nullable_to_non_nullable
as int,subtopics: null == subtopics ? _self._subtopics : subtopics // ignore: cast_nullable_to_non_nullable
as List<RoadmapSubtopic>,
  ));
}


}

/// @nodoc
mixin _$RoadmapSubtopic {

 String get id; String get name; String get description; int get orderIndex; List<String> get keyConcepts; int get estimatedMinutes;
/// Create a copy of RoadmapSubtopic
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoadmapSubtopicCopyWith<RoadmapSubtopic> get copyWith => _$RoadmapSubtopicCopyWithImpl<RoadmapSubtopic>(this as RoadmapSubtopic, _$identity);





@override
String toString() {
  return 'RoadmapSubtopic(id: $id, name: $name, description: $description, orderIndex: $orderIndex, keyConcepts: $keyConcepts, estimatedMinutes: $estimatedMinutes)';
}


}

/// @nodoc
abstract mixin class $RoadmapSubtopicCopyWith<$Res>  {
  factory $RoadmapSubtopicCopyWith(RoadmapSubtopic value, $Res Function(RoadmapSubtopic) _then) = _$RoadmapSubtopicCopyWithImpl;
@useResult
$Res call({
 String id, String name, String description, int orderIndex, List<String> keyConcepts, int estimatedMinutes
});




}
/// @nodoc
class _$RoadmapSubtopicCopyWithImpl<$Res>
    implements $RoadmapSubtopicCopyWith<$Res> {
  _$RoadmapSubtopicCopyWithImpl(this._self, this._then);

  final RoadmapSubtopic _self;
  final $Res Function(RoadmapSubtopic) _then;

/// Create a copy of RoadmapSubtopic
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = null,Object? orderIndex = null,Object? keyConcepts = null,Object? estimatedMinutes = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,orderIndex: null == orderIndex ? _self.orderIndex : orderIndex // ignore: cast_nullable_to_non_nullable
as int,keyConcepts: null == keyConcepts ? _self.keyConcepts : keyConcepts // ignore: cast_nullable_to_non_nullable
as List<String>,estimatedMinutes: null == estimatedMinutes ? _self.estimatedMinutes : estimatedMinutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RoadmapSubtopic].
extension RoadmapSubtopicPatterns on RoadmapSubtopic {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoadmapSubtopic value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoadmapSubtopic() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoadmapSubtopic value)  $default,){
final _that = this;
switch (_that) {
case _RoadmapSubtopic():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoadmapSubtopic value)?  $default,){
final _that = this;
switch (_that) {
case _RoadmapSubtopic() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String description,  int orderIndex,  List<String> keyConcepts,  int estimatedMinutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoadmapSubtopic() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.orderIndex,_that.keyConcepts,_that.estimatedMinutes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String description,  int orderIndex,  List<String> keyConcepts,  int estimatedMinutes)  $default,) {final _that = this;
switch (_that) {
case _RoadmapSubtopic():
return $default(_that.id,_that.name,_that.description,_that.orderIndex,_that.keyConcepts,_that.estimatedMinutes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String description,  int orderIndex,  List<String> keyConcepts,  int estimatedMinutes)?  $default,) {final _that = this;
switch (_that) {
case _RoadmapSubtopic() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.orderIndex,_that.keyConcepts,_that.estimatedMinutes);case _:
  return null;

}
}

}

/// @nodoc


class _RoadmapSubtopic extends RoadmapSubtopic {
  const _RoadmapSubtopic({required this.id, required this.name, required this.description, required this.orderIndex, final  List<String> keyConcepts = const [], this.estimatedMinutes = 15}): _keyConcepts = keyConcepts,super._();
  

@override final  String id;
@override final  String name;
@override final  String description;
@override final  int orderIndex;
 final  List<String> _keyConcepts;
@override@JsonKey() List<String> get keyConcepts {
  if (_keyConcepts is EqualUnmodifiableListView) return _keyConcepts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_keyConcepts);
}

@override@JsonKey() final  int estimatedMinutes;

/// Create a copy of RoadmapSubtopic
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoadmapSubtopicCopyWith<_RoadmapSubtopic> get copyWith => __$RoadmapSubtopicCopyWithImpl<_RoadmapSubtopic>(this, _$identity);





@override
String toString() {
  return 'RoadmapSubtopic(id: $id, name: $name, description: $description, orderIndex: $orderIndex, keyConcepts: $keyConcepts, estimatedMinutes: $estimatedMinutes)';
}


}

/// @nodoc
abstract mixin class _$RoadmapSubtopicCopyWith<$Res> implements $RoadmapSubtopicCopyWith<$Res> {
  factory _$RoadmapSubtopicCopyWith(_RoadmapSubtopic value, $Res Function(_RoadmapSubtopic) _then) = __$RoadmapSubtopicCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String description, int orderIndex, List<String> keyConcepts, int estimatedMinutes
});




}
/// @nodoc
class __$RoadmapSubtopicCopyWithImpl<$Res>
    implements _$RoadmapSubtopicCopyWith<$Res> {
  __$RoadmapSubtopicCopyWithImpl(this._self, this._then);

  final _RoadmapSubtopic _self;
  final $Res Function(_RoadmapSubtopic) _then;

/// Create a copy of RoadmapSubtopic
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = null,Object? orderIndex = null,Object? keyConcepts = null,Object? estimatedMinutes = null,}) {
  return _then(_RoadmapSubtopic(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,orderIndex: null == orderIndex ? _self.orderIndex : orderIndex // ignore: cast_nullable_to_non_nullable
as int,keyConcepts: null == keyConcepts ? _self._keyConcepts : keyConcepts // ignore: cast_nullable_to_non_nullable
as List<String>,estimatedMinutes: null == estimatedMinutes ? _self.estimatedMinutes : estimatedMinutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$RoadmapStudyContext {

 String get roadmapId; String get sectionId; String get subtopicId; String get subtopicName; String get category; List<String> get keyConcepts; String get subtopicDescription; String get sectionName;
/// Create a copy of RoadmapStudyContext
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoadmapStudyContextCopyWith<RoadmapStudyContext> get copyWith => _$RoadmapStudyContextCopyWithImpl<RoadmapStudyContext>(this as RoadmapStudyContext, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoadmapStudyContext&&(identical(other.roadmapId, roadmapId) || other.roadmapId == roadmapId)&&(identical(other.sectionId, sectionId) || other.sectionId == sectionId)&&(identical(other.subtopicId, subtopicId) || other.subtopicId == subtopicId)&&(identical(other.subtopicName, subtopicName) || other.subtopicName == subtopicName)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other.keyConcepts, keyConcepts)&&(identical(other.subtopicDescription, subtopicDescription) || other.subtopicDescription == subtopicDescription)&&(identical(other.sectionName, sectionName) || other.sectionName == sectionName));
}


@override
int get hashCode => Object.hash(runtimeType,roadmapId,sectionId,subtopicId,subtopicName,category,const DeepCollectionEquality().hash(keyConcepts),subtopicDescription,sectionName);

@override
String toString() {
  return 'RoadmapStudyContext(roadmapId: $roadmapId, sectionId: $sectionId, subtopicId: $subtopicId, subtopicName: $subtopicName, category: $category, keyConcepts: $keyConcepts, subtopicDescription: $subtopicDescription, sectionName: $sectionName)';
}


}

/// @nodoc
abstract mixin class $RoadmapStudyContextCopyWith<$Res>  {
  factory $RoadmapStudyContextCopyWith(RoadmapStudyContext value, $Res Function(RoadmapStudyContext) _then) = _$RoadmapStudyContextCopyWithImpl;
@useResult
$Res call({
 String roadmapId, String sectionId, String subtopicId, String subtopicName, String category, List<String> keyConcepts, String subtopicDescription, String sectionName
});




}
/// @nodoc
class _$RoadmapStudyContextCopyWithImpl<$Res>
    implements $RoadmapStudyContextCopyWith<$Res> {
  _$RoadmapStudyContextCopyWithImpl(this._self, this._then);

  final RoadmapStudyContext _self;
  final $Res Function(RoadmapStudyContext) _then;

/// Create a copy of RoadmapStudyContext
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roadmapId = null,Object? sectionId = null,Object? subtopicId = null,Object? subtopicName = null,Object? category = null,Object? keyConcepts = null,Object? subtopicDescription = null,Object? sectionName = null,}) {
  return _then(_self.copyWith(
roadmapId: null == roadmapId ? _self.roadmapId : roadmapId // ignore: cast_nullable_to_non_nullable
as String,sectionId: null == sectionId ? _self.sectionId : sectionId // ignore: cast_nullable_to_non_nullable
as String,subtopicId: null == subtopicId ? _self.subtopicId : subtopicId // ignore: cast_nullable_to_non_nullable
as String,subtopicName: null == subtopicName ? _self.subtopicName : subtopicName // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,keyConcepts: null == keyConcepts ? _self.keyConcepts : keyConcepts // ignore: cast_nullable_to_non_nullable
as List<String>,subtopicDescription: null == subtopicDescription ? _self.subtopicDescription : subtopicDescription // ignore: cast_nullable_to_non_nullable
as String,sectionName: null == sectionName ? _self.sectionName : sectionName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RoadmapStudyContext].
extension RoadmapStudyContextPatterns on RoadmapStudyContext {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoadmapStudyContext value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoadmapStudyContext() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoadmapStudyContext value)  $default,){
final _that = this;
switch (_that) {
case _RoadmapStudyContext():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoadmapStudyContext value)?  $default,){
final _that = this;
switch (_that) {
case _RoadmapStudyContext() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String roadmapId,  String sectionId,  String subtopicId,  String subtopicName,  String category,  List<String> keyConcepts,  String subtopicDescription,  String sectionName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoadmapStudyContext() when $default != null:
return $default(_that.roadmapId,_that.sectionId,_that.subtopicId,_that.subtopicName,_that.category,_that.keyConcepts,_that.subtopicDescription,_that.sectionName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String roadmapId,  String sectionId,  String subtopicId,  String subtopicName,  String category,  List<String> keyConcepts,  String subtopicDescription,  String sectionName)  $default,) {final _that = this;
switch (_that) {
case _RoadmapStudyContext():
return $default(_that.roadmapId,_that.sectionId,_that.subtopicId,_that.subtopicName,_that.category,_that.keyConcepts,_that.subtopicDescription,_that.sectionName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String roadmapId,  String sectionId,  String subtopicId,  String subtopicName,  String category,  List<String> keyConcepts,  String subtopicDescription,  String sectionName)?  $default,) {final _that = this;
switch (_that) {
case _RoadmapStudyContext() when $default != null:
return $default(_that.roadmapId,_that.sectionId,_that.subtopicId,_that.subtopicName,_that.category,_that.keyConcepts,_that.subtopicDescription,_that.sectionName);case _:
  return null;

}
}

}

/// @nodoc


class _RoadmapStudyContext implements RoadmapStudyContext {
  const _RoadmapStudyContext({required this.roadmapId, required this.sectionId, required this.subtopicId, required this.subtopicName, required this.category, final  List<String> keyConcepts = const [], this.subtopicDescription = '', this.sectionName = ''}): _keyConcepts = keyConcepts;
  

@override final  String roadmapId;
@override final  String sectionId;
@override final  String subtopicId;
@override final  String subtopicName;
@override final  String category;
 final  List<String> _keyConcepts;
@override@JsonKey() List<String> get keyConcepts {
  if (_keyConcepts is EqualUnmodifiableListView) return _keyConcepts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_keyConcepts);
}

@override@JsonKey() final  String subtopicDescription;
@override@JsonKey() final  String sectionName;

/// Create a copy of RoadmapStudyContext
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoadmapStudyContextCopyWith<_RoadmapStudyContext> get copyWith => __$RoadmapStudyContextCopyWithImpl<_RoadmapStudyContext>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoadmapStudyContext&&(identical(other.roadmapId, roadmapId) || other.roadmapId == roadmapId)&&(identical(other.sectionId, sectionId) || other.sectionId == sectionId)&&(identical(other.subtopicId, subtopicId) || other.subtopicId == subtopicId)&&(identical(other.subtopicName, subtopicName) || other.subtopicName == subtopicName)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other._keyConcepts, _keyConcepts)&&(identical(other.subtopicDescription, subtopicDescription) || other.subtopicDescription == subtopicDescription)&&(identical(other.sectionName, sectionName) || other.sectionName == sectionName));
}


@override
int get hashCode => Object.hash(runtimeType,roadmapId,sectionId,subtopicId,subtopicName,category,const DeepCollectionEquality().hash(_keyConcepts),subtopicDescription,sectionName);

@override
String toString() {
  return 'RoadmapStudyContext(roadmapId: $roadmapId, sectionId: $sectionId, subtopicId: $subtopicId, subtopicName: $subtopicName, category: $category, keyConcepts: $keyConcepts, subtopicDescription: $subtopicDescription, sectionName: $sectionName)';
}


}

/// @nodoc
abstract mixin class _$RoadmapStudyContextCopyWith<$Res> implements $RoadmapStudyContextCopyWith<$Res> {
  factory _$RoadmapStudyContextCopyWith(_RoadmapStudyContext value, $Res Function(_RoadmapStudyContext) _then) = __$RoadmapStudyContextCopyWithImpl;
@override @useResult
$Res call({
 String roadmapId, String sectionId, String subtopicId, String subtopicName, String category, List<String> keyConcepts, String subtopicDescription, String sectionName
});




}
/// @nodoc
class __$RoadmapStudyContextCopyWithImpl<$Res>
    implements _$RoadmapStudyContextCopyWith<$Res> {
  __$RoadmapStudyContextCopyWithImpl(this._self, this._then);

  final _RoadmapStudyContext _self;
  final $Res Function(_RoadmapStudyContext) _then;

/// Create a copy of RoadmapStudyContext
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? roadmapId = null,Object? sectionId = null,Object? subtopicId = null,Object? subtopicName = null,Object? category = null,Object? keyConcepts = null,Object? subtopicDescription = null,Object? sectionName = null,}) {
  return _then(_RoadmapStudyContext(
roadmapId: null == roadmapId ? _self.roadmapId : roadmapId // ignore: cast_nullable_to_non_nullable
as String,sectionId: null == sectionId ? _self.sectionId : sectionId // ignore: cast_nullable_to_non_nullable
as String,subtopicId: null == subtopicId ? _self.subtopicId : subtopicId // ignore: cast_nullable_to_non_nullable
as String,subtopicName: null == subtopicName ? _self.subtopicName : subtopicName // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,keyConcepts: null == keyConcepts ? _self._keyConcepts : keyConcepts // ignore: cast_nullable_to_non_nullable
as List<String>,subtopicDescription: null == subtopicDescription ? _self.subtopicDescription : subtopicDescription // ignore: cast_nullable_to_non_nullable
as String,sectionName: null == sectionName ? _self.sectionName : sectionName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$RoadmapManifestEntry {

 String get id; String get name; String get description; String get category; String get iconEmoji; String? get iconImage; int get estimatedHours; String get difficulty; List<String> get tags; int get sectionCount; int get subtopicCount;
/// Create a copy of RoadmapManifestEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoadmapManifestEntryCopyWith<RoadmapManifestEntry> get copyWith => _$RoadmapManifestEntryCopyWithImpl<RoadmapManifestEntry>(this as RoadmapManifestEntry, _$identity);





@override
String toString() {
  return 'RoadmapManifestEntry(id: $id, name: $name, description: $description, category: $category, iconEmoji: $iconEmoji, iconImage: $iconImage, estimatedHours: $estimatedHours, difficulty: $difficulty, tags: $tags, sectionCount: $sectionCount, subtopicCount: $subtopicCount)';
}


}

/// @nodoc
abstract mixin class $RoadmapManifestEntryCopyWith<$Res>  {
  factory $RoadmapManifestEntryCopyWith(RoadmapManifestEntry value, $Res Function(RoadmapManifestEntry) _then) = _$RoadmapManifestEntryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String description, String category, String iconEmoji, String? iconImage, int estimatedHours, String difficulty, List<String> tags, int sectionCount, int subtopicCount
});




}
/// @nodoc
class _$RoadmapManifestEntryCopyWithImpl<$Res>
    implements $RoadmapManifestEntryCopyWith<$Res> {
  _$RoadmapManifestEntryCopyWithImpl(this._self, this._then);

  final RoadmapManifestEntry _self;
  final $Res Function(RoadmapManifestEntry) _then;

/// Create a copy of RoadmapManifestEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = null,Object? category = null,Object? iconEmoji = null,Object? iconImage = freezed,Object? estimatedHours = null,Object? difficulty = null,Object? tags = null,Object? sectionCount = null,Object? subtopicCount = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,iconEmoji: null == iconEmoji ? _self.iconEmoji : iconEmoji // ignore: cast_nullable_to_non_nullable
as String,iconImage: freezed == iconImage ? _self.iconImage : iconImage // ignore: cast_nullable_to_non_nullable
as String?,estimatedHours: null == estimatedHours ? _self.estimatedHours : estimatedHours // ignore: cast_nullable_to_non_nullable
as int,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,sectionCount: null == sectionCount ? _self.sectionCount : sectionCount // ignore: cast_nullable_to_non_nullable
as int,subtopicCount: null == subtopicCount ? _self.subtopicCount : subtopicCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RoadmapManifestEntry].
extension RoadmapManifestEntryPatterns on RoadmapManifestEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoadmapManifestEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoadmapManifestEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoadmapManifestEntry value)  $default,){
final _that = this;
switch (_that) {
case _RoadmapManifestEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoadmapManifestEntry value)?  $default,){
final _that = this;
switch (_that) {
case _RoadmapManifestEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String description,  String category,  String iconEmoji,  String? iconImage,  int estimatedHours,  String difficulty,  List<String> tags,  int sectionCount,  int subtopicCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoadmapManifestEntry() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.category,_that.iconEmoji,_that.iconImage,_that.estimatedHours,_that.difficulty,_that.tags,_that.sectionCount,_that.subtopicCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String description,  String category,  String iconEmoji,  String? iconImage,  int estimatedHours,  String difficulty,  List<String> tags,  int sectionCount,  int subtopicCount)  $default,) {final _that = this;
switch (_that) {
case _RoadmapManifestEntry():
return $default(_that.id,_that.name,_that.description,_that.category,_that.iconEmoji,_that.iconImage,_that.estimatedHours,_that.difficulty,_that.tags,_that.sectionCount,_that.subtopicCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String description,  String category,  String iconEmoji,  String? iconImage,  int estimatedHours,  String difficulty,  List<String> tags,  int sectionCount,  int subtopicCount)?  $default,) {final _that = this;
switch (_that) {
case _RoadmapManifestEntry() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.category,_that.iconEmoji,_that.iconImage,_that.estimatedHours,_that.difficulty,_that.tags,_that.sectionCount,_that.subtopicCount);case _:
  return null;

}
}

}

/// @nodoc


class _RoadmapManifestEntry extends RoadmapManifestEntry {
  const _RoadmapManifestEntry({required this.id, required this.name, required this.description, required this.category, required this.iconEmoji, this.iconImage, required this.estimatedHours, required this.difficulty, required final  List<String> tags, required this.sectionCount, required this.subtopicCount}): _tags = tags,super._();
  

@override final  String id;
@override final  String name;
@override final  String description;
@override final  String category;
@override final  String iconEmoji;
@override final  String? iconImage;
@override final  int estimatedHours;
@override final  String difficulty;
 final  List<String> _tags;
@override List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override final  int sectionCount;
@override final  int subtopicCount;

/// Create a copy of RoadmapManifestEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoadmapManifestEntryCopyWith<_RoadmapManifestEntry> get copyWith => __$RoadmapManifestEntryCopyWithImpl<_RoadmapManifestEntry>(this, _$identity);





@override
String toString() {
  return 'RoadmapManifestEntry(id: $id, name: $name, description: $description, category: $category, iconEmoji: $iconEmoji, iconImage: $iconImage, estimatedHours: $estimatedHours, difficulty: $difficulty, tags: $tags, sectionCount: $sectionCount, subtopicCount: $subtopicCount)';
}


}

/// @nodoc
abstract mixin class _$RoadmapManifestEntryCopyWith<$Res> implements $RoadmapManifestEntryCopyWith<$Res> {
  factory _$RoadmapManifestEntryCopyWith(_RoadmapManifestEntry value, $Res Function(_RoadmapManifestEntry) _then) = __$RoadmapManifestEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String description, String category, String iconEmoji, String? iconImage, int estimatedHours, String difficulty, List<String> tags, int sectionCount, int subtopicCount
});




}
/// @nodoc
class __$RoadmapManifestEntryCopyWithImpl<$Res>
    implements _$RoadmapManifestEntryCopyWith<$Res> {
  __$RoadmapManifestEntryCopyWithImpl(this._self, this._then);

  final _RoadmapManifestEntry _self;
  final $Res Function(_RoadmapManifestEntry) _then;

/// Create a copy of RoadmapManifestEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = null,Object? category = null,Object? iconEmoji = null,Object? iconImage = freezed,Object? estimatedHours = null,Object? difficulty = null,Object? tags = null,Object? sectionCount = null,Object? subtopicCount = null,}) {
  return _then(_RoadmapManifestEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,iconEmoji: null == iconEmoji ? _self.iconEmoji : iconEmoji // ignore: cast_nullable_to_non_nullable
as String,iconImage: freezed == iconImage ? _self.iconImage : iconImage // ignore: cast_nullable_to_non_nullable
as String?,estimatedHours: null == estimatedHours ? _self.estimatedHours : estimatedHours // ignore: cast_nullable_to_non_nullable
as int,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,sectionCount: null == sectionCount ? _self.sectionCount : sectionCount // ignore: cast_nullable_to_non_nullable
as int,subtopicCount: null == subtopicCount ? _self.subtopicCount : subtopicCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
