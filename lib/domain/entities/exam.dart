// ignore_for_file: invalid_annotation_target
import 'dart:math';

import 'package:freezed_annotation/freezed_annotation.dart';

import 'exam_attachment.dart';
import 'topic_concept.dart';

part 'exam.freezed.dart';
part 'exam.g.dart';

/// Represents an exam with its associated metadata and subtopics.
///
/// Immutable entity with computed properties for exam scheduling.
/// Supports optional concept extraction for enhanced question generation.
@Freezed(equal: false)
abstract class Exam with _$Exam {
  const Exam._();

  @JsonSerializable(includeIfNull: false, explicitToJson: true)
  const factory Exam({
    required String id,
    required String name,
    DateTime? examDate,
    required List<String> subtopics,
    required DateTime createdAt,
    DateTime? lastStudiedAt,
    @Default(0) int colorIndex,
    List<TopicConcept>? keyConcepts,
    Map<String, List<String>>? topicTerminology,
    DifficultyIndicators? difficultyIndicators,
    List<String>? testableTopics,
    String? documentContext,
    List<ExamAttachment>? attachments,
  }) = _Exam;

  factory Exam.fromJson(Map<String, dynamic> json) => _$ExamFromJson(json);

  static final _random = Random();
  static String generateId() =>
      '${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(99999)}';

  // Attachment helpers
  bool get hasAttachments => attachments != null && attachments!.isNotEmpty;
  int get attachmentCount => attachments?.length ?? 0;

  // Computed properties
  bool get hasExamDate => examDate != null;

  bool get isPast {
    if (examDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final examDay = DateTime(examDate!.year, examDate!.month, examDate!.day);
    return today.isAfter(examDay);
  }

  int? get daysUntilExam {
    if (examDate == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final examDay = DateTime(examDate!.year, examDate!.month, examDate!.day);
    return examDay.difference(today).inDays;
  }

  // Id-based equality
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Exam && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
