import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart' show compute;

import '../core/constants/prompts.dart';
import '../core/localization/translations.dart';
import '../core/services/exam/content_filter_service.dart';
import '../core/services/exam/gemini_cache_service.dart';
import '../core/services/platform/logger_service.dart';
import '../core/utils/app_exceptions.dart';
import '../core/utils/security_utils.dart';
import '../domain/entities/study_session_question.dart';
import '../domain/repositories/gemini_repository.dart';
import '../domain/repositories/study_session_repository.dart';
import 'study_session_question_model.dart';

/// Top-level function for isolate execution - filters inappropriate questions.
/// Must be top-level for use with compute(). Returns a new filtered list.
List<dynamic> _filterInappropriateQuestionsIsolate(List<dynamic> data) {
  return data.where((item) {
    if (item is! Map<String, dynamic>) return true;
    if (ContentFilterService.containsProfanity(
        item['question']?.toString() ?? '')) {
      return false;
    }
    if (ContentFilterService.containsProfanity(
        item['correctAnswer']?.toString() ?? '')) {
      return false;
    }
    final options = item['options'];
    if (options is List) {
      for (final opt in options) {
        if (ContentFilterService.containsProfanity(opt.toString())) {
          return false;
        }
      }
    }
    return true;
  }).toList();
}

/// Top-level function for isolate execution - repairs JSON escape sequences.
/// Must be top-level or static for use with compute().
String _repairJsonEscapesIsolate(String json) {
  final buffer = StringBuffer();
  for (int i = 0; i < json.length; i++) {
    final char = json[i];
    if (char == '\\' && i + 1 < json.length) {
      final next = json[i + 1];
      if (next == '\\') {
        buffer.write(char);
        buffer.write(next);
        i++;
      } else if (next == '"' || next == '/') {
        buffer.write(char);
        buffer.write(next);
        i++;
      } else if (next == 'u' && i + 5 < json.length) {
        final hex = json.substring(i + 2, i + 6);
        if (RegExp(r'^[0-9a-fA-F]{4}$').hasMatch(hex)) {
          buffer.write(json.substring(i, i + 6));
          i += 5;
        } else {
          buffer.write('\\\\');
        }
      } else if (next == 'b' ||
          next == 'f' ||
          next == 'n' ||
          next == 'r' ||
          next == 't') {
        buffer.write(char);
        buffer.write(next);
        i++;
      } else {
        buffer.write('\\\\');
      }
    } else {
      buffer.write(char);
    }
  }
  return buffer.toString();
}

class StudySessionRepositoryImpl implements StudySessionRepository {
  final IGeminiDataSource dataSource;
  final IGeminiCacheService _geminiCache;

  StudySessionRepositoryImpl(this.dataSource, this._geminiCache);

  @override
  Future<List<StudySessionQuestion>> generateStudySession(String prompt, {bool useThinking = false}) async {
    final response = await dataSource.generateStudySession(prompt, useThinking: useThinking);

    try {
      if (response.trim().isEmpty) {
        throw const ParseException('No response from AI service', code: 'empty_response');
      }

      final jsonString = _extractJsonFromResponse(response);
      final decoded = await _parseAndRepairJson(jsonString);
      var data = _extractDataArray(decoded);
      _shuffleQuestionOptions(data);
      data = await _filterInappropriateQuestions(data);

      final questions = _parseQuestionsSafely(data);

      // Cache only after successful parse — prevents poisoning cache
      // with unparseable responses that would block retries for 2 hours.
      if (questions.isNotEmpty) {
        unawaited(
          _geminiCache.setStudySession(prompt, response).catchError((e, stackTrace) {
            logger.warning(
              'Failed to save study session to cache',
              tag: 'StudySessionRepositoryImpl',
              error: e,
              stackTrace: stackTrace,
            );
          }),
        );
      }

      return questions;
    } catch (e) {
      // Evict potentially bad cached response so retry hits the API
      unawaited(_geminiCache.removeStudySession(prompt).catchError((_) {}));
      if (e is AppException) rethrow;
      throw ParseException(
        'Failed to parse AI response',
        originalError: e,
        code: 'parse_failed',
      );
    }
  }

  @override
  Future<List<StudySessionQuestion>> generateHookQuestions(String prompt) async {
    final response = await dataSource.generateHookQuestions(prompt);

    if (response.trim().isEmpty) {
      throw const ParseException('No response from AI service', code: 'empty_response');
    }

    final jsonString = _extractJsonFromResponse(response);
    final decoded = await _parseAndRepairJson(jsonString);
    var data = _extractDataArray(decoded);
    _shuffleQuestionOptions(data);
    data = await _filterInappropriateQuestions(data);
    return _parseQuestionsSafely(data);
  }

  /// Parses questions individually, skipping malformed ones instead of
  /// failing the entire batch. Only throws if ALL questions fail parsing.
  List<StudySessionQuestion> _parseQuestionsSafely(List<dynamic> data) {
    final questions = <StudySessionQuestion>[];
    for (final item in data.whereType<Map<String, dynamic>>()) {
      try {
        questions.add(StudySessionQuestionModel.fromJson(item));
      } catch (e) {
        final type = item['type']?.toString() ?? 'unknown';
        logger.warning(
          'Skipped malformed $type question: $e',
          tag: 'StudySessionRepositoryImpl',
        );
      }
    }
    if (questions.length < data.length) {
      final dropped = data.length - questions.length;
      final typeCounts = <String, int>{};
      for (final q in questions) {
        typeCounts[q.type.name] = (typeCounts[q.type.name] ?? 0) + 1;
      }
      logger.warning(
        'Dropped $dropped/${data.length} questions. Parsed types: $typeCounts',
        tag: 'StudySessionRepositoryImpl',
      );
    }
    if (questions.isEmpty && data.isNotEmpty) {
      throw const ParseException(
        'All questions failed to parse. Please try again.',
        code: 'all_questions_failed',
      );
    }
    return questions;
  }

  /// Extracts JSON string from raw AI response, handling refusal patterns
  /// and markdown wrapping.
  String _extractJsonFromResponse(String response) {
    // Check for common refusal patterns before parsing
    if (response.trim().toLowerCase().startsWith("i cannot") ||
        response.trim().toLowerCase().startsWith("i'm sorry")) {
      throw const ParseException(
          'Topic restricted or unclear. Please try a different topic.',
          code: 'topic_refused');
    }

    // Attempt to extract JSON array
    String jsonString = response;
    final startIndex = response.indexOf('[');
    final endIndex = response.lastIndexOf(']');

    if (startIndex != -1 && endIndex != -1 && startIndex < endIndex) {
      jsonString = response.substring(startIndex, endIndex + 1);
    } else {
      // Fallback: clean markdown if no array brackets found
      jsonString = response.replaceAll(RegExp(r'```json|```'), '').trim();
    }

    if (jsonString.isEmpty) {
      throw const ParseException('AI returned an empty or invalid format', code: 'empty_format');
    }

    return jsonString;
  }

  /// Parses JSON string, attempting repair for LaTeX escape issues on failure.
  Future<dynamic> _parseAndRepairJson(String jsonString) async {
    try {
      return jsonDecode(jsonString);
    } catch (e) {
      logger.warning(
        'JSON parse failed, attempting repair (likely LaTeX escaping issue)',
        tag: 'StudySessionRepositoryImpl',
        error: e,
      );
      // Use isolate for large strings (>10KB) to avoid UI jank
      final repairedJson = jsonString.length > 2000
          ? await compute(_repairJsonEscapesIsolate, jsonString)
          : _repairJsonEscapesIsolate(jsonString);
      try {
        final decoded = jsonDecode(repairedJson);
        logger.info('JSON repair successful', tag: 'StudySessionRepositoryImpl');
        return decoded;
      } catch (repairError) {
        // Attempt to salvage truncated JSON (e.g., maxTokens scenario)
        final salvaged = _salvageTruncatedJson(jsonString);
        if (salvaged != null) {
          try {
            final decoded = jsonDecode(salvaged);
            logger.info(
              'Salvaged truncated JSON response',
              tag: 'StudySessionRepositoryImpl',
            );
            return decoded;
          } catch (salvageError) {
            logger.warning(
              'Salvage attempt also failed',
              tag: 'StudySessionRepositoryImpl',
              error: salvageError,
            );
          }
        }
        logger.error(
          'JSON repair also failed',
          tag: 'StudySessionRepositoryImpl',
          error: repairError,
        );
        throw ParseException(
          'Failed to parse AI JSON response after repair attempts',
          originalError: repairError,
          code: 'json_parse_failed',
        );
      }
    }
  }

  /// Attempts to recover a valid JSON array from a truncated response
  /// by finding the last complete object and closing the array.
  String? _salvageTruncatedJson(String jsonString) {
    final startIndex = jsonString.indexOf('[');
    if (startIndex == -1) return null;

    // Find the last complete JSON object (ends with '}' followed by ',' or whitespace)
    final lastComplete = jsonString.lastIndexOf(RegExp(r'\}\s*,'));
    if (lastComplete == -1) {
      // Try without trailing comma (single complete object)
      final lastObject = jsonString.lastIndexOf('}');
      if (lastObject == -1 || lastObject <= startIndex) return null;
      return '${jsonString.substring(startIndex, lastObject + 1)}]';
    }

    return '${jsonString.substring(startIndex, lastComplete + 1)}]';
  }

  /// Extracts a list of question data from the decoded JSON, handling
  /// both array and object (with "questions" key) formats.
  List<dynamic> _extractDataArray(dynamic decoded) {
    List<dynamic> data;
    if (decoded is List) {
      data = decoded;
    } else if (decoded is Map &&
        decoded.containsKey('questions') &&
        decoded['questions'] is List) {
      data = decoded['questions'];
    } else if (decoded is Map) {
      data = [decoded];
    } else {
      throw const ParseException(
          'AI returned an invalid format (structure mismatch)',
          code: 'structure_mismatch');
    }

    if (data.isEmpty) {
      logger.warning('AI returned empty question array',
          tag: 'StudySessionRepositoryImpl');
      throw const ParseException(
          'No questions generated. Please try a more specific topic.',
          code: 'no_questions');
    }

    return data;
  }

  /// Removes questions containing profanity or slurs in question text or options.
  /// Uses an isolate for large batches (>20) to avoid blocking the main thread.
  Future<List<dynamic>> _filterInappropriateQuestions(List<dynamic> data) async {
    final before = data.length;
    List<dynamic> filtered;
    if (data.length > 20) {
      filtered = await compute(_filterInappropriateQuestionsIsolate, data);
    } else {
      filtered = _filterInappropriateQuestionsIsolate(data);
    }
    final removed = before - filtered.length;
    if (removed > 0) {
      logger.warning(
        'Filtered $removed question(s) containing inappropriate content',
        tag: 'StudySessionRepositoryImpl',
      );
    }
    return filtered;
  }

  /// Shuffles answer options for multiple-choice and multiple-answer questions,
  /// remapping correctIndex/correctIndices to match the new order.
  void _shuffleQuestionOptions(List<dynamic> data) {
    final random = Random();
    for (final item in data) {
      if (item is! Map<String, dynamic>) continue;

      final type =
          item['type']?.toString().toLowerCase() ?? 'multiple_choice';
      if (type == 'written' || type == 'written_answer') continue;
      if (type == 'matching' || type == 'ordering') continue;
      if (item['options'] is! List) continue;

      final List<dynamic> options = item['options'];
      final correctIndices = item['correctIndices'];

      if (type == 'multiple_answer' &&
          correctIndices is List &&
          correctIndices.isNotEmpty) {
        _shuffleMultiAnswerOptions(item, options, correctIndices, random);
      } else {
        _shuffleSingleAnswerOptions(item, options, random);
      }
    }
  }

  void _shuffleMultiAnswerOptions(Map<String, dynamic> item,
      List<dynamic> options, List<dynamic> correctIndices, Random random) {
    final indexedOptions =
        List.generate(options.length, (i) => MapEntry(i, options[i]));
    final correctOriginalIndices = <int>{};
    for (final i in correctIndices) {
      if (i is num) {
        final idx = i.toInt();
        if (idx >= 0 && idx < options.length) {
          correctOriginalIndices.add(idx);
        }
      }
    }
    indexedOptions.shuffle(random);

    final newCorrectIndices = <int>[];
    for (int newIdx = 0; newIdx < indexedOptions.length; newIdx++) {
      final originalIdx = indexedOptions[newIdx].key;
      options[newIdx] = indexedOptions[newIdx].value;
      if (correctOriginalIndices.contains(originalIdx)) {
        newCorrectIndices.add(newIdx);
      }
    }
    item['correctIndices'] = newCorrectIndices;
  }

  void _shuffleSingleAnswerOptions(
      Map<String, dynamic> item, List<dynamic> options, Random random) {
    final correctIndex = item['correctIndex'];
    if (correctIndex is! int ||
        correctIndex < 0 ||
        correctIndex >= options.length) {
      return;
    }

    final indexedOptions =
        List.generate(options.length, (i) => MapEntry(i, options[i]));
    indexedOptions.shuffle(random);

    int newCorrectIndex = -1;
    for (int newIdx = 0; newIdx < indexedOptions.length; newIdx++) {
      options[newIdx] = indexedOptions[newIdx].value;
      if (indexedOptions[newIdx].key == correctIndex) {
        newCorrectIndex = newIdx;
      }
    }
    item['correctIndex'] = newCorrectIndex;
  }

  @override
  Future<String> getSolution(
      String question, String answer, String language) async {
    // Check persistent cache first (solutions cached for 30 days)
    final cached = await _geminiCache.getSolution(question, answer, language);
    if (cached != null) {
      logger.debug('Solution cache hit', tag: 'StudySessionRepositoryImpl');
      return cached;
    }

    // SECURITY: Sanitize inputs to prevent prompt injection
    final safeQuestion = SecurityUtils.sanitizeForPrompt(question);
    final safeAnswer = SecurityUtils.sanitizeForPrompt(answer);

    // Convert language code to full name for better AI understanding
    final languageName = AppLanguage.fromCode(language).englishName;

    final prompt = Prompts.solutionExplanation(
      question: safeQuestion,
      answer: safeAnswer,
      languageName: languageName,
    );
    final response = await dataSource.generateText(prompt);

    // Cache the solution (async with error logging)
    unawaited(
      _geminiCache
          .setSolution(question, answer, language, response)
          .catchError((e, stackTrace) {
        logger.warning(
          'Failed to save solution to cache',
          tag: 'StudySessionRepositoryImpl',
          error: e,
          stackTrace: stackTrace,
        );
      }),
    );

    return response;
  }

  @override
  Future<List<Map<String, dynamic>>> analyzeStudySession(String topic,
      List<StudySessionQuestion> questions, List<int> userAnswers) async {
    // Perform local analysis using the subtopic field from questions
    final Map<String, List<bool>> subtopicStats = {};

    // Pre-populate keys from the topic string (using pipe separator for multiple topics)
    if (topic.contains('|')) {
      final expectedTopics =
          topic.split('|').map((e) => e.trim()).where((e) => e.isNotEmpty);
      for (final t in expectedTopics) {
        subtopicStats[t] = [];
      }
    }

    for (int i = 0; i < questions.length && i < userAnswers.length; i++) {
      final q = questions[i];
      // userAnswers stores 0 for correct, -1 for incorrect for all question types
      final isCorrect = userAnswers[i] == 0;

      if (!subtopicStats.containsKey(q.subtopic)) {
        subtopicStats[q.subtopic] = [];
      }
      subtopicStats[q.subtopic]?.add(isCorrect);
    }

    return subtopicStats.entries.map((entry) {
      final total = entry.value.length;
      final correct = entry.value.where((v) => v).length;
      final score = total > 0 ? (correct / total * 100).round() : 0;
      return {
        'subtopic': entry.key,
        'score': score,
      };
    }).toList();
  }

  @override
  Future<void> invalidateSession(String prompt) async {
    unawaited(
      _geminiCache.removeStudySession(prompt).catchError((e, stackTrace) {
        logger.warning('Failed to evict session cache',
            tag: 'StudySessionRepositoryImpl', error: e, stackTrace: stackTrace);
      }),
    );
  }
}
