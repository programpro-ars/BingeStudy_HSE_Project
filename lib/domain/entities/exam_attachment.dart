// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'exam_attachment.freezed.dart';
part 'exam_attachment.g.dart';

/// Type of attached file.
enum ExamAttachmentType {
  pdf,
  image,
}

/// Extraction status for attachment content analysis.
enum AttachmentExtractionStatus {
  pending,
  extracting,
  completed,
  failed,
}

/// A file attached to an exam for reference during study.
@freezed
abstract class ExamAttachment with _$ExamAttachment {
  const factory ExamAttachment({
    required String id,
    required String fileName,
    required String storagePath,
    required int fileSizeBytes,
    required ExamAttachmentType type,
    required DateTime addedAt,
    @Default(AttachmentExtractionStatus.pending) AttachmentExtractionStatus extractionStatus,
  }) = _ExamAttachment;

  factory ExamAttachment.fromJson(Map<String, dynamic> json) =>
      _$ExamAttachmentFromJson(json);
}
