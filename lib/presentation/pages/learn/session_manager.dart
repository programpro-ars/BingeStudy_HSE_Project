import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../core/constants/constants.dart';
import '../../../core/services/platform/logger_service.dart';
import '../../../core/services/platform/platform_facade.dart';
import '../../../core/services/review/srs_service.dart';
import '../../../core/utils/app_exceptions.dart';
import '../../../core/utils/failure_messages.dart';
import '../../../domain/entities/exam.dart';
import '../../../domain/entities/review_card.dart';
import '../../../domain/entities/roadmap.dart';
import '../../../domain/entities/study_session_question.dart';
import '../../../domain/services/flow_state_detector.dart';
import '../../../domain/services/question_interleaver.dart';
import '../../../domain/usecases/generate_study_session_usecase.dart';
import 'learn_page_state.dart';

/// Manages study session lifecycle: starting regular, exam, and roadmap sessions.
///
/// Extracted from [LearnPageController] to reduce its size and isolate
/// session-start logic.
class SessionManager {
  final GenerateStudySessionUseCase _generateSession;
  final LearnPageState Function() _getState;
  final void Function(LearnPageState) _setState;
  final bool Function() _checkDisposed;
  final VoidCallback _notifyQuizState;
  final String Function() _getDifficulty;
  final String language;
  final Exam? examContext;
  final RoadmapStudyContext? roadmapContext;
  final TextEditingController topicController;

  // Injected services
  final IConnectivityService _connectivityService;
  final ISRSService _srsService;
  final int Function() _getSessionGeneration;

  /// Called after the initial question batch is loaded and displayed.
  /// Used to trigger eager prefetch of the next batch.
  final Future<void> Function()? onInitialLoadComplete;

  /// Optional flow state getter from AnswerProcessor for smart interleaving.
  FlowState Function()? getFlowState;

  /// Review cards not yet interleaved, available for subsequent batches.
  List<ReviewCard> remainingReviewCards = [];

  SessionManager({
    required GenerateStudySessionUseCase generateSession,
    required LearnPageState Function() getState,
    required void Function(LearnPageState) setState,
    required bool Function() checkDisposed,
    required VoidCallback notifyQuizState,
    required String Function() getDifficulty,
    required this.language,
    required this.topicController,
    required IConnectivityService connectivityService,
    required ISRSService srsService,
    required int Function() getSessionGeneration,
    this.examContext,
    this.roadmapContext,
    this.onInitialLoadComplete,
  })  : _generateSession = generateSession,
        _getState = getState,
        _setState = setState,
        _checkDisposed = checkDisposed,
        _notifyQuizState = notifyQuizState,
        _getDifficulty = getDifficulty,
        _connectivityService = connectivityService,
        _srsService = srsService,
        _getSessionGeneration = getSessionGeneration;

  LearnPageState get state => _getState();
  bool get isDisposed => _checkDisposed();

  /// Reset session-scoped state between study sessions.
  void resetSessionState() {
    remainingReviewCards = [];
  }

  void _update(LearnPageState s) => _setState(s);

  static final _dedupPunctuation = RegExp(r'[\p{P}\p{S}]', unicode: true);
  static final _dedupWhitespace = RegExp(r'\s+');

  static String _normalizeForDedup(String text) {
    return text
        .toLowerCase()
        .replaceAll(_dedupPunctuation, '')
        .replaceAll(_dedupWhitespace, ' ')
        .trim();
  }

  static final _wordBoundary = RegExp(r'[\s,;:\-/.()\[\]{}]');

  /// Word-boundary-aware topic match: checks that the shorter string appears
  /// as a complete word/phrase within the longer string (not as a substring
  /// of an unrelated word). Prevents false positives like "Art" ≠ "Heart".
  static bool _topicMatchesAny(String cardSubtopic, Set<String> activeTopics) {
    for (final topic in activeTopics) {
      if (cardSubtopic == topic) return true;
      // Check if shorter appears as a whole-word match in longer
      if (topic.length > 3 && _containsAsWord(cardSubtopic, topic)) return true;
      if (cardSubtopic.length > 3 && _containsAsWord(topic, cardSubtopic)) return true;
    }
    return false;
  }

  /// Returns true if [word] appears in [text] at a word boundary
  /// (start/end of string, or bordered by whitespace/punctuation).
  static bool _containsAsWord(String text, String word) {
    int start = 0;
    while (true) {
      final idx = text.indexOf(word, start);
      if (idx == -1) return false;
      final before = idx == 0 || _wordBoundary.hasMatch(text[idx - 1]);
      final afterIdx = idx + word.length;
      final after = afterIdx >= text.length || _wordBoundary.hasMatch(text[afterIdx]);
      if (before && after) return true;
      start = idx + 1;
    }
  }

  /// Fetch due review cards, interleave into [questions], and store the rest.
  List<StudySessionQuestion> _interleaveReviewCards(
    List<StudySessionQuestion> questions, {
    bool isFirstBatch = false,
  }) {
    try {
      var dueCards = _srsService.getDueCards(examId: examContext?.id);
      if (dueCards.isEmpty) return questions;

      // For free-form sessions (no exam), exclude exam-specific cards.
      // getDueCards(examId: null) returns ALL due cards; we only want
      // cards that were also created in free-form sessions.
      if (examContext == null) {
        dueCards = dueCards.where((c) => c.examId == null).toList();
        if (dueCards.isEmpty) return questions;
      }

      final overdueCount = _srsService.getOverdueCount(examId: examContext?.id);
      final flowState = getFlowState?.call() ?? FlowState.neutral;

      final reviewCount = QuestionInterleaver.reviewCountForBatch(
        totalDueCards: dueCards.length,
        batchSize: questions.length,
        overdueCount: overdueCount,
        flowState: flowState,
      );

      // Convert and dedup against new questions
      final existingNormalized =
          questions.map((q) => _normalizeForDedup(q.question)).toSet();

      // Filter review cards by active topics to prevent cross-topic
      // contamination (e.g. Finance cards leaking into История России session).
      // For exam sessions, use exam subtopics; for free-form, use active topics.
      final activeTopicSet = examContext != null
          ? examContext!.subtopics.map((t) => t.toLowerCase()).toSet()
          : state.difficulty.activeTopics
              .map((t) => t.toLowerCase())
              .toSet();

      final reviewQuestions = <StudySessionQuestion>[];
      final usedCards = <ReviewCard>[];

      for (final card in dueCards) {
        if (reviewQuestions.length >= reviewCount) break;
        // Skip cards from unrelated topics
        if (activeTopicSet.isNotEmpty &&
            !_topicMatchesAny(card.subtopic.toLowerCase(), activeTopicSet)) {
          continue;
        }
        final q = card.toStudySessionQuestion();
        // Validate review card question (e.g. matching with null matchPairs)
        if (validateQuestions([q]).isEmpty) continue;
        if (!existingNormalized.contains(_normalizeForDedup(q.question))) {
          reviewQuestions.add(q);
          usedCards.add(card);
        }
      }

      // Store unused due cards for subsequent batches
      remainingReviewCards = dueCards
          .where((c) => !usedCards.contains(c))
          .toList();

      if (reviewQuestions.isEmpty) return questions;

      return QuestionInterleaver.interleave(
        newQuestions: questions,
        reviewQuestions: reviewQuestions,
        isFirstBatch: isFirstBatch,
      );
    } catch (e) {
      logger.warning('Failed to interleave review cards', tag: 'SessionManager', error: e);
      return questions;
    }
  }

  /// Filter out malformed questions that would cause UI errors.
  static List<StudySessionQuestion> validateQuestions(
    List<StudySessionQuestion> questions,
  ) {
    return questions.where((q) {
      if (q.question.trim().isEmpty) return false;
      switch (q.type) {
        case QuestionType.multipleAnswer:
          return q.correctIndices != null &&
              q.correctIndices!.isNotEmpty &&
              q.options.length >= 2 &&
              q.correctIndices!.every((i) => i >= 0 && i < q.options.length);
        case QuestionType.multipleChoice:
        case QuestionType.trueFalse:
        case QuestionType.fillInTheBlank:
          return q.options.length >= 2 &&
              q.correctIndex >= 0 &&
              q.correctIndex < q.options.length;
        case QuestionType.written:
          return q.correctAnswer != null && q.correctAnswer!.trim().isNotEmpty;
        case QuestionType.ordering:
          return q.options.length >= 2 &&
              q.correctIndices != null &&
              q.correctIndices!.length == q.options.length;
        case QuestionType.matching:
          return q.matchPairs != null && q.matchPairs!.isNotEmpty;
      }
    }).toList();
  }

  /// Start a regular study session with given topics.
  Future<void> startStudySession() async {
    final currentText = topicController.text.trim();
    final allTopics =
        [...state.difficulty.inputTopics].where((t) => t.trim().isNotEmpty).toList();
    if (currentText.isNotEmpty && !allTopics.contains(currentText)) {
      allTopics.add(currentText);
    }

    if (allTopics.isEmpty) return;

    // Check connectivity — study requires internet (cloud is source of truth)
    final hasConnection =
        _connectivityService.lastKnownState ?? await _connectivityService.hasInternetConnection();
    if (!hasConnection) {
      _update(state.copyWith(errorMessage: 'error_no_internet'));
      _notifyQuizState();
      return;
    }

// Initialize topic tracking maps
    final topicDifficultyIndex = <String, int>{};
    final topicAnswerHistory = <String, List<bool>>{};
    for (final topic in allTopics) {
      topicDifficultyIndex[topic] = DifficultyLevels.defaultIndex;
      topicAnswerHistory[topic] = [];
    }

    _update(state.copyWith(
      isLoading: true,
      questions: [],
      activeTopics: allTopics,
      topicDifficultyIndex: topicDifficultyIndex,
      topicAnswerHistory: topicAnswerHistory,
      clearErrorMessage: true,
      answerHistory: [],
      userAnswerIndices: [],
      currentSubtopics: [],
      clearAnalysisResults: true,
      hasReachedEnd: false,
    ));
    _notifyQuizState();

    try {
      if (allTopics.isEmpty) {
        _update(state.copyWith(
          isLoading: false,
          errorMessage: 'no_topics_provided',
        ));
        _notifyQuizState();
        return;
      }

      final questions = await _generateSession(
        allTopics.first,
        count: AppConstants.initialQuestionCount,
        difficulty: _getDifficulty(),
        language: language,
        fixedSubtopics: examContext?.subtopics,
        additionalTopics: allTopics.skip(1).toList(),
        keyConcepts: examContext?.keyConcepts?.map((c) => c.name).toList(),
        subtopicDescription: examContext?.documentContext,
        topicTerminology: examContext?.topicTerminology,
        testableTopics: examContext?.testableTopics,
        difficultyIndicators: examContext?.difficultyIndicators,
      ).timeout(
        AppConstants.uiGenerationTimeout,
        onTimeout: () => throw NetworkException.timeout(),
      );

      if (isDisposed) return;

      var validQuestions = validateQuestions(questions);
      validQuestions = _interleaveReviewCards(validQuestions, isFirstBatch: true);
      // Per-question tracking now happens in AnswerProcessor
      _update(state.copyWith(
        questions: validQuestions,
        currentQuestionIndex: 0,
        score: 0,
        isStudySessionFinished: false,
        isShowingSolution: false,
        isLoading: false,
        currentSubtopics: validQuestions.map((q) => q.subtopic).toSet().toList(),
      ));
      _notifyQuizState();

      // Eager prefetch: start loading next batch immediately.
      // Errors are silently logged — this is a background optimization
      // that must never interrupt the quiz or increment failure counters.
      if (validQuestions.isNotEmpty) {
        final gen = _getSessionGeneration();
        Future.microtask(() {
          if (isDisposed || _getSessionGeneration() != gen) return;
          onInitialLoadComplete?.call().catchError((e) {
            logger.info('Eager prefetch failed (non-critical): $e',
                tag: 'SessionManager');
          });
        });
      }
    } catch (e) {
      if (isDisposed) return;

      _update(state.copyWith(
        isLoading: false,
        questions: [],
        errorMessage:
            e is AppException
                ? FailureMessages.localizationKey(e)
                : e is FormatException
                    ? 'error_invalid_format'
                    : e is TimeoutException
                        ? 'error_timeout'
                        : 'error_unknown',
      ));
      _notifyQuizState();
    }
  }

  /// Start a study session from exam context.
  Future<void> startExamStudySession() async {
    if (examContext == null) return;

    final examSubtopics = examContext!.subtopics;
    if (examSubtopics.isEmpty) {
      _update(state.copyWith(
        isLoading: false,
        errorMessage: 'error_exam_no_subtopics',
      ));
      _notifyQuizState();
      return;
    }

// Initialize topic tracking
    final topicDifficultyIndex = <String, int>{};
    final topicAnswerHistory = <String, List<bool>>{};
    for (final topic in examSubtopics) {
      topicDifficultyIndex[topic] = DifficultyLevels.defaultIndex;
      topicAnswerHistory[topic] = [];
    }

    _update(state.copyWith(
      isLoading: true,
      questions: [],
      activeTopics: [examSubtopics.first],
      inputTopics: examSubtopics,
      topicDifficultyIndex: topicDifficultyIndex,
      topicAnswerHistory: topicAnswerHistory,
      clearErrorMessage: true,
      answerHistory: [],
      userAnswerIndices: [],
      currentSubtopics: [],
      clearAnalysisResults: true,
      hasReachedEnd: false,
    ));
    _notifyQuizState();

    // Check connectivity (use cached state to avoid blocking DNS lookup)
    final hasConnection =
        _connectivityService.lastKnownState ?? await _connectivityService.hasInternetConnection();

    if (!hasConnection) {
      _update(state.copyWith(
        isLoading: false,
        questions: [],
        errorMessage: 'no_internet_connection',
      ));
      _notifyQuizState();
      return;
    }

    // Generate via API
    try {
      final questions = await _generateSession(
        examSubtopics.first,
        count: AppConstants.initialQuestionCount,
        difficulty: _getDifficulty(),
        language: language,
        fixedSubtopics: examSubtopics,
        additionalTopics: examSubtopics.skip(1).toList(),
        keyConcepts: examContext!.keyConcepts?.map((c) => c.name).toList(),
        subtopicDescription: examContext!.documentContext,
        topicTerminology: examContext!.topicTerminology,
        testableTopics: examContext!.testableTopics,
        difficultyIndicators: examContext!.difficultyIndicators,
      ).timeout(
        AppConstants.uiGenerationTimeout,
        onTimeout: () => throw NetworkException.timeout(),
      );

      if (isDisposed) return;

      var validQuestions = validateQuestions(questions);
      validQuestions = _interleaveReviewCards(validQuestions, isFirstBatch: true);
      // Per-question tracking now happens in AnswerProcessor
      _update(state.copyWith(
        questions: validQuestions,
        currentQuestionIndex: 0,
        score: 0,
        isStudySessionFinished: false,
        isShowingSolution: false,
        isLoading: false,
        currentSubtopics: validQuestions.map((q) => q.subtopic).toSet().toList(),
      ));
      _notifyQuizState();

      // Eager prefetch: start loading next batch immediately.
      // Errors are silently logged — this is a background optimization
      // that must never interrupt the quiz or increment failure counters.
      if (validQuestions.isNotEmpty) {
        final gen = _getSessionGeneration();
        Future.microtask(() {
          if (isDisposed || _getSessionGeneration() != gen) return;
          onInitialLoadComplete?.call().catchError((e) {
            logger.info('Eager prefetch failed (non-critical): $e',
                tag: 'SessionManager');
          });
        });
      }
    } catch (e) {
      if (isDisposed) return;

      _update(state.copyWith(
        isLoading: false,
        questions: [],
        errorMessage:
            e is AppException
                ? FailureMessages.localizationKey(e)
                : e is FormatException
                    ? 'error_invalid_format'
                    : e is TimeoutException
                        ? 'error_timeout'
                        : 'error_unknown',
      ));
      _notifyQuizState();
    }
  }

  /// Start a study session from roadmap context.
  Future<void> startRoadmapStudySession() async {
    if (roadmapContext == null) return;

    final subtopicName = roadmapContext!.subtopicName;
    if (subtopicName.isEmpty) return;

    // Check connectivity — study requires internet (cloud is source of truth)
    final hasConnection =
        _connectivityService.lastKnownState ?? await _connectivityService.hasInternetConnection();
    if (!hasConnection) {
      _update(state.copyWith(errorMessage: 'error_no_internet'));
      _notifyQuizState();
      return;
    }

final topicDifficultyIndex = <String, int>{
      subtopicName: DifficultyLevels.defaultIndex
    };
    final topicAnswerHistory = <String, List<bool>>{subtopicName: []};

    _update(state.copyWith(
      isLoading: true,
      questions: [],
      activeTopics: [subtopicName],
      inputTopics: [subtopicName],
      topicDifficultyIndex: topicDifficultyIndex,
      topicAnswerHistory: topicAnswerHistory,
      clearErrorMessage: true,
      answerHistory: [],
      userAnswerIndices: [],
      currentSubtopics: [],
      clearAnalysisResults: true,
      hasReachedEnd: false,
    ));
    _notifyQuizState();

    try {
      final questions = await _generateSession(
        subtopicName,
        count: AppConstants.initialQuestionCount,
        difficulty: _getDifficulty(),
        language: language,
        keyConcepts: roadmapContext!.keyConcepts.isNotEmpty
            ? roadmapContext!.keyConcepts
            : null,
        subtopicDescription: roadmapContext!.subtopicDescription.isNotEmpty
            ? roadmapContext!.subtopicDescription
            : null,
        sectionName: roadmapContext!.sectionName.isNotEmpty
            ? roadmapContext!.sectionName
            : null,
      ).timeout(
        AppConstants.uiGenerationTimeout,
        onTimeout: () => throw NetworkException.timeout(),
      );

      if (isDisposed) return;

      var validQuestions = validateQuestions(questions);
      validQuestions = _interleaveReviewCards(validQuestions, isFirstBatch: true);
      // Per-question tracking now happens in AnswerProcessor
      _update(state.copyWith(
        questions: validQuestions,
        currentQuestionIndex: 0,
        score: 0,
        isStudySessionFinished: false,
        isShowingSolution: false,
        isLoading: false,
        currentSubtopics: validQuestions.map((q) => q.subtopic).toSet().toList(),
      ));
      _notifyQuizState();

      // Eager prefetch: start loading next batch immediately.
      // Errors are silently logged — this is a background optimization
      // that must never interrupt the quiz or increment failure counters.
      if (validQuestions.isNotEmpty) {
        final gen = _getSessionGeneration();
        Future.microtask(() {
          if (isDisposed || _getSessionGeneration() != gen) return;
          onInitialLoadComplete?.call().catchError((e) {
            logger.info('Eager prefetch failed (non-critical): $e',
                tag: 'SessionManager');
          });
        });
      }
    } catch (e) {
      if (isDisposed) return;

      _update(state.copyWith(
        isLoading: false,
        questions: [],
        errorMessage:
            e is AppException
                ? FailureMessages.localizationKey(e)
                : e is FormatException
                    ? 'error_invalid_format'
                    : e is TimeoutException
                        ? 'error_timeout'
                        : 'error_unknown',
      ));
      _notifyQuizState();
    }
  }
}
