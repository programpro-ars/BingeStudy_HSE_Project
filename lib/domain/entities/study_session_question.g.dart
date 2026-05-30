// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'study_session_question.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StudySessionQuestion _$StudySessionQuestionFromJson(
  Map<String, dynamic> json,
) => _StudySessionQuestion(
  question: json['question'] as String,
  options: (json['options'] as List<dynamic>).map((e) => e as String).toList(),
  correctIndex: (json['correctIndex'] as num).toInt(),
  correctIndices: (json['correctIndices'] as List<dynamic>?)
      ?.map((e) => (e as num).toInt())
      .toList(),
  subtopic: json['subtopic'] as String,
  type:
      $enumDecodeNullable(_$QuestionTypeEnumMap, json['type']) ??
      QuestionType.multipleChoice,
  correctAnswer: json['correctAnswer'] as String?,
  acceptableKeywords: (json['acceptableKeywords'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  matchPairs: (json['matchPairs'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, e as String),
  ),
  orderedItems: (json['orderedItems'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  cognitiveLevel: json['cognitiveLevel'] as String?,
  misconceptionAddressed: json['misconceptionAddressed'] as String?,
);

Map<String, dynamic> _$StudySessionQuestionToJson(
  _StudySessionQuestion instance,
) => <String, dynamic>{
  'question': instance.question,
  'options': instance.options,
  'correctIndex': instance.correctIndex,
  'correctIndices': instance.correctIndices,
  'subtopic': instance.subtopic,
  'type': _$QuestionTypeEnumMap[instance.type]!,
  'correctAnswer': instance.correctAnswer,
  'acceptableKeywords': instance.acceptableKeywords,
  'matchPairs': instance.matchPairs,
  'orderedItems': instance.orderedItems,
  'cognitiveLevel': instance.cognitiveLevel,
  'misconceptionAddressed': instance.misconceptionAddressed,
};

const _$QuestionTypeEnumMap = {
  QuestionType.multipleChoice: 'multipleChoice',
  QuestionType.multipleAnswer: 'multipleAnswer',
  QuestionType.written: 'written',
  QuestionType.trueFalse: 'trueFalse',
  QuestionType.ordering: 'ordering',
  QuestionType.matching: 'matching',
  QuestionType.fillInTheBlank: 'fillInTheBlank',
};
