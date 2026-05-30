// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_roadmap_progress.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserRoadmapProgress _$UserRoadmapProgressFromJson(Map<String, dynamic> json) =>
    _UserRoadmapProgress(
      roadmapId: json['roadmapId'] as String,
      lastStudiedAt: json['lastStudiedAt'] == null
          ? null
          : DateTime.parse(json['lastStudiedAt'] as String),
      subtopicProgress:
          (json['subtopicProgress'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(
              k,
              SubtopicProgress.fromJson(e as Map<String, dynamic>),
            ),
          ) ??
          const {},
      totalQuestionsAnswered:
          (json['totalQuestionsAnswered'] as num?)?.toInt() ?? 0,
      totalCorrectAnswers: (json['totalCorrectAnswers'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$UserRoadmapProgressToJson(
  _UserRoadmapProgress instance,
) => <String, dynamic>{
  'roadmapId': instance.roadmapId,
  'lastStudiedAt': instance.lastStudiedAt?.toIso8601String(),
  'subtopicProgress': instance.subtopicProgress.map(
    (k, e) => MapEntry(k, e.toJson()),
  ),
  'totalQuestionsAnswered': instance.totalQuestionsAnswered,
  'totalCorrectAnswers': instance.totalCorrectAnswers,
};

_SubtopicProgress _$SubtopicProgressFromJson(Map<String, dynamic> json) =>
    _SubtopicProgress(
      subtopicId: json['subtopicId'] as String,
      questionsAnswered: (json['questionsAnswered'] as num?)?.toInt() ?? 0,
      correctAnswers: (json['correctAnswers'] as num?)?.toInt() ?? 0,
      lastStudiedAt: json['lastStudiedAt'] == null
          ? null
          : DateTime.parse(json['lastStudiedAt'] as String),
      currentDifficultyIndex:
          (json['currentDifficultyIndex'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$SubtopicProgressToJson(_SubtopicProgress instance) =>
    <String, dynamic>{
      'subtopicId': instance.subtopicId,
      'questionsAnswered': instance.questionsAnswered,
      'correctAnswers': instance.correctAnswers,
      'lastStudiedAt': instance.lastStudiedAt?.toIso8601String(),
      'currentDifficultyIndex': instance.currentDifficultyIndex,
    };
