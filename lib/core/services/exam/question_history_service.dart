import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../services/platform/logger_service.dart';
import '../../utils/security_utils.dart';

/// Tracks recently generated questions per exam/roadmap context to avoid
/// cross-session repetition.
///
/// Keyed by context (examId, roadmapId:subtopicId, or topic hash).
/// Stores a ring buffer of question texts per key with TTL-based expiry.
abstract class IQuestionHistoryService {
  /// Returns excluded question texts for the given context key.
  List<String> getExcludedQuestions(String contextKey);

  /// Records new question texts for the given context key.
  void recordQuestions(String contextKey, List<String> questionTexts);

  /// Builds a context key from exam/roadmap identifiers.
  /// Falls back to a hash of sorted subtopics for free-form sessions.
  static String buildContextKey({
    String? examId,
    String? roadmapId,
    String? subtopicId,
    List<String>? subtopics,
  }) {
    if (examId != null) return 'exam:$examId';
    if (roadmapId != null && subtopicId != null) {
      return 'roadmap:$roadmapId:$subtopicId';
    }
    if (subtopics != null && subtopics.isNotEmpty) {
      final sorted = [...subtopics]..sort();
      return 'topics:${sorted.join('|').hashCode.toRadixString(36)}';
    }
    return 'default';
  }

  Future<void> init();
  void dispose();
}

/// Persists question history to a JSON file with ring buffer and TTL.
class QuestionHistoryService implements IQuestionHistoryService {
  static const String _fileName = 'binge_study_question_history.json';
  static const int _maxQuestionsPerKey = 100;
  static const int _maxTruncatedLength = 60;
  static const int _maxKeys = 50;
  static const Duration _ttl = Duration(days: 7);

  final Map<String, _ContextHistory> _history = {};
  bool _isDirty = false;

  @override
  Future<void> init() async {
    try {
      final file = await _getFile();
      final contents = await SecurityUtils.safeReadFile(file);
      if (contents == null || contents.isEmpty) return;

      final decoded = jsonDecode(contents);
      if (decoded is! Map<String, dynamic>) return;

      final entries = decoded['entries'];
      if (entries is! Map<String, dynamic>) return;

      final now = DateTime.now();
      for (final entry in entries.entries) {
        final data = entry.value;
        if (data is! Map<String, dynamic>) continue;
        final history = _ContextHistory.fromJson(data);
        // Skip expired entries
        if (now.difference(history.lastUpdated) <= _ttl) {
          _history[entry.key] = history;
        }
      }
    } catch (e) {
      logger.warning('Failed to load question history: $e',
          tag: 'QuestionHistoryService');
    }
  }

  @override
  List<String> getExcludedQuestions(String contextKey) {
    final history = _history[contextKey];
    if (history == null) return const [];

    // Check TTL
    if (DateTime.now().difference(history.lastUpdated) > _ttl) {
      _history.remove(contextKey);
      _isDirty = true;
      _scheduleSave();
      return const [];
    }

    return history.questions;
  }

  @override
  void recordQuestions(String contextKey, List<String> questionTexts) {
    if (questionTexts.isEmpty) return;

    final truncated = questionTexts
        .map((q) => q.length > _maxTruncatedLength
            ? q.substring(0, _maxTruncatedLength)
            : q)
        .toList();

    final existing = _history[contextKey];
    if (existing != null) {
      existing.questions.addAll(truncated);
      // Trim to ring buffer size
      if (existing.questions.length > _maxQuestionsPerKey) {
        existing.questions.removeRange(
            0, existing.questions.length - _maxQuestionsPerKey);
      }
      existing.lastUpdated = DateTime.now();
    } else {
      // Evict oldest if at max keys
      if (_history.length >= _maxKeys) {
        _evictOldest();
      }
      _history[contextKey] = _ContextHistory(
        questions: truncated,
        lastUpdated: DateTime.now(),
      );
    }

    _isDirty = true;
    _scheduleSave();
  }

  @override
  void dispose() {
    if (_isDirty) {
      _saveSync();
    }
  }

  void _evictOldest() {
    if (_history.isEmpty) return;
    String? oldestKey;
    DateTime? oldestDate;
    for (final entry in _history.entries) {
      if (oldestDate == null || entry.value.lastUpdated.isBefore(oldestDate)) {
        oldestKey = entry.key;
        oldestDate = entry.value.lastUpdated;
      }
    }
    if (oldestKey != null) _history.remove(oldestKey);
  }

  // Debounced save
  bool _savePending = false;

  void _scheduleSave() {
    if (_savePending) return;
    _savePending = true;
    Future.delayed(const Duration(milliseconds: 500), () {
      _savePending = false;
      if (_isDirty) _save();
    });
  }

  Future<void> _save() async {
    _isDirty = false;
    try {
      final file = await _getFile();
      final json = jsonEncode({
        'entries': _history.map((k, v) => MapEntry(k, v.toJson())),
      });
      await SecurityUtils.atomicWriteFile(file, json);
    } catch (e) {
      logger.warning('Failed to save question history: $e',
          tag: 'QuestionHistoryService');
      _isDirty = true; // Retry next time
    }
  }

  void _saveSync() {
    try {
      final dir = _cachedDir;
      if (dir == null) return;
      final file = File('${dir.path}/$_fileName');
      final json = jsonEncode({
        'entries': _history.map((k, v) => MapEntry(k, v.toJson())),
      });
      file.writeAsStringSync(json);
    } catch (_) {}
  }

  Directory? _cachedDir;

  Future<File> _getFile() async {
    _cachedDir ??= await getApplicationDocumentsDirectory();
    return File('${_cachedDir!.path}/$_fileName');
  }
}

class _ContextHistory {
  final List<String> questions;
  DateTime lastUpdated;

  _ContextHistory({
    required this.questions,
    required this.lastUpdated,
  });

  factory _ContextHistory.fromJson(Map<String, dynamic> json) {
    return _ContextHistory(
      questions: (json['questions'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      lastUpdated: DateTime.tryParse(json['lastUpdated']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'questions': questions,
        'lastUpdated': lastUpdated.toIso8601String(),
      };
}
