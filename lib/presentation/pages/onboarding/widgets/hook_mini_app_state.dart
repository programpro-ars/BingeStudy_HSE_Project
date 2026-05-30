import '../../../../domain/entities/study_session_question.dart';

/// Phases of the hook mini app experience during onboarding.
enum HookPhase { topicInput, loading, quiz, results }

/// Immutable state for the hook mini app.
class HookMiniAppState {
  final HookPhase phase;
  final String topic;
  final List<StudySessionQuestion> questions;
  final int currentQuestionIndex;
  final int score;
  final List<bool> answeredCorrectly;
  final String? errorMessage;

  const HookMiniAppState({
    this.phase = HookPhase.topicInput,
    this.topic = '',
    this.questions = const [],
    this.currentQuestionIndex = 0,
    this.score = 0,
    this.answeredCorrectly = const [],
    this.errorMessage,
  });

  HookMiniAppState copyWith({
    HookPhase? phase,
    String? topic,
    List<StudySessionQuestion>? questions,
    int? currentQuestionIndex,
    int? score,
    List<bool>? answeredCorrectly,
    String? Function()? errorMessage,
  }) {
    return HookMiniAppState(
      phase: phase ?? this.phase,
      topic: topic ?? this.topic,
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      score: score ?? this.score,
      answeredCorrectly: answeredCorrectly ?? this.answeredCorrectly,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }

  StudySessionQuestion? get currentQuestion =>
      currentQuestionIndex < questions.length
          ? questions[currentQuestionIndex]
          : null;

  bool get isLastQuestion => currentQuestionIndex >= questions.length - 1;

  int get totalQuestions => questions.length;
}
