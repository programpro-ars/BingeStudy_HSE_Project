import 'package:flutter/material.dart';
import '../../../../core/app_theme.dart';
import '../../../../domain/entities/study_session_question.dart';
import '../../../widgets/learn/learn_widgets.dart';

/// Per-card interaction state for the review feed.
class ReviewCardInteraction {
  final int? selectedOption;
  final List<int> selectedMultiAnswers;
  final bool multiAnswerSubmitted;
  final String? writtenAnswer;
  final bool writtenAnswerSubmitted;
  final List<int> orderingArrangement;
  final bool orderingSubmitted;
  final Map<String, String> matchingPairs;
  final bool matchingSubmitted;

  const ReviewCardInteraction({
    this.selectedOption,
    this.selectedMultiAnswers = const [],
    this.multiAnswerSubmitted = false,
    this.writtenAnswer,
    this.writtenAnswerSubmitted = false,
    this.orderingArrangement = const [],
    this.orderingSubmitted = false,
    this.matchingPairs = const {},
    this.matchingSubmitted = false,
  });

  bool get hasAnswer =>
      selectedOption != null ||
      multiAnswerSubmitted ||
      writtenAnswerSubmitted ||
      orderingSubmitted ||
      matchingSubmitted;
}

/// A single full-screen page in the review TikTok feed.
class ReviewFeedPage extends StatefulWidget {
  final StudySessionQuestion question;
  final int questionIndex;
  final ReviewCardInteraction interaction;
  final bool isReadOnly;
  final String Function(String) t;

  // Answer callbacks
  final void Function(int) onOptionSelected;
  final void Function(int) onMultiAnswerToggle;
  final VoidCallback onMultiAnswerSubmit;
  final void Function(String) onWrittenAnswerSubmit;
  final void Function(List<int>) onOrderingReorder;
  final VoidCallback onOrderingSubmit;
  final void Function(String, String) onMatchingPairSelect;
  final void Function(String) onMatchingPairRemove;
  final VoidCallback onMatchingSubmit;

  const ReviewFeedPage({
    super.key,
    required this.question,
    required this.questionIndex,
    required this.interaction,
    required this.isReadOnly,
    required this.t,
    required this.onOptionSelected,
    required this.onMultiAnswerToggle,
    required this.onMultiAnswerSubmit,
    required this.onWrittenAnswerSubmit,
    required this.onOrderingReorder,
    required this.onOrderingSubmit,
    required this.onMatchingPairSelect,
    required this.onMatchingPairRemove,
    required this.onMatchingSubmit,
  });

  @override
  State<ReviewFeedPage> createState() => _ReviewFeedPageState();
}

class _ReviewFeedPageState extends State<ReviewFeedPage>
    with TickerProviderStateMixin {
  late final AnimationController _shakeController;
  late final AnimationController _scaleController;
  late final TextEditingController _writtenController;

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
      lowerBound: 0.95,
      upperBound: 1.0,
      value: 1.0,
    );
    _writtenController = TextEditingController();
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _scaleController.dispose();
    _writtenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final ix = widget.interaction;

    Widget questionWidget = switch (q.type) {
      QuestionType.written => WrittenQuestion(
          question: q,
          questionIndex: widget.questionIndex,
          controller: _writtenController,
          submittedAnswer: ix.writtenAnswerSubmitted ? (ix.writtenAnswer ?? '') : null,
          answerResult: ix.writtenAnswerSubmitted
              ? q.validateAnswer(writtenAnswer: ix.writtenAnswer ?? '')
              : null,
          questionLabel: widget.t('question'),
          typeAnswerHint: widget.t('type_answer'),
          submitAnswerLabel: widget.t('submit_answer'),
          goodJobLabel: widget.t('good_job'),
          modelAnswerLabel: widget.t('model_answer'),
          onSubmit: () =>
              widget.onWrittenAnswerSubmit(_writtenController.text.trim()),
        ),
      QuestionType.multipleAnswer => MultipleAnswerQuestion(
          question: q,
          questionIndex: widget.questionIndex,
          selectedAnswers: ix.selectedMultiAnswers,
          isSubmitted: ix.multiAnswerSubmitted,
          questionLabel: widget.t('question'),
          selectAnswersLabel: widget.t('select_answers'),
          confirmSelectionLabel: widget.t('confirm_selection'),
          errorLabel: widget.t('error_loading_question'),
          onToggleAnswer: widget.onMultiAnswerToggle,
          onSubmit: widget.onMultiAnswerSubmit,
        ),
      QuestionType.trueFalse => TrueFalseQuestion(
          question: q,
          questionIndex: widget.questionIndex,
          selectedOption: ix.selectedOption,
          questionLabel: widget.t('question'),
          trueLabel: widget.t('true_option'),
          falseLabel: widget.t('false_option'),
          onAnswerSelected: widget.onOptionSelected,
        ),
      QuestionType.ordering => OrderingQuestion(
          question: q,
          questionIndex: widget.questionIndex,
          currentOrder: ix.orderingArrangement,
          submitted: ix.orderingSubmitted,
          questionLabel: widget.t('question'),
          submitLabel: widget.t('submit_answer'),
          dragHintLabel: widget.t('hold_drag_reorder'),
          onReorder: widget.onOrderingReorder,
          onSubmit: widget.onOrderingSubmit,
        ),
      QuestionType.matching => MatchingQuestion(
          question: q,
          questionIndex: widget.questionIndex,
          matchedPairs: ix.matchingPairs,
          submitted: ix.matchingSubmitted,
          questionLabel: widget.t('question'),
          submitLabel: widget.t('submit_answer'),
          onPairSelect: widget.onMatchingPairSelect,
          onPairRemove: widget.onMatchingPairRemove,
          onSubmit: widget.onMatchingSubmit,
        ),
      QuestionType.fillInTheBlank => MultipleChoiceQuestion(
          question: q,
          questionIndex: widget.questionIndex,
          selectedOption: ix.selectedOption,
          shakeAnimation: _shakeController,
          scaleAnimation: _scaleController,
          questionLabel: widget.t('question'),
          onAnswerSelected: widget.onOptionSelected,
        ),
      QuestionType.multipleChoice => MultipleChoiceQuestion(
          question: q,
          questionIndex: widget.questionIndex,
          selectedOption: ix.selectedOption,
          shakeAnimation: _shakeController,
          scaleAnimation: _scaleController,
          questionLabel: widget.t('question'),
          onAnswerSelected: widget.onOptionSelected,
        ),
    };

    if (widget.isReadOnly) {
      questionWidget = IgnorePointer(child: questionWidget);
    }

    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: questionWidget,
              ),
            ),
          ),
          if (ix.hasAnswer && !widget.isReadOnly)
            _SwipeDownHint(label: widget.t('swipe')),
        ],
      ),
    );
  }
}

/// Reused swipe-down hint (same as learn feed).
class _SwipeDownHint extends StatefulWidget {
  final String label;

  const _SwipeDownHint({required this.label});

  @override
  State<_SwipeDownHint> createState() => _SwipeDownHintState();
}

class _SwipeDownHintState extends State<_SwipeDownHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _bounce1;
  late final Animation<double> _bounce2;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _bounce1 = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeInOut),
      ),
    );
    _bounce2 = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.1, 0.7, curve: Curves.easeInOut),
      ),
    );
    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.7), weight: 20),
      TweenSequenceItem(tween: ConstantTween(0.7), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 0.7, end: 0.0), weight: 30),
    ]).animate(_controller);
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.textPrimary.withValues(alpha: 0.6);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Opacity(
        opacity: _opacity.value,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.translate(
              offset: Offset(0, _bounce1.value),
              child: Icon(Icons.keyboard_arrow_down, color: color, size: 28),
            ),
            Transform.translate(
              offset: Offset(0, _bounce2.value - 12),
              child: Icon(Icons.keyboard_arrow_down, color: color, size: 24),
            ),
            Text(
              widget.label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
