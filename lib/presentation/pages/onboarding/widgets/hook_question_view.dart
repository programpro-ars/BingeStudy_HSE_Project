import 'dart:async';

import 'package:flutter/cupertino.dart';

import '../../../../core/services/platform/haptic_service.dart';
import '../../../../core/services/platform/sound_service.dart';
import '../../../../domain/entities/study_session_question.dart';
import '../../../widgets/learn/learn_widgets.dart';

/// Renders a single question in the hook mini app with its own
/// interaction state (selected option, written answer, etc.).
///
/// Reuses the existing question widgets from the main learn experience.
class HookQuestionView extends StatefulWidget {
  final StudySessionQuestion question;
  final int questionIndex;
  final int totalQuestions;
  final String Function(String) t;
  final ValueChanged<bool> onAnswered;
  final IHapticService haptics;
  final ISoundService sound;

  const HookQuestionView({
    super.key,
    required this.question,
    required this.questionIndex,
    required this.totalQuestions,
    required this.t,
    required this.onAnswered,
    required this.haptics,
    required this.sound,
  });

  @override
  State<HookQuestionView> createState() => _HookQuestionViewState();
}

class _HookQuestionViewState extends State<HookQuestionView>
    with TickerProviderStateMixin {
  // MC / TF state
  int? _selectedOption;

  // Ordering state
  late List<int> _orderingArrangement;
  bool _orderingSubmitted = false;

  // Matching state
  final Map<String, String> _matchingPairs = {};
  bool _matchingSubmitted = false;

  // Animation controllers
  late AnimationController _shakeController;
  late AnimationController _scaleController;
  late Animation<double> _shakeAnimation;
  late Animation<double> _scaleAnimation;

  bool _answered = false;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
    _scaleAnimation = Tween<double>(begin: 1, end: 1.05).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeOutBack),
    );

    // Initialize ordering arrangement
    _orderingArrangement =
        List.generate(widget.question.options.length, (i) => i);
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  void _handleMCAnswer(int index) {
    if (_answered) return;
    setState(() {
      _selectedOption = index;
      _answered = true;
    });

    final correct = widget.question.validateAnswer(selectedIndex: index);

    if (correct) {
      _scaleController.forward().then((_) => _scaleController.reverse());
    } else {
      _shakeController.forward().then((_) => _shakeController.reset());
    }

    _autoAdvance(correct);
  }

  void _handleFIBAnswer(int index) {
    if (_answered) return;
    setState(() {
      _selectedOption = index;
      _answered = true;
    });

    final optionText = widget.question.options[index];
    final correct = widget.question.validateAnswer(writtenAnswer: optionText)
        || index == widget.question.correctIndex;

    if (correct) {
      _scaleController.forward().then((_) => _scaleController.reverse());
    } else {
      _shakeController.forward().then((_) => _shakeController.reset());
    }

    _autoAdvance(correct);
  }

  void _handleTFAnswer(int index) {
    _handleMCAnswer(index);
  }

  void _handleOrderingReorder(List<int> newOrder) {
    if (_answered) return;
    setState(() => _orderingArrangement = newOrder);
  }

  void _handleOrderingSubmit() {
    if (_answered) return;
    final correct = widget.question
        .validateAnswer(orderedIndices: _orderingArrangement);

    setState(() {
      _orderingSubmitted = true;
      _answered = true;
    });

    _autoAdvance(correct);
  }

  void _handleMatchingPairSelect(String term, String definition) {
    if (_answered) return;
    setState(() => _matchingPairs[term] = definition);
  }

  void _handleMatchingPairRemove(String term) {
    if (_answered) return;
    setState(() => _matchingPairs.remove(term));
  }

  void _handleMatchingSubmit() {
    if (_answered) return;
    final correct =
        widget.question.validateAnswer(userMatchPairs: _matchingPairs);

    setState(() {
      _matchingSubmitted = true;
      _answered = true;
    });

    _autoAdvance(correct);
  }

  void _autoAdvance(bool correct) {
    // Haptic + sound feedback
    if (correct) {
      widget.haptics.correctAnswer();
      try { widget.sound.correctAnswer(); } catch (_) {}
    } else {
      widget.haptics.wrongAnswer();
      try { widget.sound.wrongAnswer(); } catch (_) {}
    }

    final delay = correct
        ? const Duration(milliseconds: 500)
        : const Duration(milliseconds: 900);

    Timer(delay, () {
      if (mounted) widget.onAnswered(correct);
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final questionLabel = widget.t('question');

    const actionButtons = SizedBox.shrink();

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 16),
                _buildQuestionWidget(q, questionLabel, actionButtons),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionWidget(
    StudySessionQuestion q,
    String questionLabel,
    Widget actionButtons,
  ) {
    return switch (q.type) {
      QuestionType.multipleChoice => MultipleChoiceQuestion(
          question: q,
          questionIndex: widget.questionIndex,
          selectedOption: _selectedOption,
          shakeAnimation: _shakeAnimation,
          scaleAnimation: _scaleAnimation,
          questionLabel: questionLabel,
          totalQuestions: widget.totalQuestions,
          onAnswerSelected: _handleMCAnswer,
          actionButtons: actionButtons,
        ),
      QuestionType.trueFalse => TrueFalseQuestion(
          question: q,
          questionIndex: widget.questionIndex,
          selectedOption: _selectedOption,
          questionLabel: questionLabel,
          totalQuestions: widget.totalQuestions,
          trueLabel: widget.t('true_option'),
          falseLabel: widget.t('false_option'),
          onAnswerSelected: _handleTFAnswer,
          actionButtons: actionButtons,
        ),
      QuestionType.fillInTheBlank => FillInBlankQuestion(
          question: q,
          questionIndex: widget.questionIndex,
          selectedOption: _selectedOption,
          shakeAnimation: _shakeAnimation,
          scaleAnimation: _scaleAnimation,
          questionLabel: questionLabel,
          totalQuestions: widget.totalQuestions,
          onAnswerSelected: _handleFIBAnswer,
          actionButtons: actionButtons,
        ),
      QuestionType.ordering => OrderingQuestion(
          question: q,
          questionIndex: widget.questionIndex,
          currentOrder: _orderingArrangement,
          submitted: _orderingSubmitted,
          questionLabel: questionLabel,
          totalQuestions: widget.totalQuestions,
          submitLabel: widget.t('submit_answer'),
          dragHintLabel: widget.t('hold_drag_reorder'),
          onReorder: _handleOrderingReorder,
          onSubmit: _handleOrderingSubmit,
          actionButtons: actionButtons,
        ),
      QuestionType.matching => MatchingQuestion(
          question: q,
          questionIndex: widget.questionIndex,
          matchedPairs: _matchingPairs,
          submitted: _matchingSubmitted,
          questionLabel: questionLabel,
          totalQuestions: widget.totalQuestions,
          submitLabel: widget.t('submit_answer'),
          onPairSelect: _handleMatchingPairSelect,
          onPairRemove: _handleMatchingPairRemove,
          onSubmit: _handleMatchingSubmit,
          actionButtons: actionButtons,
        ),
      // Fallback for written/multipleAnswer (shouldn't appear in hook)
      _ => MultipleChoiceQuestion(
          question: q,
          questionIndex: widget.questionIndex,
          selectedOption: _selectedOption,
          shakeAnimation: _shakeAnimation,
          scaleAnimation: _scaleAnimation,
          questionLabel: questionLabel,
          totalQuestions: widget.totalQuestions,
          onAnswerSelected: _handleMCAnswer,
          actionButtons: actionButtons,
        ),
    };
  }
}
