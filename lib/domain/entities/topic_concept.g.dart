// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'topic_concept.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TopicConcept _$TopicConceptFromJson(Map<String, dynamic> json) =>
    _TopicConcept(
      name: json['name'] as String? ?? '',
      definition: json['definition'] as String?,
      importance: json['importance'] as String? ?? 'medium',
      relatedTerms:
          (json['relatedTerms'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      parentTopic: json['parentTopic'] as String? ?? '',
    );

Map<String, dynamic> _$TopicConceptToJson(_TopicConcept instance) =>
    <String, dynamic>{
      'name': instance.name,
      'definition': instance.definition,
      'importance': instance.importance,
      'relatedTerms': instance.relatedTerms,
      'parentTopic': instance.parentTopic,
    };

_DifficultyIndicators _$DifficultyIndicatorsFromJson(
  Map<String, dynamic> json,
) => _DifficultyIndicators(
  technicalDepth: (json['technicalDepth'] as num?)?.toInt() ?? 3,
  prerequisiteKnowledge:
      (json['prerequisiteKnowledge'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  complexityMarkers:
      (json['complexityMarkers'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
);

Map<String, dynamic> _$DifficultyIndicatorsToJson(
  _DifficultyIndicators instance,
) => <String, dynamic>{
  'technicalDepth': instance.technicalDepth,
  'prerequisiteKnowledge': instance.prerequisiteKnowledge,
  'complexityMarkers': instance.complexityMarkers,
};
