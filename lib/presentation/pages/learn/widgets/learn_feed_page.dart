import 'package:flutter/material.dart';
import '../../../../core/app_theme.dart';
import '../../../../domain/entities/study_session_question.dart';
import '../../../widgets/learn/learn_widgets.dart';
import '../learn_page_state.dart';

/// A single full-screen page in the TikTok-style quiz feed.
///
/// Renders the question using the appropriate widget for its type.
/// When [isReadOnly] is true (scroll-back to previously answered question),
/// interaction is disabled and the submitted answer is shown.
///
/// Detects whether content overflows the available height and reports via
/// [onOverflowChanged]. When the user overscrolls past a boundary,
/// [onBoundaryOverscroll] is called to trigger a programmatic page transition.
class LearnFeedPage extends StatefulWidget {
  final StudySessionQuestion question;
  final int questionIndex;
  final QuestionInteractionState interaction;
  final bool isReadOnly;
  final String Function(String) t;

  // Answer callbacks
  final void Function(int) onAnswerTapped;
  final VoidCallback onMultiAnswerSubmit;
  final void Function(int) onMultiAnswerToggle;
  final void Function(String) onWrittenAnswerSubmit;
  final void Function(int) onTrueFalseSelected;
  final void Function(List<int>) onOrderingReorder;
  final VoidCallback onOrderingSubmit;
  final void Function(String, String) onMatchingPairSelect;
  final void Function(String) onMatchingPairRemove;
  final VoidCallback onMatchingSubmit;

  // XP badge data
  final int estimatedSessionXP;
  final AnswerFeedbackEvent? lastFeedback;

  // Scroll-then-snap callbacks
  final void Function(int questionIndex, bool overflows) onOverflowChanged;
  final void Function(int direction) onBoundaryOverscroll;

  const LearnFeedPage({
    super.key,
    required this.question,
    required this.questionIndex,
    required this.interaction,
    required this.isReadOnly,
    required this.t,
    required this.estimatedSessionXP,
    this.lastFeedback,
    required this.onAnswerTapped,
    required this.onMultiAnswerSubmit,
    required this.onMultiAnswerToggle,
    required this.onWrittenAnswerSubmit,
    required this.onTrueFalseSelected,
    required this.onOrderingReorder,
    required this.onOrderingSubmit,
    required this.onMatchingPairSelect,
    required this.onMatchingPairRemove,
    required this.onMatchingSubmit,
    required this.onOverflowChanged,
    required this.onBoundaryOverscroll,
  });

  @override
  State<LearnFeedPage> createState() => _LearnFeedPageState();
}

class _LearnFeedPageState extends State<LearnFeedPage>
    with TickerProviderStateMixin {
  late final AnimationController _shakeController;
  late final AnimationController _scaleController;
  late final TextEditingController _writtenAnswerController;
  late final ScrollController _scrollController;

  bool _contentOverflows = false;
  double _accumulatedOverscroll = 0.0;
  bool _transitionTriggered = false;

  static const double _overscrollThreshold = 80.0;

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
    _writtenAnswerController = TextEditingController();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkOverflow());
  }

  @override
  void didUpdateWidget(LearnFeedPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Content may have changed (e.g. explanation appeared after answering)
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkOverflow());
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _scaleController.dispose();
    _writtenAnswerController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _checkOverflow() {
    if (!mounted || !_scrollController.hasClients) return;
    final overflows = _scrollController.position.maxScrollExtent > 0;
    if (overflows != _contentOverflows) {
      _contentOverflows = overflows;
      widget.onOverflowChanged(widget.questionIndex, overflows);
    }
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification is ScrollEndNotification) {
      _accumulatedOverscroll = 0.0;
      _transitionTriggered = false;
    }
    return false; // don't consume — let inner listeners see it
  }

  bool _onOverscrollNotification(OverscrollNotification notification) {
    if (!_contentOverflows) return false;
    // Skip when keyboard is open (written questions)
    if (MediaQuery.of(context).viewInsets.bottom > 0) return false;

    _accumulatedOverscroll += notification.overscroll;

    if (!_transitionTriggered) {
      if (_accumulatedOverscroll > _overscrollThreshold &&
          (widget.interaction.hasAnswer || widget.isReadOnly)) {
        // Overscrolled at bottom — go to next page (only if answered)
        _transitionTriggered = true;
        widget.onBoundaryOverscroll(1);
      } else if (_accumulatedOverscroll < -_overscrollThreshold) {
        // Overscrolled at top — go to previous page (always allowed)
        _transitionTriggered = true;
        widget.onBoundaryOverscroll(-1);
      }
    }
    return true; // consume the notification
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final ix = widget.interaction;

    Widget questionWidget = switch (q.type) {
      QuestionType.written => WrittenQuestion(
          question: q,
          questionIndex: widget.questionIndex,
          controller: _writtenAnswerController,
          submittedAnswer: ix.submittedWrittenAnswer,
          answerResult: ix.writtenAnswerResult,
          questionLabel: widget.t('question'),
          typeAnswerHint: widget.t('type_answer'),
          submitAnswerLabel: widget.t('submit_answer'),
          goodJobLabel: widget.t('good_job'),
          modelAnswerLabel: widget.t('model_answer'),
          onSubmit: () =>
              widget.onWrittenAnswerSubmit(_writtenAnswerController.text.trim()),
          actionButtons: const SizedBox.shrink(),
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
          actionButtons: const SizedBox.shrink(),
        ),
      QuestionType.trueFalse => TrueFalseQuestion(
          question: q,
          questionIndex: widget.questionIndex,
          selectedOption: ix.selectedOption,
          questionLabel: widget.t('question'),
          trueLabel: widget.t('true_option'),
          falseLabel: widget.t('false_option'),
          onAnswerSelected: widget.onTrueFalseSelected,
          actionButtons: const SizedBox.shrink(),
        ),
      QuestionType.fillInTheBlank => FillInBlankQuestion(
          question: q,
          questionIndex: widget.questionIndex,
          selectedOption: ix.selectedOption,
          shakeAnimation: _shakeController,
          scaleAnimation: _scaleController,
          questionLabel: widget.t('question'),
          onAnswerSelected: widget.onAnswerTapped,
          actionButtons: const SizedBox.shrink(),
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
          actionButtons: const SizedBox.shrink(),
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
          actionButtons: const SizedBox.shrink(),
        ),
      QuestionType.multipleChoice => MultipleChoiceQuestion(
          question: q,
          questionIndex: widget.questionIndex,
          selectedOption: ix.selectedOption,
          shakeAnimation: _shakeController,
          scaleAnimation: _scaleController,
          questionLabel: widget.t('question'),
          onAnswerSelected: widget.onAnswerTapped,
          actionButtons: const SizedBox.shrink(),
        ),
    };

    // Disable interaction for read-only pages (scroll-back to answered questions)
    if (widget.isReadOnly) {
      questionWidget = IgnorePointer(child: questionWidget);
    }

    final bottomInset = MediaQuery.of(context).viewPadding.bottom;

    return Stack(
      children: [
        SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return NotificationListener<ScrollNotification>(
                      onNotification: _onScrollNotification,
                      child: NotificationListener<OverscrollNotification>(
                        onNotification: _onOverscrollNotification,
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          physics: const ClampingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight - 48, // minus vertical padding
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                XPFeedBadge(
                                  estimatedSessionXP:
                                      widget.estimatedSessionXP,
                                  lastFeedback: widget.lastFeedback,
                                ),
                                questionWidget,
                                // Shift visual center slightly upward
                                const SizedBox(height: 32),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Swipe-down hint after answering — always present to reserve space
              Padding(
                padding: EdgeInsets.only(bottom: bottomInset),
                child: Visibility(
                  visible: ix.hasAnswer && !widget.isReadOnly,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: _SwipeDownHint(label: widget.t('swipe')),
                ),
              ),
            ],
          ),
        ),
        // Top gradient shadow
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 70,
          child: IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: AppTheme.isDark
                      ? [Colors.white.withValues(alpha: 0.04), Colors.transparent]
                      : [Colors.black.withValues(alpha: 0.06), Colors.transparent],
                ),
              ),
            ),
          ),
        ),
        // Bottom gradient shadow
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: 70,
          child: IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: AppTheme.isDark
                      ? [Colors.transparent, Colors.white.withValues(alpha: 0.04)]
                      : [Colors.transparent, Colors.black.withValues(alpha: 0.06)],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Animated bouncing chevron hint that tells the user to swipe down.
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
      builder: (context, child) => FadeTransition(
        opacity: _opacity,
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
