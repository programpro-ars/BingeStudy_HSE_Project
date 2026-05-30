// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exam.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Exam _$ExamFromJson(Map<String, dynamic> json) => _Exam(
  id: json['id'] as String,
  name: json['name'] as String,
  examDate: json['examDate'] == null
      ? null
      : DateTime.parse(json['examDate'] as String),
  subtopics: (json['subtopics'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  createdAt: DateTime.parse(json['createdAt'] as String),
  lastStudiedAt: json['lastStudiedAt'] == null
      ? null
      : DateTime.parse(json['lastStudiedAt'] as String),
  colorIndex: (json['colorIndex'] as num?)?.toInt() ?? 0,
  keyConcepts: (json['keyConcepts'] as List<dynamic>?)
      ?.map((e) => TopicConcept.fromJson(e as Map<String, dynamic>))
      .toList(),
  topicTerminology: (json['topicTerminology'] as Map<String, dynamic>?)?.map(
    (k, e) =>
        MapEntry(k, (e as List<dynamic>).map((e) => e as String).toList()),
  ),
  difficultyIndicators: json['difficultyIndicators'] == null
      ? null
      : DifficultyIndicators.fromJson(
          json['difficultyIndicators'] as Map<String, dynamic>,
        ),
  testableTopics: (json['testableTopics'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  documentContext: json['documentContext'] as String?,
  attachments: (json['attachments'] as List<dynamic>?)
      ?.map((e) => ExamAttachment.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ExamToJson(_Exam instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'examDate': ?instance.examDate?.toIso8601String(),
  'subtopics': instance.subtopics,
  'createdAt': instance.createdAt.toIso8601String(),
  'lastStudiedAt': ?instance.lastStudiedAt?.toIso8601String(),
  'colorIndex': instance.colorIndex,
  'keyConcepts': ?instance.keyConcepts?.map((e) => e.toJson()).toList(),
  'topicTerminology': ?instance.topicTerminology,
  'difficultyIndicators': ?instance.difficultyIndicators?.toJson(),
  'testableTopics': ?instance.testableTopics,
  'documentContext': ?instance.documentContext,
  'attachments': ?instance.attachments?.map((e) => e.toJson()).toList(),
};
