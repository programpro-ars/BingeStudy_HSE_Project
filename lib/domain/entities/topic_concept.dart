// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'topic_concept.freezed.dart';
part 'topic_concept.g.dart';

/// Represents a key concept extracted from study material.
///
/// Used to provide deeper understanding of topics for better question generation.
@freezed
abstract class TopicConcept with _$TopicConcept {
  const factory TopicConcept({
    @JsonKey(defaultValue: '') required String name,
    String? definition,
    @Default('medium') String importance, // high, medium, low
    @Default([]) List<String> relatedTerms,
    @JsonKey(defaultValue: '') required String parentTopic,
  }) = _TopicConcept;

  factory TopicConcept.fromJson(Map<String, dynamic> json) =>
      _$TopicConceptFromJson(json);
}

/// Represents difficulty indicators extracted from study material.
@freezed
abstract class DifficultyIndicators with _$DifficultyIndicators {
  const DifficultyIndicators._();

  const factory DifficultyIndicators({
    @Default(3) int technicalDepth, // 1-5 scale
    @Default([]) List<String> prerequisiteKnowledge,
    @Default([]) List<String> complexityMarkers,
  }) = _DifficultyIndicators;

  factory DifficultyIndicators.fromJson(Map<String, dynamic> json) =>
      _$DifficultyIndicatorsFromJson(json);
}
