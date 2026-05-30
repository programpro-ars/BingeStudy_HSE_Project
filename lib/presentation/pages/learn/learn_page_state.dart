import '../../../domain/entities/study_session_question.dart';

/// Emitted on each answer for driving in-quiz XP and streak animations.
class AnswerFeedbackEvent {
  final bool isCorrect;
  final int estimatedXP;
  final int streak;
  final DateTime timestamp;

  const AnswerFeedbackEvent({
    required this.isCorrect,
    required this.estimatedXP,
    required this.streak,
    required this.timestamp,
  });
}

/// Loading and error indicators for the learn page UI.
class LearnUIState {
  final bool isLoading;
  final bool isLoadingMore;
  final bool isAnalyzing;
  final String? errorMessage;
  final int currentTipIndex;

  const LearnUIState({
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isAnalyzing = false,
    this.errorMessage,
    this.currentTipIndex = 0,
  });

  LearnUIState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    bool? isAnalyzing,
    String? errorMessage,
    bool clearErrorMessage = false,
    int? currentTipIndex,
  }) {
    return LearnUIState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      currentTipIndex: currentTipIndex ?? this.currentTipIndex,
    );
  }
}

/// Session-level progress: questions, score, and completion state.
class SessionProgressState {
  final List<StudySessionQuestion> questions;
  final int currentQuestionIndex;
  final int score;
  final bool isStudySessionFinished;
  final List<String> currentSubtopics;
  final List<Map<String, dynamic>>? analysisResults;
  final bool hasReachedEnd;
  final bool quotaExhausted;

  /// Per-question interaction state for TikTok feed scroll-back support.
  final Map<int, QuestionInteractionState> questionInteractions;

  const SessionProgressState({
    this.questions = const [],
    this.currentQuestionIndex = 0,
    this.score = 0,
    this.isStudySessionFinished = false,
    this.currentSubtopics = const [],
    this.analysisResults,
    this.hasReachedEnd = false,
    this.quotaExhausted = false,
    this.questionInteractions = const {},
  });

  SessionProgressState copyWith({
    List<StudySessionQuestion>? questions,
    int? currentQuestionIndex,
    int? score,
    bool? isStudySessionFinished,
    List<String>? currentSubtopics,
    List<Map<String, dynamic>>? analysisResults,
    bool clearAnalysisResults = false,
    bool? hasReachedEnd,
    bool? quotaExhausted,
    Map<int, QuestionInteractionState>? questionInteractions,
  }) {
    return SessionProgressState(
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      score: score ?? this.score,
      isStudySessionFinished:
          isStudySessionFinished ?? this.isStudySessionFinished,
      currentSubtopics: currentSubtopics ?? this.currentSubtopics,
      analysisResults: clearAnalysisResults
          ? null
          : (analysisResults ?? this.analysisResults),
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
      quotaExhausted: quotaExhausted ?? this.quotaExhausted,
      questionInteractions: questionInteractions ?? this.questionInteractions,
    );
  }
}

/// Combo streak and mercy mechanics.
class ComboState {
  final int sessionCorrectStreak;
  final double comboMultiplier;
  final int comboXPBonus;
  final bool comboShieldAvailable;
  final int comebackCounter;
  final int comebackTargetStreak;
  final AnswerFeedbackEvent? lastAnswerFeedback;

  const ComboState({
    this.sessionCorrectStreak = 0,
    this.comboMultiplier = 1.0,
    this.comboXPBonus = 0,
    this.comboShieldAvailable = true,
    this.comebackCounter = 0,
    this.comebackTargetStreak = 0,
    this.lastAnswerFeedback,
  });

  ComboState copyWith({
    int? sessionCorrectStreak,
    double? comboMultiplier,
    int? comboXPBonus,
    bool? comboShieldAvailable,
    int? comebackCounter,
    int? comebackTargetStreak,
    AnswerFeedbackEvent? lastAnswerFeedback,
    bool clearLastAnswerFeedback = false,
  }) {
    return ComboState(
      sessionCorrectStreak: sessionCorrectStreak ?? this.sessionCorrectStreak,
      comboMultiplier: comboMultiplier ?? this.comboMultiplier,
      comboXPBonus: comboXPBonus ?? this.comboXPBonus,
      comboShieldAvailable: comboShieldAvailable ?? this.comboShieldAvailable,
      comebackCounter: comebackCounter ?? this.comebackCounter,
      comebackTargetStreak: comebackTargetStreak ?? this.comebackTargetStreak,
      lastAnswerFeedback: clearLastAnswerFeedback
          ? null
          : (lastAnswerFeedback ?? this.lastAnswerFeedback),
    );
  }
}

/// Binge mode: escalating rewards for continued sessions.
class BingeState {
  final int batchesCompleted;
  final double bingeMultiplier;
  final int midSessionBonusXP;
  final int estimatedSessionXP;

  const BingeState({
    this.batchesCompleted = 0,
    this.bingeMultiplier = 1.0,
    this.midSessionBonusXP = 0,
    this.estimatedSessionXP = 0,
  });

  BingeState copyWith({
    int? batchesCompleted,
    double? bingeMultiplier,
    int? midSessionBonusXP,
    int? estimatedSessionXP,
  }) {
    return BingeState(
      batchesCompleted: batchesCompleted ?? this.batchesCompleted,
      bingeMultiplier: bingeMultiplier ?? this.bingeMultiplier,
      midSessionBonusXP: midSessionBonusXP ?? this.midSessionBonusXP,
      estimatedSessionXP: estimatedSessionXP ?? this.estimatedSessionXP,
    );
  }
}

/// Answer history tracking across the session.
class AnswerHistoryState {
  final List<int> userAnswerIndices;
  final List<bool> answerHistory;
  final Map<String, List<bool>> topicAnswerHistory;

  const AnswerHistoryState({
    this.userAnswerIndices = const [],
    this.answerHistory = const [],
    this.topicAnswerHistory = const {},
  });

  AnswerHistoryState copyWith({
    List<int>? userAnswerIndices,
    List<bool>? answerHistory,
    Map<String, List<bool>>? topicAnswerHistory,
  }) {
    return AnswerHistoryState(
      userAnswerIndices: userAnswerIndices ?? this.userAnswerIndices,
      answerHistory: answerHistory ?? this.answerHistory,
      topicAnswerHistory: topicAnswerHistory ?? this.topicAnswerHistory,
    );
  }
}

/// Current question interaction: selected answers, solution display.
class QuestionInteractionState {
  final int? selectedOption;
  final List<int> selectedMultiAnswers;
  final bool multiAnswerSubmitted;
  final String? submittedWrittenAnswer;
  final bool? writtenAnswerResult;
  final bool isShowingSolution;
  final bool isLoadingSolution;
  final String? solutionText;

  // New question type interaction state
  final List<int> orderingArrangement; // current user arrangement for ordering
  final bool orderingSubmitted;
  final Map<String, String> matchingPairs; // user's matched pairs
  final bool matchingSubmitted;

  const QuestionInteractionState({
    this.selectedOption,
    this.selectedMultiAnswers = const [],
    this.multiAnswerSubmitted = false,
    this.submittedWrittenAnswer,
    this.writtenAnswerResult,
    this.isShowingSolution = false,
    this.isLoadingSolution = false,
    this.solutionText,
    this.orderingArrangement = const [],
    this.orderingSubmitted = false,
    this.matchingPairs = const {},
    this.matchingSubmitted = false,
  });

  /// Whether any answer has been submitted for this question.
  bool get hasAnswer =>
      selectedOption != null ||
      multiAnswerSubmitted ||
      submittedWrittenAnswer != null ||
      orderingSubmitted ||
      matchingSubmitted;

  QuestionInteractionState copyWith({
    int? selectedOption,
    bool clearSelectedOption = false,
    List<int>? selectedMultiAnswers,
    bool? multiAnswerSubmitted,
    String? submittedWrittenAnswer,
    bool clearSubmittedWrittenAnswer = false,
    bool? writtenAnswerResult,
    bool clearWrittenAnswerResult = false,
    bool? isShowingSolution,
    bool? isLoadingSolution,
    String? solutionText,
    bool clearSolutionText = false,
    List<int>? orderingArrangement,
    bool? orderingSubmitted,
    Map<String, String>? matchingPairs,
    bool? matchingSubmitted,
  }) {
    return QuestionInteractionState(
      selectedOption:
          clearSelectedOption ? null : (selectedOption ?? this.selectedOption),
      selectedMultiAnswers: selectedMultiAnswers ?? this.selectedMultiAnswers,
      multiAnswerSubmitted: multiAnswerSubmitted ?? this.multiAnswerSubmitted,
      submittedWrittenAnswer: clearSubmittedWrittenAnswer
          ? null
          : (submittedWrittenAnswer ?? this.submittedWrittenAnswer),
      writtenAnswerResult: clearWrittenAnswerResult
          ? null
          : (writtenAnswerResult ?? this.writtenAnswerResult),
      isShowingSolution: isShowingSolution ?? this.isShowingSolution,
      isLoadingSolution: isLoadingSolution ?? this.isLoadingSolution,
      solutionText:
          clearSolutionText ? null : (solutionText ?? this.solutionText),
      orderingArrangement: orderingArrangement ?? this.orderingArrangement,
      orderingSubmitted: orderingSubmitted ?? this.orderingSubmitted,
      matchingPairs: matchingPairs ?? this.matchingPairs,
      matchingSubmitted: matchingSubmitted ?? this.matchingSubmitted,
    );
  }
}

/// Topic selection and adaptive difficulty tracking.
class DifficultyTrackingState {
  final List<String> inputTopics;
  final List<String> activeTopics;
  final int selectedDifficultyIndex;
  final Map<String, int> topicDifficultyIndex;
  final bool isDifficultyDropdownOpen;

  /// Questions remaining before a pending difficulty change takes effect.
  /// When > 0, the difficulty change is deferred (bridge questions phase).
  final int transitionQuestionsRemaining;

  /// The pending difficulty index per subtopic, applied after transition.
  final Map<String, int> pendingDifficultyIndex;

  const DifficultyTrackingState({
    this.inputTopics = const [],
    this.activeTopics = const [],
    this.selectedDifficultyIndex = 0,
    this.topicDifficultyIndex = const {},
    this.isDifficultyDropdownOpen = false,
    this.transitionQuestionsRemaining = 0,
    this.pendingDifficultyIndex = const {},
  });

  DifficultyTrackingState copyWith({
    List<String>? inputTopics,
    List<String>? activeTopics,
    int? selectedDifficultyIndex,
    Map<String, int>? topicDifficultyIndex,
    bool? isDifficultyDropdownOpen,
    int? transitionQuestionsRemaining,
    Map<String, int>? pendingDifficultyIndex,
  }) {
    return DifficultyTrackingState(
      inputTopics: inputTopics ?? this.inputTopics,
      activeTopics: activeTopics ?? this.activeTopics,
      selectedDifficultyIndex:
          selectedDifficultyIndex ?? this.selectedDifficultyIndex,
      topicDifficultyIndex: topicDifficultyIndex ?? this.topicDifficultyIndex,
      isDifficultyDropdownOpen:
          isDifficultyDropdownOpen ?? this.isDifficultyDropdownOpen,
      transitionQuestionsRemaining:
          transitionQuestionsRemaining ?? this.transitionQuestionsRemaining,
      pendingDifficultyIndex:
          pendingDifficultyIndex ?? this.pendingDifficultyIndex,
    );
  }
}

/// Immutable state class for LearnPage.
///
/// Composed of focused substates ([ui], [session], [combo], [binge],
/// [history], [difficulty]) for better organization.
///
/// [interaction] is computed from the per-question [session.questionInteractions]
/// map keyed by [session.currentQuestionIndex], enabling TikTok-feed scroll-back.
class LearnPageState {
  final LearnUIState ui;
  final SessionProgressState session;
  final ComboState combo;
  final BingeState binge;
  final AnswerHistoryState history;
  final DifficultyTrackingState difficulty;

  const LearnPageState({
    this.ui = const LearnUIState(),
    this.session = const SessionProgressState(),
    this.combo = const ComboState(),
    this.binge = const BingeState(),
    this.history = const AnswerHistoryState(),
    this.difficulty = const DifficultyTrackingState(),
  });

  /// Current question's interaction state, computed from the per-question map.
  QuestionInteractionState get interaction =>
      session.questionInteractions[session.currentQuestionIndex] ??
      const QuestionInteractionState();

  /// Get interaction state for a specific question index (for scroll-back).
  QuestionInteractionState interactionFor(int index) =>
      session.questionInteractions[index] ?? const QuestionInteractionState();

  /// Whether a specific question has been answered.
  bool isQuestionAnswered(int index) =>
      session.questionInteractions[index]?.hasAnswer ?? false;

  LearnPageState copyWith({
    // UI
    bool? isLoading,
    bool? isLoadingMore,
    bool? isLoadingSolution,
    bool? isAnalyzing,
    String? errorMessage,
    bool clearErrorMessage = false,
    int? currentTipIndex,
    // Session
    List<StudySessionQuestion>? questions,
    int? currentQuestionIndex,
    int? score,
    bool? isStudySessionFinished,
    List<String>? currentSubtopics,
    List<Map<String, dynamic>>? analysisResults,
    bool clearAnalysisResults = false,
    bool? hasReachedEnd,
    bool? quotaExhausted,
    // Combo
    int? sessionCorrectStreak,
    double? comboMultiplier,
    int? comboXPBonus,
    bool? comboShieldAvailable,
    int? comebackCounter,
    int? comebackTargetStreak,
    AnswerFeedbackEvent? lastAnswerFeedback,
    bool clearLastAnswerFeedback = false,
    // Binge
    int? batchesCompleted,
    double? bingeMultiplier,
    int? midSessionBonusXP,
    int? estimatedSessionXP,
    // History
    List<int>? userAnswerIndices,
    List<bool>? answerHistory,
    Map<String, List<bool>>? topicAnswerHistory,
    // Difficulty
    List<String>? inputTopics,
    List<String>? activeTopics,
    int? selectedDifficultyIndex,
    Map<String, int>? topicDifficultyIndex,
    bool? isDifficultyDropdownOpen,
    int? transitionQuestionsRemaining,
    Map<String, int>? pendingDifficultyIndex,
    // Interaction (per-question)
    int? selectedOption,
    bool clearSelectedOption = false,
    List<int>? selectedMultiAnswers,
    bool? multiAnswerSubmitted,
    String? submittedWrittenAnswer,
    bool clearSubmittedWrittenAnswer = false,
    bool? writtenAnswerResult,
    bool clearWrittenAnswerResult = false,
    bool? isShowingSolution,
    String? solutionText,
    bool clearSolutionText = false,
    List<int>? orderingArrangement,
    bool? orderingSubmitted,
    Map<String, String>? matchingPairs,
    bool? matchingSubmitted,
  }) {
    // Determine effective question index for interaction updates
    final effectiveIndex = currentQuestionIndex ?? session.currentQuestionIndex;

    // Check if any interaction fields are being modified
    final hasInteractionUpdate = selectedOption != null ||
        clearSelectedOption ||
        selectedMultiAnswers != null ||
        multiAnswerSubmitted != null ||
        submittedWrittenAnswer != null ||
        clearSubmittedWrittenAnswer ||
        writtenAnswerResult != null ||
        clearWrittenAnswerResult ||
        isShowingSolution != null ||
        isLoadingSolution != null ||
        solutionText != null ||
        clearSolutionText ||
        orderingArrangement != null ||
        orderingSubmitted != null ||
        matchingPairs != null ||
        matchingSubmitted != null;

    // Build updated questionInteractions map if interaction fields changed
    Map<int, QuestionInteractionState>? updatedInteractions;
    if (hasInteractionUpdate) {
      final currentInteraction = session.questionInteractions[effectiveIndex] ??
          const QuestionInteractionState();
      final newInteraction = currentInteraction.copyWith(
        selectedOption: selectedOption,
        clearSelectedOption: clearSelectedOption,
        selectedMultiAnswers: selectedMultiAnswers,
        multiAnswerSubmitted: multiAnswerSubmitted,
        submittedWrittenAnswer: submittedWrittenAnswer,
        clearSubmittedWrittenAnswer: clearSubmittedWrittenAnswer,
        writtenAnswerResult: writtenAnswerResult,
        clearWrittenAnswerResult: clearWrittenAnswerResult,
        isShowingSolution: isShowingSolution,
        isLoadingSolution: isLoadingSolution,
        solutionText: solutionText,
        clearSolutionText: clearSolutionText,
        orderingArrangement: orderingArrangement,
        orderingSubmitted: orderingSubmitted,
        matchingPairs: matchingPairs,
        matchingSubmitted: matchingSubmitted,
      );
      updatedInteractions = {
        ...session.questionInteractions,
        effectiveIndex: newInteraction,
      };
    }

    return LearnPageState(
      ui: ui.copyWith(
        isLoading: isLoading,
        isLoadingMore: isLoadingMore,
        isAnalyzing: isAnalyzing,
        errorMessage: errorMessage,
        clearErrorMessage: clearErrorMessage,
        currentTipIndex: currentTipIndex,
      ),
      session: session.copyWith(
        questions: questions,
        currentQuestionIndex: currentQuestionIndex,
        score: score,
        isStudySessionFinished: isStudySessionFinished,
        currentSubtopics: currentSubtopics,
        analysisResults: analysisResults,
        clearAnalysisResults: clearAnalysisResults,
        hasReachedEnd: hasReachedEnd,
        quotaExhausted: quotaExhausted,
        questionInteractions: updatedInteractions,
      ),
      combo: combo.copyWith(
        sessionCorrectStreak: sessionCorrectStreak,
        comboMultiplier: comboMultiplier,
        comboXPBonus: comboXPBonus,
        comboShieldAvailable: comboShieldAvailable,
        comebackCounter: comebackCounter,
        comebackTargetStreak: comebackTargetStreak,
        lastAnswerFeedback: lastAnswerFeedback,
        clearLastAnswerFeedback: clearLastAnswerFeedback,
      ),
      binge: binge.copyWith(
        batchesCompleted: batchesCompleted,
        bingeMultiplier: bingeMultiplier,
        midSessionBonusXP: midSessionBonusXP,
        estimatedSessionXP: estimatedSessionXP,
      ),
      history: history.copyWith(
        userAnswerIndices: userAnswerIndices,
        answerHistory: answerHistory,
        topicAnswerHistory: topicAnswerHistory,
      ),
      difficulty: difficulty.copyWith(
        inputTopics: inputTopics,
        activeTopics: activeTopics,
        selectedDifficultyIndex: selectedDifficultyIndex,
        topicDifficultyIndex: topicDifficultyIndex,
        isDifficultyDropdownOpen: isDifficultyDropdownOpen,
        transitionQuestionsRemaining: transitionQuestionsRemaining,
        pendingDifficultyIndex: pendingDifficultyIndex,
      ),
    );
  }

  /// Initial state
  factory LearnPageState.initial() => const LearnPageState();

  /// Whether the navigation bar should be hidden
  bool get shouldHideNavBar =>
      ui.isLoading ||
      (session.questions.isNotEmpty && !session.isStudySessionFinished);

  /// Current question if available
  StudySessionQuestion? get currentQuestion {
    if (session.currentQuestionIndex < session.questions.length &&
        session.questions.isNotEmpty) {
      return session.questions[session.currentQuestionIndex];
    }
    return null;
  }

  /// Whether an answer has been submitted for the current question
  bool get hasSubmittedAnswer => interaction.hasAnswer;

  /// Total number of answered questions (includes skipped)
  int get totalAnswered => history.userAnswerIndices.length;

  /// Number of actually answered questions (excludes skipped -2 markers)
  int get actualAnswered =>
      history.userAnswerIndices.where((i) => i != -2).length;

  /// Number of actually correct answers (from validation results, not inflated score)
  int get actualCorrect => history.answerHistory.where((a) => a).length;
}

/// Difficulty levels available for study sessions
class DifficultyLevels {
  static const List<String> values = [
    'Warmup',       // 0 – trivially easy, definitions, recognition
    'Beginner',     // 1 – easy recall, basic concepts
    'Intermediate', // 2 – apply concepts, analyze scenarios
    'Advanced',     // 3 – multi-step, synthesis
    'Expert',       // 4 – graduate level, edge cases, prove/derive
  ];
  static const int defaultIndex = 0; // Warmup – ramp up via adaptive difficulty

  static String getLevel(int index) {
    return values[index.clamp(0, values.length - 1)];
  }
}
