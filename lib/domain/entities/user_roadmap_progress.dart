// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_roadmap_progress.freezed.dart';
part 'user_roadmap_progress.g.dart';

/// Tracks user progress for a roadmap.
/// Stores per-subtopic progress and aggregate metrics.
@Freezed(equal: false)
abstract class UserRoadmapProgress with _$UserRoadmapProgress {
  const UserRoadmapProgress._();

  @JsonSerializable(explicitToJson: true)
  const factory UserRoadmapProgress({
    required String roadmapId,
    DateTime? lastStudiedAt,
    @Default({}) Map<String, SubtopicProgress> subtopicProgress,
    @Default(0) int totalQuestionsAnswered,
    @Default(0) int totalCorrectAnswers,
  }) = _UserRoadmapProgress;

  factory UserRoadmapProgress.fromJson(Map<String, dynamic> json) =>
      _$UserRoadmapProgressFromJson(json);

  /// Overall accuracy (0.0 - 1.0)
  double get accuracy => totalQuestionsAnswered > 0
      ? totalCorrectAnswers / totalQuestionsAnswered
      : 0.0;

  /// Check if a subtopic has been started
  bool hasStarted(String subtopicId) =>
      subtopicProgress.containsKey(subtopicId) &&
      subtopicProgress[subtopicId]!.questionsAnswered > 0;

  /// Create a copy with updated subtopic progress
  UserRoadmapProgress copyWithSubtopicProgress({
    required String subtopicId,
    required SubtopicProgress progress,
    required int additionalQuestions,
    required int additionalCorrect,
  }) {
    final newProgress = Map<String, SubtopicProgress>.from(subtopicProgress);
    newProgress[subtopicId] = progress;

    return UserRoadmapProgress(
      roadmapId: roadmapId,
      lastStudiedAt: DateTime.now(),
      subtopicProgress: newProgress,
      totalQuestionsAnswered: totalQuestionsAnswered + additionalQuestions,
      totalCorrectAnswers: totalCorrectAnswers + additionalCorrect,
    );
  }

  // RoadmapId-based equality
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserRoadmapProgress &&
          runtimeType == other.runtimeType &&
          roadmapId == other.roadmapId;

  @override
  int get hashCode => roadmapId.hashCode;
}

/// Progress for a single subtopic within a roadmap.
@Freezed(equal: false)
abstract class SubtopicProgress with _$SubtopicProgress {
  const SubtopicProgress._();

  /// Minimum questions required to consider a subtopic "complete"
  static const int completionQuestionThreshold = 10;

  /// Minimum accuracy required to consider a subtopic "complete"
  static const double completionAccuracyThreshold = 0.7;

  const factory SubtopicProgress({
    required String subtopicId,
    @Default(0) int questionsAnswered,
    @Default(0) int correctAnswers,
    DateTime? lastStudiedAt,
    @Default(0) int currentDifficultyIndex,
  }) = _SubtopicProgress;

  factory SubtopicProgress.fromJson(Map<String, dynamic> json) =>
      _$SubtopicProgressFromJson(json);

  /// Accuracy for this subtopic (0.0 - 1.0)
  double get accuracy =>
      questionsAnswered > 0 ? correctAnswers / questionsAnswered : 0.0;

  /// Preparedness score (0-100) based on questions answered and accuracy
  double get preparedness {
    if (questionsAnswered == 0) return 0.0;
    final practiceFactor = (1 - (1 / (1 + questionsAnswered / 10))) * 50;
    final accuracyFactor = accuracy * 50;
    return (practiceFactor + accuracyFactor).clamp(0.0, 100.0);
  }

  /// Check if subtopic is considered "complete" (>= 10 questions AND >= 70% accuracy)
  bool get isComplete =>
      questionsAnswered >= completionQuestionThreshold &&
      accuracy >= completionAccuracyThreshold;

  /// Create a copy with an additional answer recorded
  SubtopicProgress copyWithAnswer({
    required bool isCorrect,
    int? newDifficultyIndex,
  }) =>
      SubtopicProgress(
        subtopicId: subtopicId,
        questionsAnswered: questionsAnswered + 1,
        correctAnswers: correctAnswers + (isCorrect ? 1 : 0),
        lastStudiedAt: DateTime.now(),
        currentDifficultyIndex: newDifficultyIndex ?? currentDifficultyIndex,
      );

  // SubtopicId-based equality
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubtopicProgress &&
          runtimeType == other.runtimeType &&
          subtopicId == other.subtopicId;

  @override
  int get hashCode => subtopicId.hashCode;
}
