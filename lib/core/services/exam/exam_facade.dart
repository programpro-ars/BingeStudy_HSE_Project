import 'dart:async';

import '../../../domain/entities/exam.dart';
import '../../../domain/entities/roadmap.dart';
import '../../../domain/entities/study_session_question.dart';
import '../../../domain/entities/user_roadmap_progress.dart';
import '../platform/analytics_service.dart';
import '../platform/logger_service.dart';
import 'adaptive_difficulty_service.dart';
import 'exam_service.dart';
import 'roadmap_progress_service.dart';
import 'roadmap_service.dart';

export 'adaptive_difficulty_service.dart';
export 'exam_file_service.dart';
// Re-export services and data classes for backwards compatibility
export 'exam_service.dart';
export 'roadmap_progress_service.dart';
export 'roadmap_service.dart';

/// Abstract interface for exam management functionality.
abstract class IExamFacade {
  // Direct Service Access
  IExamService get examService;
  IRoadmapService get roadmapService;
  IRoadmapProgressService get roadmapProgressService;
  IAdaptiveDifficultyService get adaptiveService;

  // Exams
  List<Exam> get exams;
  Future<void> createExam(Exam exam);
  Future<void> updateExam(Exam exam);
  Future<void> deleteExam(String id);
  double getExamPreparedness(String examId);
  // Roadmaps
  List<Roadmap> getAllRoadmaps();
  // Roadmap Progress
  double getRoadmapProgress(String roadmapId, {required int totalSubtopics});
  UserRoadmapProgress? getProgress(String roadmapId);
  List<String> getStartedRoadmapIds();

  // Adaptive Difficulty
  DifficultyAdjustment recordAnswer({
    required String subtopic,
    required bool isCorrect,
    required int responseTimeMs,
    required QuestionType questionType,
    required int currentDifficulty,
  });
  List<String> getWeakAreas();

  // Lifecycle
  Future<void> init({String language = 'en'});
}

/// Facade for exam management functionality.
/// Coordinates exams, roadmaps, progress tracking, and adaptive difficulty.
class ExamFacade implements IExamFacade {
  final IExamService _exams;
  final IRoadmapService _roadmaps;
  final IRoadmapProgressService _roadmapProgress;
  final IAdaptiveDifficultyService _adaptive;
  final IAnalyticsService _analytics;

  bool _initialized = false;

  ExamFacade({
    required IExamService exams,
    required IRoadmapService roadmaps,
    required IRoadmapProgressService roadmapProgress,
    required IAdaptiveDifficultyService adaptive,
    required IAnalyticsService analytics,
  })  : _exams = exams,
        _roadmaps = roadmaps,
        _roadmapProgress = roadmapProgress,
        _adaptive = adaptive,
        _analytics = analytics;

  /// Initialize all exam-related services.
  @override
  Future<void> init({String language = 'en'}) async {
    if (_initialized) return;

    try {
      // Initialize services individually so one failure doesn't block others
      await Future.wait<void>(
        [
          _exams.init(),
          _roadmaps.init(language: language),
          _roadmapProgress.init(),
          _adaptive.init(),
        ],
        eagerError: false,
      );

      _initialized = true;
      logger.info('ExamFacade initialized', tag: 'Exam');
    } catch (e, stackTrace) {
      logger.error(
        'ExamFacade partially initialized — some services failed',
        tag: 'Exam',
        error: e,
        stackTrace: stackTrace,
      );
      // Still allow use so the app doesn't hard-lock, but log the failure
      _initialized = true;
    }
  }

  /// Access to exam service for advanced use.
  @override
  IExamService get examService => _exams;

  /// Access to roadmap service for advanced use.
  @override
  IRoadmapService get roadmapService => _roadmaps;

  /// Access to roadmap progress service for advanced use.
  @override
  IRoadmapProgressService get roadmapProgressService => _roadmapProgress;

  /// Access to adaptive difficulty service for advanced use.
  @override
  IAdaptiveDifficultyService get adaptiveService => _adaptive;

  /// All user exams.
  @override
  List<Exam> get exams => _exams.exams;

  /// Create a new exam.
  @override
  Future<void> createExam(Exam exam) async {
    _analytics.trackExamCreated(
      examName: exam.name,
      topicCount: exam.subtopics.length,
    );
    await _exams.createExam(exam);
  }

  /// Update an exam.
  @override
  Future<void> updateExam(Exam exam) => _exams.updateExam(exam);

  /// Delete an exam.
  @override
  Future<void> deleteExam(String id) => _exams.deleteExam(id);

  /// Get exam preparedness (0-100).
  @override
  double getExamPreparedness(String examId) =>
      _exams.getExamPreparedness(examId);

  /// All available roadmaps.
  @override
  List<Roadmap> getAllRoadmaps() => _roadmaps.getAllRoadmaps();

  /// Get progress for a roadmap (0-100).
  @override
  double getRoadmapProgress(String roadmapId, {required int totalSubtopics}) =>
      _roadmapProgress.getRoadmapPreparedness(
        roadmapId,
        totalSubtopics: totalSubtopics,
      );

  /// Get progress data for a roadmap.
  @override
  UserRoadmapProgress? getProgress(String roadmapId) =>
      _roadmapProgress.getProgress(roadmapId);

  /// Get list of started roadmap IDs.
  @override
  List<String> getStartedRoadmapIds() => _roadmapProgress.getStartedRoadmapIds();

  /// Record an answer for adaptive difficulty.
  @override
  DifficultyAdjustment recordAnswer({
    required String subtopic,
    required bool isCorrect,
    required int responseTimeMs,
    required QuestionType questionType,
    required int currentDifficulty,
  }) =>
      _adaptive.recordAnswer(
        subtopic: subtopic,
        isCorrect: isCorrect,
        responseTimeMs: responseTimeMs,
        questionType: questionType,
        currentDifficulty: currentDifficulty,
      );

  /// Get weak areas that need more practice.
  @override
  List<String> getWeakAreas() => _adaptive.getWeakAreas();
}

