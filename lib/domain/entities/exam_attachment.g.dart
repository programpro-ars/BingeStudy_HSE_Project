// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exam_attachment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExamAttachment _$ExamAttachmentFromJson(Map<String, dynamic> json) =>
    _ExamAttachment(
      id: json['id'] as String,
      fileName: json['fileName'] as String,
      storagePath: json['storagePath'] as String,
      fileSizeBytes: (json['fileSizeBytes'] as num).toInt(),
      type: $enumDecode(_$ExamAttachmentTypeEnumMap, json['type']),
      addedAt: DateTime.parse(json['addedAt'] as String),
      extractionStatus:
          $enumDecodeNullable(
            _$AttachmentExtractionStatusEnumMap,
            json['extractionStatus'],
          ) ??
          AttachmentExtractionStatus.pending,
    );

Map<String, dynamic> _$ExamAttachmentToJson(_ExamAttachment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fileName': instance.fileName,
      'storagePath': instance.storagePath,
      'fileSizeBytes': instance.fileSizeBytes,
      'type': _$ExamAttachmentTypeEnumMap[instance.type]!,
      'addedAt': instance.addedAt.toIso8601String(),
      'extractionStatus':
          _$AttachmentExtractionStatusEnumMap[instance.extractionStatus]!,
    };

const _$ExamAttachmentTypeEnumMap = {
  ExamAttachmentType.pdf: 'pdf',
  ExamAttachmentType.image: 'image',
};

const _$AttachmentExtractionStatusEnumMap = {
  AttachmentExtractionStatus.pending: 'pending',
  AttachmentExtractionStatus.extracting: 'extracting',
  AttachmentExtractionStatus.completed: 'completed',
  AttachmentExtractionStatus.failed: 'failed',
};
