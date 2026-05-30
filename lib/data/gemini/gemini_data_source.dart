import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../../core/config/secure_config.dart';
import '../../core/constants/constants.dart';
import '../../core/constants/prompts.dart';
import '../../core/localization/translations.dart';
import '../../core/services/exam/gemini_cache_service.dart';
import '../../core/services/platform/connectivity_service.dart';
import '../../core/services/platform/logger_service.dart';
import '../../core/utils/app_exceptions.dart';
import '../../domain/repositories/gemini_repository.dart';

part 'gemini_extractors.dart';
part 'gemini_retry_handler.dart';

/// Base class holding shared Gemini model fields and precondition checks.
///
/// Subclassed by [GeminiDataSource] which mixes in retry, extraction, and proxy logic.
abstract class _GeminiDataSourceBase {
  late final GenerativeModel _model;
  late final GenerativeModel _textModel;
  late final GenerativeModel _backupModel;
  late final GenerativeModel _backupTextModel;
  late final GenerativeModel _hookModel;
  late final GenerativeModel _backupHookModel;
  late final GenerativeModel _thinkingModel;
  late final GenerativeModel _backupThinkingModel;
  final IGeminiCacheService _geminiCache;
  final IConnectivityService _connectivity;

  /// JSON schema for structured question generation output.
  /// Constrains Gemini's output space for faster generation (~49% speedup).
  static final _questionArraySchema = Schema.array(
    items: Schema.object(
      properties: {
        'type': Schema.enumString(
          enumValues: [
            'multiple_choice',
            'multiple_answer',
            'written',
            'true_false',
            'ordering',
            'matching',
            'fill_in_blank',
          ],
          description: 'The question type.',
        ),
        'question': Schema.string(
          description: 'The question text.',
        ),
        'options': Schema.array(
          items: Schema.string(),
          description:
              'Answer options. For ordering: shuffled items. For matching: shuffled definitions only.',
        ),
        'correctIndex': Schema.integer(
          description:
              'Index (0-based) of the correct option in the options array.',
        ),
        'correctIndices': Schema.array(
          items: Schema.integer(),
          description:
              'For multiple_answer: indices of all correct options. '
              'For ordering: correctIndices[i] = index in options where the item at orderedItems[i] appears.',
        ),
        'subtopic': Schema.string(
          description: 'Must be exactly one of the subtopics listed in the prompt.',
        ),
        'correctAnswer': Schema.string(
          description:
              'For written and fill_in_blank: the correct answer text (1-5 words).',
        ),
        'acceptableKeywords': Schema.array(
          items: Schema.string(),
          description:
              'For written and fill_in_blank: 3-6 lowercase keywords for answer matching.',
        ),
        'matchPairs': Schema.array(
          items: Schema.object(
            properties: {
              'term': Schema.string(
                description:
                    'A single concept or term name only. Do NOT include the definition here.',
              ),
              'definition': Schema.string(
                description:
                    'The definition or description that matches this term. Must be a separate value from term.',
              ),
            },
          ),
          description:
              'For matching questions only. Each pair MUST have both "term" and "definition" as separate fields. 3-5 pairs.',
        ),
        'orderedItems': Schema.array(
          items: Schema.string(),
          description:
              'For ordering questions only. Items in their correct order. Must contain 4-6 items.',
        ),
        'cognitiveLevel': Schema.enumString(
          enumValues: [
            'remember',
            'understand',
            'apply',
            'analyze',
            'evaluate',
            'create',
          ],
          description:
              "Bloom's taxonomy level this question targets.",
        ),
        'misconceptionAddressed': Schema.string(
          description:
              'The common student misconception that the distractors are designed to reveal.',
        ),
      },
      requiredProperties: [
        'type',
        'question',
        'options',
        'correctIndex',
        'subtopic',
      ],
    ),
  );

  /// GenerationConfig override for non-question JSON calls (exam extraction).
  static final _jsonOnlyConfig = GenerationConfig(
    responseMimeType: 'application/json',
    maxOutputTokens: 4096,
  );

  _GeminiDataSourceBase({
    required IGeminiCacheService geminiCache,
    required IConnectivityService connectivity,
  })  : _geminiCache = geminiCache,
        _connectivity = connectivity;

  /// Checks connectivity and rate limits before making an API request.
  /// Throws [Exception] with a user-friendly message if preconditions fail.
  ///
  /// Uses cached connectivity state (updated every 10s by ConnectivityService)
  /// to avoid a blocking DNS lookup on every API call.
  Future<void> _checkPreconditions(String operationName) async {
    final isConnected =
        _connectivity.lastKnownState ?? await _connectivity.hasInternetConnection();
    if (!isConnected) {
      logger.warning('No connectivity for $operationName',
          tag: 'GeminiDataSource');
      throw NetworkException.noConnection();
    }

  }

  /// Abstract hook for proxy fallback to call the full generateStudySession.
  Future<String> generateStudySession(String prompt, {bool useThinking = false});
}

/// Data source for Gemini API interactions via Firebase AI (Google AI).
///
/// Primary: gemini-3.1-flash-lite (fastest, best instruction following)
/// Backup: gemini-2.5-flash-lite (cheaper but more verbose)
/// Temperature: 1.0 (Google-recommended default for Gemini 3 series)
/// Free tier: Available with rate limits
class GeminiDataSource extends _GeminiDataSourceBase
    with _GeminiRetryHandler, _GeminiExtractors
    implements IGeminiDataSource {

  GeminiDataSource({
    required super.geminiCache,
    required super.connectivity,
  }) {
    final safetySettings = <SafetySetting>[
      SafetySetting(HarmCategory.dangerousContent, HarmBlockThreshold.medium),
      SafetySetting(HarmCategory.harassment, HarmBlockThreshold.low),
      SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.low),
      SafetySetting(HarmCategory.sexuallyExplicit, HarmBlockThreshold.low),
    ];

    const apiKey = SecureConfig.geminiApiKey;

    _model = GenerativeModel(
      model: AppConstants.geminiModel,
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: _GeminiDataSourceBase._questionArraySchema,
        maxOutputTokens: AppConstants.maxQuestionOutputTokens,
        temperature: 1.0,
      ),
      safetySettings: safetySettings,
    );
    _textModel = GenerativeModel(
      model: AppConstants.geminiModel,
      apiKey: apiKey,
      safetySettings: safetySettings,
    );
    _backupModel = GenerativeModel(
      model: AppConstants.geminiBackupModel,
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: _GeminiDataSourceBase._questionArraySchema,
        maxOutputTokens: AppConstants.maxQuestionOutputTokens,
        temperature: 1.0,
      ),
      safetySettings: safetySettings,
    );
    _backupTextModel = GenerativeModel(
      model: AppConstants.geminiBackupModel,
      apiKey: apiKey,
      safetySettings: safetySettings,
    );
    _hookModel = GenerativeModel(
      model: AppConstants.geminiModel,
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: _GeminiDataSourceBase._questionArraySchema,
        maxOutputTokens: AppConstants.hookMaxOutputTokens,
        temperature: AppConstants.hookTemperature,
      ),
      safetySettings: safetySettings,
    );
    _backupHookModel = GenerativeModel(
      model: AppConstants.geminiBackupModel,
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: _GeminiDataSourceBase._questionArraySchema,
        maxOutputTokens: AppConstants.hookMaxOutputTokens,
        temperature: AppConstants.hookTemperature,
      ),
      safetySettings: safetySettings,
    );
    _thinkingModel = _model;
    _backupThinkingModel = _backupModel;
  }

  /// Generate study session questions with automatic retry on transient failures.
  /// Uses persistent GeminiCacheService to prevent duplicate API calls.
  @override
  Future<String> generateStudySession(String prompt, {bool useThinking = false}) async {
    // Check persistent cache (survives app restarts)
    final cached = await _geminiCache.getStudySession(prompt);
    if (cached != null) {
      logger.debug('Persistent cache hit for study session',
          tag: 'GeminiDataSource');
      return cached;
    }

    // Generate and cache result with timeout
    final response = await _executeWithRetry(
      () => _generateStudySessionInternal(prompt, useThinking: useThinking),
      'study session',
      fallbackRequest: () => _generateStudySessionInternal(prompt, useBackup: true, useThinking: useThinking),
    ).timeout(
      AppConstants.totalApiTimeout,
      onTimeout: () => throw NetworkException.timeout(),
    );

    // Cache write moved to StudySessionRepositoryImpl — only cache after
    // successful parsing to prevent poisoning cache with unparseable responses.

    return response;
  }

  /// Generate hook mini app questions with a lightweight model config.
  ///
  /// Uses lower temperature and token cap for faster generation.
  /// No caching — hook questions are one-off onboarding content.
  /// Retries with backup model on transient failures.
  @override
  Future<String> generateHookQuestions(String prompt) async {
    return _executeWithRetry(
      () => _generateHookQuestionsInternal(prompt),
      'hook generation',
      fallbackRequest: () => _generateHookQuestionsInternal(prompt, useBackup: true),
    ).timeout(
      AppConstants.hookGenerationTimeout,
      onTimeout: () => throw NetworkException.timeout(),
    );
  }

  Future<String> _generateHookQuestionsInternal(String prompt, {bool useBackup = false}) async {
    await _checkPreconditions('hook generation');
    try {
      final model = useBackup ? _backupHookModel : _hookModel;
      final timeout = useBackup ? AppConstants.singleRequestTimeout : AppConstants.primaryModelTimeout;
      logger.debug('Generating hook questions${useBackup ? ' (backup model)' : ''}',
          tag: 'GeminiDataSource');
      final content = [Content.text(prompt)];
      final response = await model.generateContent(content).timeout(
        timeout,
        onTimeout: () => throw NetworkException.timeout(),
      );
      _validateResponse(response, 'hook generation');
      logger.debug('Hook questions generated successfully${useBackup ? ' (backup model)' : ''}',
          tag: 'GeminiDataSource');
      return response.text ?? '';
    } finally {
    }
  }

  Future<String> _generateStudySessionInternal(
    String prompt, {
    bool useBackup = false,
    bool useThinking = false,
  }) async {
    await _checkPreconditions('study session');
    try {
      final GenerativeModel model;
      if (useThinking) {
        model = useBackup ? _backupThinkingModel : _thinkingModel;
      } else {
        model = useBackup ? _backupModel : _model;
      }
      final timeout = useThinking
          ? AppConstants.thinkingModelTimeout
          : useBackup
              ? AppConstants.singleRequestTimeout
              : AppConstants.primaryModelTimeout;
      final suffix = [
        if (useBackup) 'backup',
        if (useThinking) 'thinking',
      ].join(', ');
      logger.debug('Generating study session${suffix.isNotEmpty ? ' ($suffix)' : ''}', tag: 'GeminiDataSource');
      final content = [Content.text(prompt)];
      final response = await model.generateContent(content).timeout(
        timeout,
        onTimeout: () => throw NetworkException.timeout(),
      );
      _validateResponse(response, 'study session');
      logger.debug('Study session generated successfully${suffix.isNotEmpty ? ' ($suffix)' : ''}',
          tag: 'GeminiDataSource');
      return response.text ?? '';
    } finally {
    }
  }

  /// Generate text response with automatic retry on transient failures.
  @override
  Future<String> generateText(String prompt) async {
    return _executeWithRetry(
      () => _generateTextInternal(prompt),
      'text generation',
      fallbackRequest: () => _generateTextInternal(prompt, useBackup: true),
    ).timeout(
      AppConstants.totalApiTimeout,
      onTimeout: () => throw NetworkException.timeout(),
    );
  }

  Future<String> _generateTextInternal(String prompt, {bool useBackup = false}) async {
    await _checkPreconditions('text generation');
    try {
      final model = useBackup ? _backupTextModel : _textModel;
      final timeout = useBackup ? AppConstants.singleRequestTimeout : AppConstants.primaryModelTimeout;
      logger.debug('Generating text${useBackup ? ' (backup model)' : ''}', tag: 'GeminiDataSource');
      final content = [Content.text(prompt)];
      final response = await model.generateContent(content).timeout(
        timeout,
        onTimeout: () => throw NetworkException.timeout(),
      );
      _validateResponse(response, 'text generation');
      return response.text ?? '';
    } finally {
    }
  }

  /// Generate study topics from an exam name.
  ///
  /// Returns a list of up to 5 topic strings suitable for the exam.
  @override
  Future<List<String>> generateTopicsForExam(
      String examName, String language) async {
    await _checkPreconditions('topic generation');
    try {
      final languageName = AppLanguage.fromCode(language).englishName;
      final prompt =
          Prompts.generateTopicsFromExamName(examName, languageName);
      final content = [Content.text(prompt)];

      GenerateContentResponse response;
      try {
        response = await _textModel
            .generateContent(content, generationConfig: _GeminiDataSourceBase._jsonOnlyConfig)
            .timeout(AppConstants.singleRequestTimeout,
                onTimeout: () => throw NetworkException.timeout());
      } catch (e) {
        if (_isOverloadError(e)) {
          logger.info(
            'Primary model overloaded for topic generation, falling back to ${AppConstants.geminiBackupModel}',
            tag: 'GeminiDataSource',
          );
          response = await _backupTextModel
              .generateContent(content, generationConfig: _GeminiDataSourceBase._jsonOnlyConfig)
              .timeout(AppConstants.singleRequestTimeout,
                  onTimeout: () => throw NetworkException.timeout());
        } else {
          rethrow;
        }
      }

      _validateResponse(response, 'topic generation');
      final text = response.text ?? '';
      late final Map<String, dynamic> json;
      try {
        json = jsonDecode(text) as Map<String, dynamic>;
      } catch (e) {
        throw ParseException.json(e);
      }
      final topicsRaw = json['topics'];
      if (topicsRaw is! List) {
        throw GenerationException.invalidResponse();
      }
      final topics = topicsRaw
          .map((e) => e.toString().trim())
          .where((t) => t.isNotEmpty)
          .toList();
      return topics;
    } finally {
    }
  }
}
