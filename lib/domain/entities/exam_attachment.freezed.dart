// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'exam_attachment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExamAttachment {

 String get id; String get fileName; String get storagePath; int get fileSizeBytes; ExamAttachmentType get type; DateTime get addedAt; AttachmentExtractionStatus get extractionStatus;
/// Create a copy of ExamAttachment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExamAttachmentCopyWith<ExamAttachment> get copyWith => _$ExamAttachmentCopyWithImpl<ExamAttachment>(this as ExamAttachment, _$identity);

  /// Serializes this ExamAttachment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExamAttachment&&(identical(other.id, id) || other.id == id)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.storagePath, storagePath) || other.storagePath == storagePath)&&(identical(other.fileSizeBytes, fileSizeBytes) || other.fileSizeBytes == fileSizeBytes)&&(identical(other.type, type) || other.type == type)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt)&&(identical(other.extractionStatus, extractionStatus) || other.extractionStatus == extractionStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,fileName,storagePath,fileSizeBytes,type,addedAt,extractionStatus);

@override
String toString() {
  return 'ExamAttachment(id: $id, fileName: $fileName, storagePath: $storagePath, fileSizeBytes: $fileSizeBytes, type: $type, addedAt: $addedAt, extractionStatus: $extractionStatus)';
}


}

/// @nodoc
abstract mixin class $ExamAttachmentCopyWith<$Res>  {
  factory $ExamAttachmentCopyWith(ExamAttachment value, $Res Function(ExamAttachment) _then) = _$ExamAttachmentCopyWithImpl;
@useResult
$Res call({
 String id, String fileName, String storagePath, int fileSizeBytes, ExamAttachmentType type, DateTime addedAt, AttachmentExtractionStatus extractionStatus
});




}
/// @nodoc
class _$ExamAttachmentCopyWithImpl<$Res>
    implements $ExamAttachmentCopyWith<$Res> {
  _$ExamAttachmentCopyWithImpl(this._self, this._then);

  final ExamAttachment _self;
  final $Res Function(ExamAttachment) _then;

/// Create a copy of ExamAttachment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fileName = null,Object? storagePath = null,Object? fileSizeBytes = null,Object? type = null,Object? addedAt = null,Object? extractionStatus = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,storagePath: null == storagePath ? _self.storagePath : storagePath // ignore: cast_nullable_to_non_nullable
as String,fileSizeBytes: null == fileSizeBytes ? _self.fileSizeBytes : fileSizeBytes // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ExamAttachmentType,addedAt: null == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime,extractionStatus: null == extractionStatus ? _self.extractionStatus : extractionStatus // ignore: cast_nullable_to_non_nullable
as AttachmentExtractionStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [ExamAttachment].
extension ExamAttachmentPatterns on ExamAttachment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExamAttachment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExamAttachment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExamAttachment value)  $default,){
final _that = this;
switch (_that) {
case _ExamAttachment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExamAttachment value)?  $default,){
final _that = this;
switch (_that) {
case _ExamAttachment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String fileName,  String storagePath,  int fileSizeBytes,  ExamAttachmentType type,  DateTime addedAt,  AttachmentExtractionStatus extractionStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExamAttachment() when $default != null:
return $default(_that.id,_that.fileName,_that.storagePath,_that.fileSizeBytes,_that.type,_that.addedAt,_that.extractionStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String fileName,  String storagePath,  int fileSizeBytes,  ExamAttachmentType type,  DateTime addedAt,  AttachmentExtractionStatus extractionStatus)  $default,) {final _that = this;
switch (_that) {
case _ExamAttachment():
return $default(_that.id,_that.fileName,_that.storagePath,_that.fileSizeBytes,_that.type,_that.addedAt,_that.extractionStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String fileName,  String storagePath,  int fileSizeBytes,  ExamAttachmentType type,  DateTime addedAt,  AttachmentExtractionStatus extractionStatus)?  $default,) {final _that = this;
switch (_that) {
case _ExamAttachment() when $default != null:
return $default(_that.id,_that.fileName,_that.storagePath,_that.fileSizeBytes,_that.type,_that.addedAt,_that.extractionStatus);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExamAttachment implements ExamAttachment {
  const _ExamAttachment({required this.id, required this.fileName, required this.storagePath, required this.fileSizeBytes, required this.type, required this.addedAt, this.extractionStatus = AttachmentExtractionStatus.pending});
  factory _ExamAttachment.fromJson(Map<String, dynamic> json) => _$ExamAttachmentFromJson(json);

@override final  String id;
@override final  String fileName;
@override final  String storagePath;
@override final  int fileSizeBytes;
@override final  ExamAttachmentType type;
@override final  DateTime addedAt;
@override@JsonKey() final  AttachmentExtractionStatus extractionStatus;

/// Create a copy of ExamAttachment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExamAttachmentCopyWith<_ExamAttachment> get copyWith => __$ExamAttachmentCopyWithImpl<_ExamAttachment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExamAttachmentToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExamAttachment&&(identical(other.id, id) || other.id == id)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.storagePath, storagePath) || other.storagePath == storagePath)&&(identical(other.fileSizeBytes, fileSizeBytes) || other.fileSizeBytes == fileSizeBytes)&&(identical(other.type, type) || other.type == type)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt)&&(identical(other.extractionStatus, extractionStatus) || other.extractionStatus == extractionStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,fileName,storagePath,fileSizeBytes,type,addedAt,extractionStatus);

@override
String toString() {
  return 'ExamAttachment(id: $id, fileName: $fileName, storagePath: $storagePath, fileSizeBytes: $fileSizeBytes, type: $type, addedAt: $addedAt, extractionStatus: $extractionStatus)';
}


}

/// @nodoc
abstract mixin class _$ExamAttachmentCopyWith<$Res> implements $ExamAttachmentCopyWith<$Res> {
  factory _$ExamAttachmentCopyWith(_ExamAttachment value, $Res Function(_ExamAttachment) _then) = __$ExamAttachmentCopyWithImpl;
@override @useResult
$Res call({
 String id, String fileName, String storagePath, int fileSizeBytes, ExamAttachmentType type, DateTime addedAt, AttachmentExtractionStatus extractionStatus
});




}
/// @nodoc
class __$ExamAttachmentCopyWithImpl<$Res>
    implements _$ExamAttachmentCopyWith<$Res> {
  __$ExamAttachmentCopyWithImpl(this._self, this._then);

  final _ExamAttachment _self;
  final $Res Function(_ExamAttachment) _then;

/// Create a copy of ExamAttachment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fileName = null,Object? storagePath = null,Object? fileSizeBytes = null,Object? type = null,Object? addedAt = null,Object? extractionStatus = null,}) {
  return _then(_ExamAttachment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,storagePath: null == storagePath ? _self.storagePath : storagePath // ignore: cast_nullable_to_non_nullable
as String,fileSizeBytes: null == fileSizeBytes ? _self.fileSizeBytes : fileSizeBytes // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ExamAttachmentType,addedAt: null == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime,extractionStatus: null == extractionStatus ? _self.extractionStatus : extractionStatus // ignore: cast_nullable_to_non_nullable
as AttachmentExtractionStatus,
  ));
}


}

// dart format on
