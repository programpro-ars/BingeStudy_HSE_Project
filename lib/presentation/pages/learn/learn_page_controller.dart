import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../core/constants/constants.dart';
import '../../../core/services/exam/exam_facade.dart';
import '../../../core/services/exam/question_history_service.dart';
import '../../../core/services/platform/logger_service.dart';
import '../../../core/services/platform/platform_facade.dart';
import '../../../core/services/progress/achievement_service.dart';
import '../../../core/services/progress/daily_challenge_service.dart';
import '../../../core/services/progress/statistics_service.dart';
import '../../../core/services/progress/xp_service.dart';
import '../../../core/services/review/srs_service.dart';
import '../../../core/utils/app_exceptions.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/utils/failure_messages.dart';
import '../../../domain/entities/exam.dart';
import '../../../domain/entities/roadmap.dart';
import '../../../domain/entities/study_session_question.dart';
import '../../../domain/services/engagement_type_selector.dart';
import '../../../domain/services/question_interleaver.dart';
import '../../../domain/usecases/analyze_study_session_usecase.dart';
import '../../../domain/usecases/generate_solution_usecase.dart';
import '../../../domain/usecases/generate_study_session_usecase.dart';
import 'answer_processor.dart';
import 'learn_page_state.dart';
import 'session_finisher.dart';
import 'session_manager.dart';

final _dedupPunctuation = RegExp(r'[\p{P}\p{S}]', unicode: true);
final _dedupWhitespace = RegExp(r'\s+');

String _normalizeForDedup(String text) {
  return text
      .toLowerCase()
      .replaceAll(_dedupPunctuation, '')
      .replaceAll(_dedupWhitespace, ' ')
      .trim();
}

/// Controller for LearnPage business logic.
///
/// Acts as a thin coordinator that delegates to:
/// - [SessionManager] for starting study sessions
/// - [AnswerProcessor] for handling user answers
/// - [SessionFinisher] for finishing sessions and recording stats
class LearnPageController extends ChangeNotifier {
  final StreamController<LearnPageState> _streamController =
      StreamController<LearnPageState>.broadcast();
  LearnPageState _state = LearnPageState.initial();
  bool _isDisposed = false;

  /// Current state value.
  LearnPageState get state => _state;

  /// Stream of state changes (used by solution sheet).
  Stream<LearnPageState> get stream => _streamController.stream;

  /// Whether the notifier has been disposed.
  bool get isDisposed => _isDisposed;

  /// Update state and notify listeners.
  void setState(LearnPageState newState) {
    if (_isDisposed) return;
    _state = newState;
    _streamController.add(newState);
    notifyListeners();
  }

  final GenerateStudySessionUseCase generateStudySessionUseCase;
  final GenerateSolutionUseCase generateSolutionUseCase;
  final String language;
  final Exam? examContext;
  final RoadmapStudyContext? roadmapContext;
  final bool soundEnabled;
  final bool hapticsEnabled;

  // Callbacks
  final VoidCallback? onQuizStateChanged;

  // Mutable state that doesn't need to trigger rebuilds
  final TextEditingController topicController = TextEditingController();
  final TextEditingController writtenAnswerController = TextEditingController();

  // Injected services (used directly in this controller)
  final IAdaptiveDifficultyService _adaptiveDifficultyService;
  final IQuestionHistoryService _questionHistoryService;

  // Tracks consecutive load-more failures for progressive recovery
  int _consecutiveLoadFailures = 0;

  // Tracks consecutive empty-but-no-error batches (all duplicates).
  // Only set hasReachedEnd after multiple consecutive occurrences to avoid
  // prematurely ending sessions when the AI returns similar questions.
  int _consecutiveEmptyBatches = 0;

  // Incremented on each new session to detect stale async operations.
  int _sessionGeneration = 0;

  // Coalesces concurrent loadMoreQuestions calls so callers can await
  // the in-flight load instead of returning immediately.
  Completer<void>? _loadMoreCompleter;

  // Delegates
  late final SessionManager _sessionManager;
  late final AnswerProcessor _answerProcessor;
  late final SessionFinisher _sessionFinisher;

  LearnPageController({
    required this.generateStudySessionUseCase,
    required this.generateSolutionUseCase,
    required AnalyzeStudySessionUseCase analyzeStudySessionUseCase,
    required this.language,
    // Services
    required IStatisticsService statisticsService,
    required IXPService xpService,
    required ISoundService soundService,
    required IHapticService hapticService,
    required IDailyChallengeService dailyChallengeService,
    required IExamService examService,
    required IAdaptiveDifficultyService adaptiveDifficultyService,
    required ISRSService srsService,
    required IRoadmapProgressService roadmapProgressService,
    required IConnectivityService connectivityService,
    required IQuestionHistoryService questionHistoryService,
    this.examContext,
    this.roadmapContext,
    this.soundEnabled = true,
    this.hapticsEnabled = true,
    this.onQuizStateChanged,
    void Function(XPGainResult)? onXPGained,
    void Function(List<Achievement>)? onAchievementsUnlocked,
    VoidCallback? onStatsRecorded,
  })  : _adaptiveDifficultyService = adaptiveDifficultyService,
        _questionHistoryService = questionHistoryService,
        super() {
    _sessionManager = SessionManager(
      generateSession: generateStudySessionUseCase,
      getState: () => state,
      setState: setState,
      checkDisposed: () => isDisposed,
      notifyQuizState: _notifyQuizState,
      getDifficulty: _getDifficulty,
      language: language,
      topicController: topicController,
      examContext: examContext,
      roadmapContext: roadmapContext,
      connectivityService: connectivityService,
      srsService: srsService,
      getSessionGeneration: () => _sessionGeneration,
      onInitialLoadComplete: () => loadMoreQuestions(isEagerPrefetch: true),
    );

    _answerProcessor = AnswerProcessor(
      getState: () => state,
      setState: setState,
      soundEnabled: soundEnabled,
      hapticsEnabled: hapticsEnabled,
      examContext: examContext,
      roadmapContext: roadmapContext,
      loadMoreQuestions: loadMoreQuestions,
      hapticService: hapticService,
      soundService: soundService,
      adaptiveDifficultyService: adaptiveDifficultyService,
      srsService: srsService,
      roadmapProgressService: roadmapProgressService,
    );

    _sessionFinisher = SessionFinisher(
      getState: () => state,
      setState: setState,
      analyzeSession: analyzeStudySessionUseCase,
      notifyQuizState: _notifyQuizState,
      getDifficulty: _getDifficulty,
      soundEnabled: soundEnabled,
      hapticsEnabled: hapticsEnabled,
      examContext: examContext,
      topicController: topicController,
      onXPGained: onXPGained,
      onAchievementsUnlocked: onAchievementsUnlocked,
      onStatsRecorded: onStatsRecorded,
      flushPendingRecords: _answerProcessor.flushPendingRecords,
      statisticsService: statisticsService,
      xpService: xpService,
      soundService: soundService,
      hapticService: hapticService,
      dailyChallengeService: dailyChallengeService,
      examService: examService,
    );

    // Connect flow state from answer processor to session manager
    // for smart review interleaving
    _sessionManager.getFlowState =
        () => _answerProcessor.flowStateDetector.currentState;
  }

  @override
  void dispose() {
    _isDisposed = true;
    topicController.dispose();
    writtenAnswerController.dispose();
    _streamController.close();
    super.dispose();
  }

  /// Initialize controller - call after construction if needed.
  Future<void> initialize() async {
    if (examContext != null) {
      await _sessionManager.startExamStudySession();
    } else if (roadmapContext != null) {
      await _sessionManager.startRoadmapStudySession();
    }
  }

  /// Reset all session-scoped state before starting a new session.
  void _prepareNewSession() {
    _sessionGeneration++;
    _consecutiveLoadFailures = 0;
    _consecutiveEmptyBatches = 0;
    _sessionManager.resetSessionState();
    _answerProcessor.resetSessionState();
  }

  Future<void> startStudySession() {
    _prepareNewSession();
    return _sessionManager.startStudySession();
  }

  Future<void> startExamStudySession() {
    _prepareNewSession();
    return _sessionManager.startExamStudySession();
  }

  Future<void> startRoadmapStudySession() {
    _prepareNewSession();
    return _sessionManager.startRoadmapStudySession();
  }

  void handleAnswerSelection(int questionIndex, int index) =>
      _answerProcessor.handleAnswerSelection(questionIndex, index);

  void handleMultiAnswerToggle(int questionIndex, int index) =>
      _answerProcessor.handleMultiAnswerToggle(questionIndex, index);

  void handleMultiAnswerSubmit(int questionIndex) =>
      _answerProcessor.handleMultiAnswerSubmit(questionIndex);

  void handleWrittenAnswerSubmit(int questionIndex) {
    final userAnswer = writtenAnswerController.text.trim();
    _answerProcessor.handleWrittenAnswerSubmit(questionIndex, userAnswer);
  }

  // New question type handlers
  void handleTrueFalseSelection(int questionIndex, int index) =>
      _answerProcessor.handleTrueFalseSelection(questionIndex, index);

  void handleOrderingReorder(int questionIndex, List<int> newOrder) =>
      _answerProcessor.handleOrderingReorder(questionIndex, newOrder);

  void handleOrderingSubmit(int questionIndex) =>
      _answerProcessor.handleOrderingSubmit(questionIndex);

  void handleMatchingPairSelect(int questionIndex, String term, String definition) =>
      _answerProcessor.handleMatchingPairSelect(questionIndex, term, definition);

  void handleMatchingPairRemove(int questionIndex, String term) =>
      _answerProcessor.handleMatchingPairRemove(questionIndex, term);

  void handleMatchingSubmit(int questionIndex) =>
      _answerProcessor.handleMatchingSubmit(questionIndex);

  void finishSession({bool skipAnalysis = false}) =>
      _sessionFinisher.finishSession(skipAnalysis: skipAnalysis);

  String _getDifficulty() {
    if (state.session.questions.isNotEmpty &&
        state.session.currentQuestionIndex < state.session.questions.length) {
      final currentSubtopic =
          state.session.questions[state.session.currentQuestionIndex].subtopic;
      return _getDifficultyForTopic(currentSubtopic);
    }
    if (state.difficulty.activeTopics.isNotEmpty) {
      return _getDifficultyForTopic(state.difficulty.activeTopics.first);
    }
    return DifficultyLevels.getLevel(state.difficulty.selectedDifficultyIndex);
  }

  String _getDifficultyForTopic(String topic) {
    final index =
        state.difficulty.topicDifficultyIndex[topic] ?? DifficultyLevels.defaultIndex;
    return DifficultyLevels.getLevel(index);
  }

  void setInputTopics(List<String> topics) {
    setState(state.copyWith(inputTopics: topics));
  }

  /// Called by the TikTok-feed PageView when the visible page changes.
  /// Marks skipped questions and triggers prefetch near the end.
  void setCurrentPage(int index) {
    if (index == state.session.currentQuestionIndex) return;
    if (index < 0 || index >= state.session.questions.length) return;

    // If scrolling forward, mark all intermediate unanswered questions as skipped
    if (index > state.session.currentQuestionIndex) {
      final prevIndex = state.session.currentQuestionIndex;
      final newAnswerIndices = List<int>.from(state.history.userAnswerIndices);
      final newAnswerHistory = List<bool>.from(state.history.answerHistory);
      bool changed = false;

      for (int i = prevIndex; i < index; i++) {
        if (!state.isQuestionAnswered(i)) {
          while (newAnswerIndices.length <= i) {
            newAnswerIndices.add(-2);
          }
          newAnswerHistory.add(false);
          changed = true;
        }
      }

      if (changed) {
        setState(state.copyWith(
          userAnswerIndices: newAnswerIndices,
          answerHistory: newAnswerHistory,
        ));
      }
    }

    setState(state.copyWith(currentQuestionIndex: index));
    _answerProcessor.questionStartTime = DateTime.now();

    if (index >= state.session.questions.length - 1 &&
        !state.ui.isLoadingMore &&
        !state.session.hasReachedEnd) {
      loadMoreQuestions();
    }
  }

  Future<void> loadMoreQuestions({bool isEagerPrefetch = false}) async {
    if (state.session.hasReachedEnd) return;
    if (state.session.isStudySessionFinished) return;
    if (state.difficulty.activeTopics.isEmpty) return;

    if (state.ui.isLoadingMore ||
        (_loadMoreCompleter != null && !_loadMoreCompleter!.isCompleted)) {
      return _loadMoreCompleter?.future ?? Future.value();
    }

    final capturedGeneration = _sessionGeneration;
    _loadMoreCompleter = Completer<void>();
    setState(state.copyWith(isLoadingMore: true, clearErrorMessage: true));

    try {
      List<StudySessionQuestion> newBatch = [];
      String? lastError;

      try {
        newBatch = await _loadMoreQuestionsInternal().timeout(
          AppConstants.uiGenerationTimeout,
          onTimeout: () => throw NetworkException.timeout(),
        );
      } catch (e) {
        lastError = e is AppException
            ? FailureMessages.localizationKey(e)
            : e is FormatException
                ? 'error_invalid_format'
                : e is TimeoutException
                    ? 'error_timeout'
                    : 'error_unknown';
      }

      // Auto-retry once on first mid-quiz failure before surfacing error
      if (lastError != null && newBatch.isEmpty &&
          _consecutiveLoadFailures == 0 && state.session.questions.isNotEmpty) {
        await Future.delayed(const Duration(seconds: 2));
        if (isDisposed || state.session.isStudySessionFinished) return;
        try {
          newBatch = await _loadMoreQuestionsInternal().timeout(
            AppConstants.uiGenerationTimeout,
            onTimeout: () => throw NetworkException.timeout(),
          );
          lastError = null;
        } catch (e) {
          lastError = e is AppException
              ? FailureMessages.localizationKey(e)
              : e is FormatException
                ? 'error_invalid_format'
                : e is TimeoutException
                    ? 'error_timeout'
                    : 'error_unknown';
        }
      }

      if (!isDisposed && !state.session.isStudySessionFinished &&
          _sessionGeneration == capturedGeneration) {
        final validBatch = SessionManager.validateQuestions(newBatch);
        if (validBatch.isNotEmpty) {
          _consecutiveLoadFailures = 0;
          _consecutiveEmptyBatches = 0;

          final interleavedBatch = _interleaveRemainingReviews(validBatch);
          final oldLength = state.session.questions.length;
          final newQuestions = [...state.session.questions, ...interleavedBatch];

          // When the user was on the last question or the loading card,
          // advance currentQuestionIndex to the first new question
          // so it's interactive when the loading card transitions.
          final wasAtEnd =
              state.session.currentQuestionIndex >= oldLength - 1;
          final advanceIndex = wasAtEnd ? oldLength : null;

          setState(state.copyWith(
            isLoadingMore: false,
            questions: newQuestions,
            currentQuestionIndex: advanceIndex,
          ));
        } else if (lastError == null) {
          _consecutiveEmptyBatches++;
          if (_consecutiveEmptyBatches >= 2) {
            // Each empty batch already retried internally — no more unique questions
            setState(state.copyWith(
              isLoadingMore: false,
              hasReachedEnd: true,
            ));
          } else {
            // Might get different questions on next attempt — don't end session
            logger.info(
              'Empty batch $_consecutiveEmptyBatches/2 — will retry on next prefetch',
              tag: 'LearnPageController',
            );
            setState(state.copyWith(isLoadingMore: false));
          }
        } else if (state.session.questions.isEmpty) {
          // No questions at all — show error with retry
          setState(state.copyWith(
            isLoadingMore: false,
            hasReachedEnd: true,
            errorMessage: lastError,
          ));
        } else {
          // Mid-quiz generation error — let user decide (never auto-finish)
          _consecutiveLoadFailures++;
          final hasQuestionsAhead =
              state.session.currentQuestionIndex < state.session.questions.length - 1;
          if (hasQuestionsAhead) {
            // User still has questions — don't interrupt with error screen
            setState(state.copyWith(isLoadingMore: false));
          } else {
            // User is on last question — show error with retry/finish
            setState(state.copyWith(
              isLoadingMore: false,
              errorMessage: lastError,
            ));
          }
        }
      }
    } finally {
      if (!(_loadMoreCompleter?.isCompleted ?? true)) {
        _loadMoreCompleter?.complete();
      }
      _loadMoreCompleter = null;
    }
  }

  Future<List<StudySessionQuestion>> _loadMoreQuestionsInternal() async {
    // Only retry for duplicate questions (empty unique results).
    // Transient API errors are already retried in GeminiDataSource._executeWithRetry.
    int retryCount = 0;

    while (retryCount < AppConstants.maxRetries && !isDisposed) {
      if (state.difficulty.activeTopics.isEmpty) return [];
      // Use the original subtopics from the exam/session start, not the
      // AI-derived currentSubtopics which can narrow or drift over batches.
      // For exam sessions: examContext.subtopics (all exam subtopics)
      // For free study: null (lets the use case derive from activeTopics)
      //
      // Similarly, additionalTopics must include all exam subtopics beyond
      // the first, matching startExamStudySession's initial call.
      final effectiveAdditionalTopics = examContext != null
          ? examContext!.subtopics.skip(1).toList()
          : state.difficulty.activeTopics.skip(1).toList();
      // Pre-select question types client-side for type-specific prompt instructions
      final weakTypes = _adaptiveDifficultyService.getWeakQuestionTypes();
      final difficulty = _getDifficulty();
      final typeSelection = EngagementTypeSelector.selectTypes(
        count: AppConstants.defaultQuestionCount,
        difficulty: difficulty,
        weakQuestionTypes: weakTypes,
      );

      final questions = await generateStudySessionUseCase(
        state.difficulty.activeTopics.first,
        count: AppConstants.defaultQuestionCount,
        difficulty: difficulty,
        language: language,
        excludedQuestions: _buildExcludedQuestions(),
        fixedSubtopics: examContext?.subtopics,
        additionalTopics: effectiveAdditionalTopics,
        keyConcepts: roadmapContext?.keyConcepts.isNotEmpty == true
            ? roadmapContext!.keyConcepts
            : examContext?.keyConcepts?.map((c) => c.name).toList(),
        subtopicDescription:
            roadmapContext?.subtopicDescription.isNotEmpty == true
                ? roadmapContext!.subtopicDescription
                : examContext?.documentContext,
        sectionName: roadmapContext?.sectionName,
        topicTerminology: examContext?.topicTerminology,
        testableTopics: examContext?.testableTopics,
        difficultyIndicators: examContext?.difficultyIndicators,
        coveredSubtopics: state.session.questions.map((q) => q.subtopic).toList(),
        weakQuestionTypes: weakTypes,
        overusedPatterns: _detectOverusedPatterns(),
        cognitiveCoverage: _buildCognitiveCoverage(),
        selectedTypes: typeSelection.types,
        typeDistributionOverride: typeSelection.distributionString,
      );

      if (isDisposed) return [];

      final existingNormalized = state.session.questions
          .map((e) => _normalizeForDedup(e.question))
          .toSet();
      final uniqueQuestions = questions
          .where((n) => !existingNormalized.contains(
              _normalizeForDedup(n.question)))
          .toList();

      if (uniqueQuestions.isNotEmpty) {
        // Record for cross-session exclusion
        _questionHistoryService.recordQuestions(
          _contextKey,
          uniqueQuestions.map((q) => q.question).toList(),
        );
        return uniqueQuestions;
      }

      retryCount++;
      if (retryCount < AppConstants.maxRetries) {
        await Future.delayed(AppConstants.retryBaseDelay * retryCount);
      }
    }
    return [];
  }

  /// Context key for cross-session question exclusion.
  /// Scoped per exam/roadmap so different exams get fresh questions.
  String get _contextKey => IQuestionHistoryService.buildContextKey(
        examId: examContext?.id,
        roadmapId: roadmapContext?.roadmapId,
        subtopicId: roadmapContext?.subtopicId,
        subtopics: state.difficulty.activeTopics,
      );

  /// Builds cognitive level coverage map from session questions.
  /// Returns subtopic -> (cognitiveLevel -> count) for the use case.
  Map<String, Map<String, int>>? _buildCognitiveCoverage() {
    final coverage = <String, Map<String, int>>{};
    for (final q in state.session.questions) {
      final level = q.cognitiveLevel;
      if (level == null) continue;
      final subtopicMap = coverage.putIfAbsent(q.subtopic, () => {});
      subtopicMap[level] = (subtopicMap[level] ?? 0) + 1;
    }
    return coverage.isEmpty ? null : coverage;
  }

  /// Detects overused question stem patterns (first 5 words) in this session.
  /// Returns patterns appearing 3+ times so the AI can avoid them.
  List<String> _detectOverusedPatterns() {
    final stems = <String, int>{};
    for (final q in state.session.questions) {
      final words = q.question.split(RegExp(r'\s+')).take(5).join(' ');
      if (words.isNotEmpty) {
        stems[words] = (stems[words] ?? 0) + 1;
      }
    }
    return stems.entries
        .where((e) => e.value >= 3)
        .map((e) => e.key)
        .toList();
  }

  /// Merges current session exclusions with cross-session history.
  List<String> _buildExcludedQuestions() {
    final sessionExcluded =
        state.session.questions.map((q) => q.question).toList();
    final historicExcluded =
        _questionHistoryService.getExcludedQuestions(_contextKey);
    // Deduplicate and return — the use case caps at 30 anyway
    return {...sessionExcluded, ...historicExcluded}.toList();
  }

  Future<void> handleShowSolution() async {
    final q = state.currentQuestion;
    if (q == null) return;

    // Capture before the async gap — user may scroll away during generation
    final questionIndex = state.session.currentQuestionIndex;

    setState(state.copyWith(isShowingSolution: true, isLoadingSolution: true));

    String correctAnswer = _getCorrectAnswerText(q);

    final solution = await ErrorHandler.tryAsync(
      () => generateSolutionUseCase(q.question, correctAnswer, language),
      tag: 'LearnPage',
      operation: 'Loading solution',
      fallback: 'error_loading_solution',
    );

    // Write to the captured question index, not the current one
    final interaction = state.session.questionInteractions[questionIndex]
        ?? const QuestionInteractionState();
    _setInteractionAt(questionIndex,
        interaction.copyWith(solutionText: solution, isLoadingSolution: false));
  }

  /// Directly updates a specific question's interaction state by index,
  /// without routing through the flat copyWith (which uses currentQuestionIndex).
  void _setInteractionAt(int index, QuestionInteractionState interaction) {
    final newInteractions = {
      ...state.session.questionInteractions,
      index: interaction,
    };
    setState(LearnPageState(
      ui: state.ui,
      session: state.session.copyWith(questionInteractions: newInteractions),
      combo: state.combo,
      binge: state.binge,
      history: state.history,
      difficulty: state.difficulty,
    ));
  }

  String _getCorrectAnswerText(StudySessionQuestion q) {
    if (q.type == QuestionType.written) {
      return q.correctAnswer ?? '';
    } else if (q.type == QuestionType.multipleAnswer) {
      final indices = q.correctIndices ?? [];
      return indices
          .where((i) => i >= 0 && i < q.options.length)
          .map((i) => q.options[i])
          .join(', ');
    } else {
      return (q.correctIndex >= 0 && q.correctIndex < q.options.length)
          ? q.options[q.correctIndex]
          : q.getCorrectAnswerText();
    }
  }

  String get currentCorrectAnswerText {
    final q = state.currentQuestion;
    if (q == null) return '';
    return _getCorrectAnswerText(q);
  }

  void resetSession() {
    _prepareNewSession();
    _sessionFinisher.cancelPendingAsync();
    topicController.clear();
    writtenAnswerController.clear();
    setState(LearnPageState.initial());
    _notifyQuizState();
  }

  void clearError() {
    setState(state.copyWith(clearErrorMessage: true));
  }

  /// Pull remaining review cards from SessionManager and interleave into batch.
  List<StudySessionQuestion> _interleaveRemainingReviews(
    List<StudySessionQuestion> newBatch,
  ) {
    final remaining = _sessionManager.remainingReviewCards;
    if (remaining.isEmpty) return newBatch;

    final reviewCount = QuestionInterleaver.reviewCountForBatch(
      totalDueCards: remaining.length,
      batchSize: newBatch.length,
    );
    if (reviewCount == 0) return newBatch;

    final slice = remaining.take(reviewCount).toList();
    // Copy-on-write: replace the list instead of mutating it in-place
    // to prevent corruption if called concurrently from multiple prefetch paths.
    _sessionManager.remainingReviewCards = remaining.skip(reviewCount).toList();

    final existingNormalized = state.session.questions
        .map((q) => _normalizeForDedup(q.question))
        .toSet();
    final reviewQuestions = slice
        .map((c) => c.toStudySessionQuestion())
        .where((q) =>
            SessionManager.validateQuestions([q]).isNotEmpty &&
            !existingNormalized.contains(_normalizeForDedup(q.question)))
        .toList();

    if (reviewQuestions.isEmpty) return newBatch;

    return QuestionInterleaver.interleave(
      newQuestions: newBatch,
      reviewQuestions: reviewQuestions,
      currentStreak: state.combo.sessionCorrectStreak,
    );
  }

  void _notifyQuizState() {
    onQuizStateChanged?.call();
  }

  void startQuestionTimer() {
    _answerProcessor.questionStartTime = DateTime.now();
  }
}
