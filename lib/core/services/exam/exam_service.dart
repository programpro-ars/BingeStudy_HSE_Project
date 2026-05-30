import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:path_provider/path_provider.dart';

import '../../../domain/entities/exam.dart';
import '../../utils/app_exceptions.dart';
import '../platform/logger_service.dart';
import '../platform/platform_facade.dart';
import 'adaptive_difficulty_service.dart';

abstract class IExamService {
  List<Exam> get exams;
  Exam? getExamById(String examId);
  List<Exam> getAllExams();
  Future<void> createExam(Exam exam);
  Future<void> updateExam(Exam exam);
  Future<void> deleteExam(String examId);
  Future<void> reorderExam(int oldIndex, int newIndex);
  double getExamPreparedness(String examId);
  double getSubtopicPreparedness(String subtopic);
  void invalidatePreparednessCache([String? examId]);
  Future<void> recordStudySession(String examId);
  Future<void> reset();

  // Lifecycle
  Future<void> init();
}

class ExamService implements IExamService {
  static const String _fileName = 'binge_study_exams.json';
  List<Exam> _exams = [];
  bool _initialized = false;
  Completer<void>? _initCompleter;

  // Index map for O(1) exam lookups by ID
  final Map<String, Exam> _examIndex = {};

  // Preparedness score caches - avoid recomputing on every widget rebuild
  final Map<String, double> _preparednessCache = {};
  final Map<String, double> _subtopicPreparednessCache = {};

  // Reference to adaptive difficulty service
  final IAdaptiveDifficultyService _adaptiveService;
  final INotificationService _notificationService;

  ExamService({
    required IAdaptiveDifficultyService adaptiveDifficultyService,
    required INotificationService notificationService,
  })  : _adaptiveService = adaptiveDifficultyService,
        _notificationService = notificationService;

  @override
  Future<void> init() async {
    if (_initialized) return;

    // Prevent concurrent init() calls from loading exams twice
    final existing = _initCompleter;
    if (existing != null) {
      await existing.future;
      return;
    }

    final completer = Completer<void>();
    _initCompleter = completer;

    try {
      _exams = await _loadExams();
      _rebuildIndex();
      // Invalidate preparedness caches whenever adaptive difficulty data changes
      _adaptiveService.onDataChanged = () {
        _preparednessCache.clear();
        _subtopicPreparednessCache.clear();
      };
      _initialized = true;
      completer.complete();
    } catch (e, stackTrace) {
      logger.error('Failed to initialize ExamService',
          tag: 'ExamService', error: e, stackTrace: stackTrace);
      _initCompleter = null; // Allow retry on next call
      completer.completeError(e);
    }
  }

  /// Rebuild the exam index from the list.
  void _rebuildIndex() {
    _examIndex.clear();
    for (final exam in _exams) {
      _examIndex[exam.id] = exam;
    }
  }

  @override
  List<Exam> get exams {
    assert(_initialized, 'ExamService.exams accessed before init()');
    return _exams;
  }

  Future<File> _getExamsFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');
  }

  Future<List<Exam>> _loadExams() async {
    try {
      final file = await _getExamsFile();
      if (await file.exists()) {
        final contents = await file.readAsString();
        final jsonList = jsonDecode(contents) as List;
        return jsonList.map((json) => Exam.fromJson(json)).toList();
      }
    } catch (e, stackTrace) {
      logger.warning(
        'Failed to load exams from main file, trying backup',
        tag: 'ExamService',
        error: e,
        stackTrace: stackTrace,
      );
      try {
        final file = await _getExamsFile();
        final backupFile = File('${file.path}.bak');
        if (await backupFile.exists()) {
          final contents = await backupFile.readAsString();
          final jsonList = jsonDecode(contents) as List;
          logger.info('Successfully loaded exams from backup',
              tag: 'ExamService');
          return jsonList.map((json) => Exam.fromJson(json)).toList();
        }
      } catch (backupError) {
        logger.error(
          'Failed to load exams from backup',
          tag: 'ExamService',
          error: backupError,
        );
      }
    }
    return [];
  }

  Future<void> _saveExams() async {
    try {
      final file = await _getExamsFile();
      final jsonList = _exams.map((exam) => exam.toJson()).toList();
      final jsonContent = jsonEncode(jsonList);

      // Check available storage space before writing
      try {
        final directory = await getApplicationDocumentsDirectory();
        final stat = await directory.stat();
        // Note: FileStat doesn't provide free space directly, but we can check
        // if the write fails due to space issues and handle gracefully
        if (stat.size < 0) {
          logger.warning('Unable to check storage space', tag: 'ExamService');
        }
      } catch (e) {
        // Continue with save attempt even if we can't check space
        logger.debug('Storage check unavailable', tag: 'ExamService');
      }

      final tempFile = File('${file.path}.tmp');
      await tempFile.writeAsString(jsonContent);

      if (await file.exists()) {
        final backupFile = File('${file.path}.bak');
        try {
          await file.copy(backupFile.path);
          // Clean up old backup files (keep only most recent)
          await _cleanupOldBackups(file.path);
        } catch (e) {
          logger.warning('Failed to create exam backup',
              tag: 'ExamService', error: e);
        }
      }

      await tempFile.rename(file.path);
    } on FileSystemException catch (e) {
      // Handle storage-specific errors
      if (e.osError?.errorCode == 28 || e.message.contains('No space')) {
        logger.error(
          'Insufficient storage space to save exams',
          tag: 'ExamService',
          error: e,
        );
        throw StorageException.storageFull();
      }
      rethrow;
    } catch (e, stackTrace) {
      logger.error(
        'Failed to save exams - attempting recovery',
        tag: 'ExamService',
        error: e,
        stackTrace: stackTrace,
      );
      try {
        final file = await _getExamsFile();
        final backupFile = File('${file.path}.bak');
        if (await backupFile.exists() && !await file.exists()) {
          await backupFile.copy(file.path);
          logger.info('Restored exams from backup', tag: 'ExamService');
        }
      } catch (e) {
        logger.warning('Failed to restore exams from backup',
            tag: 'ExamService', error: e);
      }
      rethrow;
    }
  }

  /// Clean up old backup files, keeping only the most recent one.
  Future<void> _cleanupOldBackups(String mainFilePath) async {
    try {
      final directory = File(mainFilePath).parent;
      final baseName = mainFilePath.split('/').last.replaceAll('.json', '');

      // Find and remove any old numbered backup files (e.g., .bak.1, .bak.2)
      final files = await directory.list().toList();
      for (final entity in files) {
        if (entity is File) {
          final name = entity.path.split('/').last;
          if (name.startsWith(baseName) &&
              name.contains('.bak.') &&
              RegExp(r'\.bak\.\d+$').hasMatch(name)) {
            try {
              await entity.delete();
              logger.debug('Cleaned up old backup: $name', tag: 'ExamService');
            } catch (e) {
              // Ignore deletion failures for old backups
            }
          }
        }
      }
    } catch (e) {
      // Non-critical operation, log and continue
      logger.debug('Backup cleanup skipped', tag: 'ExamService');
    }
  }

  // CRUD Operations

  @override
  Future<void> createExam(Exam exam) async {
    await init();
    final snapshot = List<Exam>.of(_exams);
    _exams.add(exam);
    _examIndex[exam.id] = exam;
    _sortExams();
    try {
      await _saveExams();
    } catch (e) {
      _exams = snapshot;
      _rebuildIndex();
      rethrow;
    }
    await _notificationService.scheduleExamReminders(exam);
  }

  @override
  Future<void> updateExam(Exam exam) async {
    await init();
    final index = _exams.indexWhere((e) => e.id == exam.id);
    if (index != -1) {
      final snapshot = List<Exam>.of(_exams);
      _exams[index] = exam;
      _examIndex[exam.id] = exam;
      _sortExams();
      try {
        await _saveExams();
      } catch (e) {
        _exams = snapshot;
        _rebuildIndex();
        rethrow;
      }
      await _notificationService.scheduleExamReminders(exam);
    }
  }

  @override
  Future<void> deleteExam(String examId) async {
    await init();
    final snapshot = List<Exam>.of(_exams);
    _exams.removeWhere((e) => e.id == examId);
    _examIndex.remove(examId);
    try {
      await _saveExams();
    } catch (e) {
      _exams = snapshot;
      _rebuildIndex();
      rethrow;
    }
    await _notificationService.cancelExamReminders(examId);
  }

  /// Reorder exams by moving an exam from oldIndex to newIndex.
  /// This preserves the user's manual ordering.
  @override
  Future<void> reorderExam(int oldIndex, int newIndex) async {
    await init();
    if (oldIndex < 0 || oldIndex >= _exams.length) return;
    if (newIndex < 0 || newIndex > _exams.length) return;

    final exam = _exams.removeAt(oldIndex);
    // Adjust newIndex if moving down (after removal, indices shift)
    final adjustedIndex = newIndex > oldIndex ? newIndex - 1 : newIndex;
    _exams.insert(adjustedIndex.clamp(0, _exams.length), exam);
    await _saveExams();
  }

  /// Get exam by ID using O(1) index lookup.
  @override
  Exam? getExamById(String examId) {
    if (!_initialized) return null;
    return _examIndex[examId];
  }

  @override
  List<Exam> getAllExams() {
    if (!_initialized) return [];
    return List.from(_exams);
  }

  void _sortExams() {
    _exams.sort((a, b) {
      final aIsPast = a.isPast;
      final bIsPast = b.isPast;

      if (aIsPast && !bIsPast) return 1;
      if (!aIsPast && bIsPast) return -1;

      // Exams without dates sort after dated exams within their group
      if (a.examDate == null && b.examDate == null) return 0;
      if (a.examDate == null) return 1;
      if (b.examDate == null) return -1;

      return a.examDate!.compareTo(b.examDate!);
    });
  }

  // Analytics - Strict Multi-factor Preparedness Algorithm

  /// Strict multi-factor exam preparedness algorithm.
  ///
  /// Factors:
  /// - Coverage (25%): Have you studied all topics meaningfully (>= 5 questions)?
  /// - Mastery (35%): Confidence-adjusted accuracy with skeptical prior
  /// - Practice (25%): Total questions with slow exponential curve
  /// - Distribution (15%): How evenly are questions spread across topics?
  @override
  double getExamPreparedness(String examId) {
    final cached = _preparednessCache[examId];
    if (cached != null) return cached;

    final exam = getExamById(examId);
    if (exam == null) return 0.0;

    final adaptiveService = _adaptiveService;
    final subtopicCount = exam.subtopics.length;
    if (subtopicCount == 0) return 0.0;

    int topicsStudied = 0;
    int topicsWithMeaningfulPractice = 0; // >= 5 questions (stricter)
    double totalAdjustedAccuracy = 0.0;
    int totalQuestions = 0;
    int totalCorrect = 0;
    final questionCounts = <int>[];

    for (final subtopic in exam.subtopics) {
      final perf = adaptiveService.getPerformance(subtopic);
      if (perf != null && perf.totalQuestions > 0) {
        topicsStudied++;
        final n = perf.totalQuestions;
        questionCounts.add(n);
        totalQuestions += n;
        totalCorrect += perf.answerHistory.where((a) => a.isCorrect).length;

        if (n >= 5) {
          topicsWithMeaningfulPractice++;
        }

        // Confidence-adjusted accuracy with skeptical prior (0.4)
        const priorWeight = 10.0;
        const priorAccuracy = 0.4;
        final adjustedAccuracy =
            (perf.accuracy * n + priorAccuracy * priorWeight) /
                (n + priorWeight);
        totalAdjustedAccuracy += adjustedAccuracy;
      } else {
        questionCounts.add(0);
      }
    }

    // No studying done yet
    if (topicsStudied == 0) return 0.0;

    // 1. Coverage: % of topics with meaningful practice (>= 5 questions)
    final coverage = topicsWithMeaningfulPractice / subtopicCount;

    // 2. Mastery: Average confidence-adjusted accuracy
    final mastery = totalAdjustedAccuracy / topicsStudied;

    // 3. Practice: Total questions with slower exponential curve
    // Target: 30 questions per topic for near-full credit
    final targetQuestions = subtopicCount * 30;
    final practiceK =
        targetQuestions / 2.0; // ~63% at 15 per topic, ~86% at 30, ~95% at 45
    final practice = 1 - exp(-totalQuestions / practiceK);

    // 4. Distribution: How evenly spread are questions across topics?
    final distribution =
        _calculateDistributionScore(questionCounts, subtopicCount);

    // 5. Overall accuracy penalty if below 70%
    final overallAccuracy =
        totalQuestions > 0 ? totalCorrect / totalQuestions : 0.0;
    final accuracyMultiplier =
        overallAccuracy < 0.7 ? 0.8 + (overallAccuracy / 0.7) * 0.2 : 1.0;

    // Weighted combination with accuracy multiplier
    final rawScore = (coverage * 0.25 +
            mastery * 0.35 +
            practice * 0.25 +
            distribution * 0.15) *
        100;
    final score = (rawScore * accuracyMultiplier).clamp(0.0, 100.0);
    _preparednessCache[examId] = score;
    return score;
  }

  /// Calculate distribution score (0-1) based on how evenly questions are spread.
  /// Returns 1.0 for perfectly even distribution, lower for uneven.
  double _calculateDistributionScore(
      List<int> questionCounts, int totalTopics) {
    if (totalTopics <= 1) return 1.0;

    final nonZeroCounts = questionCounts.where((c) => c > 0).toList();
    if (nonZeroCounts.isEmpty) return 0.0;
    if (nonZeroCounts.length == 1) return 0.3; // Only one topic studied

    // Calculate mean and standard deviation
    final mean = nonZeroCounts.reduce((a, b) => a + b) / nonZeroCounts.length;
    if (mean == 0) return 0.0;

    final variance =
        nonZeroCounts.map((c) => pow(c - mean, 2)).reduce((a, b) => a + b) /
            nonZeroCounts.length;
    final stdDev = sqrt(variance);

    // Coefficient of variation (normalized std dev)
    final cv = stdDev / mean;

    // Convert CV to score: CV of 0 = 1.0, CV of 1 = 0.5, CV of 2 = 0.33, etc.
    final distributionScore = 1.0 / (1.0 + cv);

    // Also penalize if many topics haven't been studied at all
    final coveragePenalty = nonZeroCounts.length / totalTopics;

    return distributionScore * coveragePenalty;
  }

  /// Get preparedness score (0-100) for a single subtopic.
  ///
  /// Uses a strict multi-factor algorithm that accounts for:
  /// - Sample size confidence (prevents inflated scores from few questions)
  /// - Practice depth with slow diminishing returns curve
  /// - Performance stability (consistency between recent and overall)
  /// - Minimum question threshold before meaningful scores
  @override
  double getSubtopicPreparedness(String subtopic) {
    final cached = _subtopicPreparednessCache[subtopic];
    if (cached != null) return cached;

    final adaptiveService = _adaptiveService;
    final perf = adaptiveService.getPerformance(subtopic);

    if (perf == null || perf.totalQuestions == 0) return 0.0;

    final n = perf.totalQuestions;
    final rawAccuracy = perf.accuracy;

    // Minimum questions before any meaningful score (returns max 15% before this)
    const minQuestionsForScore = 5;
    if (n < minQuestionsForScore) {
      return (n / minQuestionsForScore) * 15.0;
    }

    // 1. Confidence-adjusted accuracy using stronger Bayesian prior
    // With few samples, we're very uncertain - pull hard toward prior of 40%
    // Prior of 40% (not 50%) makes it harder to achieve high scores early
    const priorWeight = 10.0; // Strong prior requiring more evidence
    const priorAccuracy = 0.4; // Skeptical prior
    final adjustedAccuracy =
        (rawAccuracy * n + priorAccuracy * priorWeight) / (n + priorWeight);

    // 2. Practice depth with slower exponential curve
    // Target: ~40 questions for near-full credit
    // Reaches ~39% at 10 questions, ~63% at 20, ~78% at 30, ~86% at 40
    const practiceK = 20.0;
    final practiceDepth = 1 - exp(-n / practiceK);

    // 3. Stability factor: penalize inconsistency more harshly
    final recentAccuracy = perf.recentAccuracy;
    final variance = (rawAccuracy - recentAccuracy).abs();
    final stability =
        1.0 - variance * 0.5; // Up to 50% penalty for inconsistency

    // 4. Streak penalty: if recent performance is declining, apply extra penalty
    final trendPenalty = recentAccuracy < rawAccuracy ? 0.9 : 1.0;

    // 5. Combine factors - require BOTH high accuracy AND substantial practice
    final mastery = adjustedAccuracy * stability * trendPenalty;

    // Weighted: Mastery 50%, Practice 40%, Confidence score 10%
    // Practice weighted higher to require more questions
    final confidenceScore = perf.confidenceScore.clamp(0.0, 1.0);
    final score =
        ((mastery * 0.50 + practiceDepth * 0.40 + confidenceScore * 0.10) * 100)
            .clamp(0.0, 100.0);
    _subtopicPreparednessCache[subtopic] = score;
    return score;
  }

  /// Invalidate cached preparedness scores for an exam and its subtopics.
  @override
  void invalidatePreparednessCache([String? examId]) {
    if (examId != null) {
      _preparednessCache.remove(examId);
      final exam = getExamById(examId);
      if (exam != null) {
        for (final subtopic in exam.subtopics) {
          _subtopicPreparednessCache.remove(subtopic);
        }
      }
    } else {
      _preparednessCache.clear();
      _subtopicPreparednessCache.clear();
    }
  }

  /// Record that a study session was completed for an exam.
  @override
  Future<void> recordStudySession(String examId) async {
    invalidatePreparednessCache(examId);
    final exam = getExamById(examId);
    if (exam == null) return;

    final updatedExam = exam.copyWith(
      lastStudiedAt: DateTime.now(),
    );

    await updateExam(updatedExam);
  }

  /// Clear all exams and caches (used during account deletion).
  @override
  Future<void> reset() async {
    _exams.clear();
    _examIndex.clear();
    _preparednessCache.clear();
    _subtopicPreparednessCache.clear();
    await _saveExams();
  }
}
