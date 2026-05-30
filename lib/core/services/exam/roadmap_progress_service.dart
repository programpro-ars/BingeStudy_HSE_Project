import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../../domain/entities/roadmap.dart';
import '../../../domain/entities/study_session_question.dart';
import '../../../domain/entities/user_roadmap_progress.dart';
import '../../utils/security_utils.dart';
import '../platform/logger_service.dart';

/// Result of recording an answer, includes completion status
class RecordAnswerResult {
  final bool justCompletedSubtopic;
  final double preparedness;

  const RecordAnswerResult({
    this.justCompletedSubtopic = false,
    this.preparedness = 0.0,
  });
}

abstract class IRoadmapProgressService {
  void Function()? get onDataChanged;
  set onDataChanged(void Function()? callback);
  Stream<String> get progressUpdatedStream;
  bool isSectionAccessible(RoadmapSection section);
  UserRoadmapProgress? getProgress(String roadmapId);
  List<String> getStartedRoadmapIds();
  bool hasStarted(String roadmapId);
  Future<RecordAnswerResult> recordAnswer({
    required String roadmapId,
    required String subtopicId,
    required bool isCorrect,
    required int responseTimeMs,
    required QuestionType questionType,
    int? newDifficultyIndex,
  });
  double getRoadmapPreparedness(String roadmapId, {required int totalSubtopics});
  double getSubtopicPreparedness(String roadmapId, String subtopicId);
  DateTime? getLastStudiedAt(String roadmapId);
  Future<void> loadFromCloud(Map<String, dynamic> cloudJson);
  Future<void> reset();

  // Lifecycle
  Future<void> init();
}

/// Service for tracking user progress across roadmaps.
/// Handles progress persistence and access control.
///
/// Pattern: Singleton with file-based persistence (following AdaptiveDifficultyService)
class RoadmapProgressService implements IRoadmapProgressService {
  static const String _fileName = 'binge_study_roadmap_progress.json';
  static const Duration _saveDebounce = Duration(milliseconds: 500);

  Map<String, UserRoadmapProgress> _progressData = {};
  bool _initialized = false;
  Timer? _saveTimer;
  bool _isDirty = false;

  /// Completer to ensure recordAnswer() waits for init() to complete.
  /// Also prevents concurrent init() calls from double-loading.
  Completer<void>? _initCompleter;

  /// Callback for cloud sync — called after every local save.
  @override
  void Function()? onDataChanged;

  final StreamController<String> _progressUpdatedController =
      StreamController<String>.broadcast();

  RoadmapProgressService();

  /// Stream that emits roadmapId when progress is updated
  @override
  Stream<String> get progressUpdatedStream => _progressUpdatedController.stream;

  /// Initialize the service by loading persisted progress
  @override
  Future<void> init() async {
    if (_initialized) return;

    // Prevent concurrent init() calls from loading twice
    final existing = _initCompleter;
    if (existing != null) {
      await existing.future;
      return;
    }

    final completer = Completer<void>();
    _initCompleter = completer;

    try {
      await _loadProgress();
      _initialized = true;
      completer.complete();
      logger.info(
        'RoadmapProgressService initialized with ${_progressData.length} roadmaps tracked',
        tag: 'RoadmapProgressService',
      );
    } catch (e, stackTrace) {
      logger.error(
        'Failed to initialize RoadmapProgressService',
        tag: 'RoadmapProgressService',
        error: e,
        stackTrace: stackTrace,
      );
      _progressData = {};
      _initialized = true;
      completer.complete();
    }
  }

  /// Local MVP: all sections are always accessible.
  @override
  bool isSectionAccessible(RoadmapSection section) => true;

  /// Get progress for a specific roadmap
  @override
  UserRoadmapProgress? getProgress(String roadmapId) =>
      _progressData[roadmapId];

  /// Get all roadmaps that have been started (have progress)
  @override
  List<String> getStartedRoadmapIds() => _progressData.keys.toList();

  /// Check if a roadmap has been started
  @override
  bool hasStarted(String roadmapId) =>
      _progressData.containsKey(roadmapId) &&
      _progressData[roadmapId]!.totalQuestionsAnswered > 0;

  /// Record an answer for a subtopic
  /// Returns [RecordAnswerResult] with completion status
  @override
  Future<RecordAnswerResult> recordAnswer({
    required String roadmapId,
    required String subtopicId,
    required bool isCorrect,
    required int responseTimeMs,
    required QuestionType questionType,
    int? newDifficultyIndex,
  }) async {
    // Wait for initialization to complete (prevents race condition).
    // Capture locally to avoid null race with reset().
    final initFuture = _initCompleter?.future;
    if (initFuture != null) await initFuture;

    // Get or create roadmap progress
    var roadmapProgress =
        _progressData[roadmapId] ?? UserRoadmapProgress(roadmapId: roadmapId);

    // Get or create subtopic progress
    var oldSubtopicProgress = roadmapProgress.subtopicProgress[subtopicId] ??
        SubtopicProgress(subtopicId: subtopicId);

    // Track if it was complete before this answer
    final wasComplete = oldSubtopicProgress.isComplete;

    // Update subtopic progress
    final newSubtopicProgress = oldSubtopicProgress.copyWithAnswer(
      isCorrect: isCorrect,
      newDifficultyIndex: newDifficultyIndex,
    );

    // Check if it just became complete
    final justCompleted = !wasComplete && newSubtopicProgress.isComplete;

    // Update roadmap progress
    roadmapProgress = roadmapProgress.copyWithSubtopicProgress(
      subtopicId: subtopicId,
      progress: newSubtopicProgress,
      additionalQuestions: 1,
      additionalCorrect: isCorrect ? 1 : 0,
    );

    _progressData[roadmapId] = roadmapProgress;
    _scheduleSave();
    try {
      if (!_disposed && !_progressUpdatedController.isClosed) {
        _progressUpdatedController.add(roadmapId);
      }
    } catch (_) {
      // Guard against rare race where controller closes between check and add
    }

    return RecordAnswerResult(
      justCompletedSubtopic: justCompleted,
      preparedness: newSubtopicProgress.preparedness,
    );
  }

  /// Get preparedness score for a roadmap (0-100)
  /// [totalSubtopics] is required to calculate accurate preparedness
  /// across ALL subtopics (including those not yet studied)
  @override
  double getRoadmapPreparedness(String roadmapId,
      {required int totalSubtopics}) {
    if (totalSubtopics == 0) return 0.0;

    final progress = _progressData[roadmapId];
    if (progress == null || progress.totalQuestionsAnswered == 0) {
      return 0.0;
    }

    // Calculate weighted preparedness across ALL subtopics
    // Unstudied subtopics count as 0% preparedness
    double totalPreparedness = 0.0;
    for (final subtopic in progress.subtopicProgress.values) {
      totalPreparedness += subtopic.preparedness;
    }

    // Divide by total subtopics in roadmap, not just studied ones
    return totalPreparedness / totalSubtopics;
  }

  /// Get preparedness score for a specific subtopic (0-100)
  @override
  double getSubtopicPreparedness(String roadmapId, String subtopicId) {
    final progress = _progressData[roadmapId];
    if (progress == null) return 0.0;

    final subtopicProgress = progress.subtopicProgress[subtopicId];
    if (subtopicProgress == null) return 0.0;

    return subtopicProgress.preparedness;
  }

  /// Get last studied date for a roadmap
  @override
  DateTime? getLastStudiedAt(String roadmapId) {
    return _progressData[roadmapId]?.lastStudiedAt;
  }

  Future<File> _getFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');
  }

  Future<void> _loadProgress() async {
    try {
      final file = await _getFile();
      if (!await file.exists()) {
        _progressData = {};
        return;
      }

      final contents = await file.readAsString();
      final wrapped = jsonDecode(contents) as Map<String, dynamic>;

      // Verify data integrity
      final data = SecurityUtils.unwrapAndVerify(wrapped);
      if (data == null) {
        logger.warning(
          'Roadmap progress integrity check failed - ignoring cached data',
          tag: 'RoadmapProgressService',
        );
        _progressData = {};
        return;
      }

      final progressMap = data['progress'] as Map<String, dynamic>? ?? {};
      _progressData = progressMap.map(
        (key, value) => MapEntry(
          key,
          UserRoadmapProgress.fromJson(value as Map<String, dynamic>),
        ),
      );
    } catch (e, stackTrace) {
      logger.warning(
        'Failed to load roadmap progress',
        tag: 'RoadmapProgressService',
        error: e,
        stackTrace: stackTrace,
      );
      _progressData = {};
    }
  }

  void _scheduleSave() {
    _isDirty = true;
    _saveTimer?.cancel();
    _saveTimer = Timer(_saveDebounce, () {
      if (!_isDirty || _disposed) return;
      _saveProgress().then((_) {
        if (!_disposed) _isDirty = false;
      }).catchError((Object e) {
        logger.warning('Debounced save failed',
            tag: 'RoadmapProgressService', error: e);
      });
    });
  }

  Future<void> _saveProgress() async {
    try {
      final file = await _getFile();
      final data = {
        'progress': _progressData.map(
          (key, value) => MapEntry(key, value.toJson()),
        ),
      };

      // Wrap with integrity check
      final wrapped = SecurityUtils.wrapWithIntegrity(data);
      final json = jsonEncode(wrapped);

      // Atomic write
      await SecurityUtils.atomicWriteFile(file, json);
      onDataChanged?.call();
    } catch (e, stackTrace) {
      logger.warning(
        'Failed to save roadmap progress',
        tag: 'RoadmapProgressService',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Merge progress from cloud. For each roadmap, keep the version
  /// with more questions answered (higher engagement wins).
  @override
  Future<void> loadFromCloud(Map<String, dynamic> cloudJson) async {
    final initFuture = _initCompleter?.future;
    if (initFuture != null) await initFuture;

    final progressMap = cloudJson['progress'] as Map<String, dynamic>? ?? {};
    final cloudProgress = progressMap.map(
      (key, value) => MapEntry(
        key,
        UserRoadmapProgress.fromJson(value as Map<String, dynamic>),
      ),
    );

    bool changed = false;
    for (final entry in cloudProgress.entries) {
      final local = _progressData[entry.key];
      if (local == null ||
          entry.value.totalQuestionsAnswered > local.totalQuestionsAnswered) {
        _progressData[entry.key] = entry.value;
        changed = true;
      }
    }

    if (changed) {
      _scheduleSave();
    }
  }

  /// Clear all roadmap progress (used during account deletion).
  @override
  Future<void> reset() async {
    _progressData.clear();
    _saveTimer?.cancel();
    _isDirty = false;
    _initialized = false;
    _initCompleter = null;
    await _saveProgress();
  }

  bool _disposed = false;

  /// Clean up resources
  void dispose() {
    _disposed = true;
    _saveTimer?.cancel();
    _progressUpdatedController.close();
  }
}
