import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/usecase_providers.dart';
import '../../../../core/services/exam/content_filter_service.dart';
import '../../../../core/utils/app_exceptions.dart';
import '../../../../core/utils/security_utils.dart';
import '../../../../domain/entities/study_session_question.dart';
import '../../../../domain/usecases/generate_study_session_usecase.dart';
import 'hook_mini_app_state.dart';

/// Riverpod provider for [HookMiniAppController].
///
/// Keyed by language code. Auto-disposed when the onboarding page is left.
final hookMiniAppControllerProvider =
    Provider.autoDispose.family<HookMiniAppController, String>((ref, language) {
  final controller = HookMiniAppController(
    generateUseCase: ref.read(generateStudySessionProvider),
    getLanguage: () => language,
  );
  ref.onDispose(controller.dispose);
  return controller;
});

/// Controller for the onboarding hook mini app.
///
/// Manages topic submission, question generation, answer validation,
/// and score tracking.
class HookMiniAppController extends ChangeNotifier {
  final GenerateStudySessionUseCase _generateUseCase;
  final String Function() _getLanguage;

  HookMiniAppState _state = const HookMiniAppState();
  HookMiniAppState get state => _state;

  HookMiniAppController({
    required GenerateStudySessionUseCase generateUseCase,
    required String Function() getLanguage,
  })  : _generateUseCase = generateUseCase,
        _getLanguage = getLanguage;

  /// Submit a topic and generate 5 quiz questions.
  Future<void> submitTopic(String topic) async {
    final trimmed = topic.trim();
    if (trimmed.isEmpty) return;

    final sanitized = SecurityUtils.sanitizeForPrompt(trimmed);
    final rejection = ContentFilterService.validateTopic(sanitized);
    if (rejection != null) {
      _state = _state.copyWith(
        errorMessage: () => 'hook_error_generation',
      );
      notifyListeners();
      return;
    }

    _state = _state.copyWith(
      phase: HookPhase.loading,
      topic: trimmed,
      errorMessage: () => null,
    );
    notifyListeners();

    try {
      final language = _getLanguage();
      // Use lightweight hook-specific generation: shorter prompt, lower
      // temperature, smaller token cap. Requests exactly 5 questions
      // (1 per type) directly via the prompt instead of generating 10
      // and filtering down.
      final questions = await _generateUseCase.callHook(
        trimmed,
        language: language,
      ).timeout(const Duration(seconds: 70));

      // Reorder to optimal engagement sequence (MC→TF→FIB→Order→Match)
      final sorted = _pickOnePerType(questions);

      if (sorted.isEmpty) {
        _state = _state.copyWith(
          phase: HookPhase.topicInput,
          errorMessage: () => 'hook_error_generation',
        );
      } else {
        _state = _state.copyWith(
          phase: HookPhase.quiz,
          questions: sorted,
          currentQuestionIndex: 0,
          score: 0,
          answeredCorrectly: [],
        );
      }
    } on GenerationException {
      _state = _state.copyWith(
        phase: HookPhase.topicInput,
        errorMessage: () => 'hook_error_generation',
      );
    } catch (e) {
      _state = _state.copyWith(
        phase: HookPhase.topicInput,
        errorMessage: () => 'hook_error_network',
      );
    }
    notifyListeners();
  }

  /// Record an answer and advance to the next question or results.
  void recordAnswer(bool correct) {
    final newScore = _state.score + (correct ? 1 : 0);
    final newAnswered = [..._state.answeredCorrectly, correct];

    if (_state.isLastQuestion) {
      _state = _state.copyWith(
        phase: HookPhase.results,
        score: newScore,
        answeredCorrectly: newAnswered,
      );
    } else {
      _state = _state.copyWith(
        currentQuestionIndex: _state.currentQuestionIndex + 1,
        score: newScore,
        answeredCorrectly: newAnswered,
      );
    }
    notifyListeners();
  }

  /// Go back to topic input to retry.
  void retry() {
    _state = const HookMiniAppState();
    notifyListeners();
  }

  /// Pick exactly 1 question of each target type in optimal engagement order:
  /// MC first (familiar), TF (quick), FIB (interactive), ordering (drag), matching (finale).
  /// Falls back to any available types if some targets are missing.
  List<StudySessionQuestion> _pickOnePerType(
      List<StudySessionQuestion> questions) {
    const targetTypes = [
      QuestionType.multipleChoice,
      QuestionType.trueFalse,
      QuestionType.fillInTheBlank,
      QuestionType.ordering,
      QuestionType.matching,
    ];

    // Group by type
    final byType = <QuestionType, List<StudySessionQuestion>>{};
    for (final q in questions) {
      (byType[q.type] ??= []).add(q);
    }

    // Pick 1 of each target type (in order)
    final result = <StudySessionQuestion>[];
    final usedTypes = <QuestionType>{};
    for (final type in targetTypes) {
      final candidates = byType[type];
      if (candidates != null && candidates.isNotEmpty) {
        result.add(candidates.first);
        usedTypes.add(type);
      }
    }

    // If we have fewer than 5, fill with remaining questions of any type
    if (result.length < 5) {
      for (final q in questions) {
        if (result.length >= 5) break;
        if (!result.contains(q)) {
          result.add(q);
        }
      }
    }

    return result.take(5).toList();
  }
}
