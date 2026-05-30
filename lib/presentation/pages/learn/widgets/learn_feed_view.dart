import 'package:flutter/material.dart';
import '../learn_page_state.dart';
import 'feed_loading_card.dart';
import 'feed_session_complete_card.dart';
import 'learn_feed_page.dart';

/// TikTok-style vertical scrolling feed of quiz questions.
///
/// Uses [PageView.builder] with vertical scroll and snap physics.
/// Each page is a full-screen [LearnFeedPage] rendering one question.
/// Appends a loading page or end-of-session card as the last page.
///
/// When a question's content overflows the screen, the PageView is locked
/// and the inner scroll handles gestures. Overscroll at the boundary
/// triggers a programmatic page transition ("scroll-then-snap").
class LearnFeedView extends StatefulWidget {
  final LearnPageState state;
  final PageController pageController;
  final String Function(String) t;

  // Page change callback (for controller.setCurrentPage)
  final void Function(int) onPageChanged;

  // Session finish callback (for end-of-session card)
  final VoidCallback onFinish;

  // Answer callbacks (first param is always questionIndex)
  final void Function(int, int) onAnswerTapped;
  final void Function(int) onMultiAnswerSubmit;
  final void Function(int, int) onMultiAnswerToggle;
  final void Function(int, String) onWrittenAnswerSubmit;
  final void Function(int, int) onTrueFalseSelected;
  final void Function(int, List<int>) onOrderingReorder;
  final void Function(int) onOrderingSubmit;
  final void Function(int, String, String) onMatchingPairSelect;
  final void Function(int, String) onMatchingPairRemove;
  final void Function(int) onMatchingSubmit;

  const LearnFeedView({
    super.key,
    required this.state,
    required this.pageController,
    required this.t,
    required this.onAnswerTapped,
    required this.onMultiAnswerSubmit,
    required this.onMultiAnswerToggle,
    required this.onWrittenAnswerSubmit,
    required this.onTrueFalseSelected,
    required this.onOrderingReorder,
    required this.onOrderingSubmit,
    required this.onPageChanged,
    required this.onFinish,
    required this.onMatchingPairSelect,
    required this.onMatchingPairRemove,
    required this.onMatchingSubmit,
  });

  @override
  State<LearnFeedView> createState() => _LearnFeedViewState();
}

class _LearnFeedViewState extends State<LearnFeedView> {
  final Set<int> _overflowingPages = {};
  int _currentPageIndex = 0;
  bool _isAnimating = false;

  bool get _currentPageOverflows =>
      _overflowingPages.contains(_currentPageIndex);

  @override
  void initState() {
    super.initState();
    widget.pageController.addListener(_onPageScroll);
  }

  @override
  void didUpdateWidget(LearnFeedView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageController != widget.pageController) {
      oldWidget.pageController.removeListener(_onPageScroll);
      widget.pageController.addListener(_onPageScroll);
    }
  }

  @override
  void dispose() {
    widget.pageController.removeListener(_onPageScroll);
    super.dispose();
  }

  void _onPageScroll() {
    final page = widget.pageController.page?.round() ?? 0;
    if (page != _currentPageIndex) {
      setState(() => _currentPageIndex = page);
    }
  }

  void _onOverflowChanged(int pageIndex, bool overflows) {
    setState(() {
      if (overflows) {
        _overflowingPages.add(pageIndex);
      } else {
        _overflowingPages.remove(pageIndex);
      }
    });
  }

  void _onBoundaryOverscroll(int direction) {
    if (_isAnimating) return;
    final targetPage = _currentPageIndex + direction;
    final questionCount = widget.state.session.questions.length;
    final quotaExhausted = widget.state.session.quotaExhausted;
    final visibleQuestionCount = quotaExhausted
        ? (widget.state.session.currentQuestionIndex + 1)
            .clamp(0, questionCount)
        : questionCount;
    final showEndCard = !quotaExhausted &&
        widget.state.session.hasReachedEnd &&
        !widget.state.ui.isLoadingMore;
    final showLoadingCard = !quotaExhausted &&
        widget.state.ui.isLoadingMore &&
        !widget.state.session.hasReachedEnd;
    final itemCount = visibleQuestionCount +
        (showEndCard ? 1 : 0) +
        (showLoadingCard ? 1 : 0);

    if (targetPage < 0 || targetPage >= itemCount) return;

    _isAnimating = true;
    widget.pageController
        .animateToPage(
      targetPage,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    )
        .then((_) {
      _isAnimating = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final questionCount = widget.state.session.questions.length;
    final quotaExhausted = widget.state.session.quotaExhausted;

    // When quota is exhausted, cap visible pages to current question + 1
    // so the user can scroll back to review but not forward to new questions.
    final visibleQuestionCount = quotaExhausted
        ? (widget.state.session.currentQuestionIndex + 1)
            .clamp(0, questionCount)
        : questionCount;

    final showEndCard = !quotaExhausted &&
        widget.state.session.hasReachedEnd &&
        !widget.state.ui.isLoadingMore;
    final showLoadingCard = !quotaExhausted &&
        widget.state.ui.isLoadingMore &&
        !widget.state.session.hasReachedEnd;
    final itemCount = visibleQuestionCount +
        (showEndCard ? 1 : 0) +
        (showLoadingCard ? 1 : 0);

    // Disable PageView scrolling when keyboard is open or current page overflows
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    final lockPageView = keyboardOpen || _currentPageOverflows;

    return PageView.builder(
      controller: widget.pageController,
      scrollDirection: Axis.vertical,
      physics: lockPageView
          ? const NeverScrollableScrollPhysics()
          : const _FeedPageScrollPhysics(),
      itemCount: itemCount,
      onPageChanged: widget.onPageChanged,
      itemBuilder: (context, index) {
        // Loading card — shown while next batch is generating
        if (showLoadingCard && index == visibleQuestionCount) {
          return FeedLoadingCard(t: widget.t);
        }

        // End-of-session card
        if (index >= visibleQuestionCount) {
          return FeedSessionCompleteCard(
            score: widget.state.actualCorrect,
            totalAnswered: widget.state.actualAnswered,
            t: widget.t,
            onFinish: widget.onFinish,
          );
        }

        final question = widget.state.session.questions[index];
        final interaction = widget.state.interactionFor(index);
        final viewingPage = widget.pageController.hasClients
            ? (widget.pageController.page?.round() ?? 0)
            : 0;
        final isReadOnly = index < viewingPage &&
            widget.state.isQuestionAnswered(index);

        return LearnFeedPage(
          key: ValueKey('feed_page_$index'),
          question: question,
          questionIndex: index,
          interaction: interaction,
          isReadOnly: isReadOnly,
          t: widget.t,
          onAnswerTapped: (optionIdx) => widget.onAnswerTapped(index, optionIdx),
          onMultiAnswerSubmit: () => widget.onMultiAnswerSubmit(index),
          onMultiAnswerToggle: (optionIdx) => widget.onMultiAnswerToggle(index, optionIdx),
          onWrittenAnswerSubmit: (answer) => widget.onWrittenAnswerSubmit(index, answer),
          onTrueFalseSelected: (optionIdx) => widget.onTrueFalseSelected(index, optionIdx),
          onOrderingReorder: (order) => widget.onOrderingReorder(index, order),
          onOrderingSubmit: () => widget.onOrderingSubmit(index),
          estimatedSessionXP: widget.state.binge.estimatedSessionXP,
          lastFeedback: widget.state.combo.lastAnswerFeedback,
          onMatchingPairSelect: (term, def) => widget.onMatchingPairSelect(index, term, def),
          onMatchingPairRemove: (term) => widget.onMatchingPairRemove(index, term),
          onMatchingSubmit: () => widget.onMatchingSubmit(index),
          onOverflowChanged: _onOverflowChanged,
          onBoundaryOverscroll: _onBoundaryOverscroll,
        );
      },
    );
  }
}

/// Custom scroll physics that snaps to pages like TikTok.
/// Prevents over-scrolling past the first page (no pull-down bounce at top).
class _FeedPageScrollPhysics extends PageScrollPhysics {
  const _FeedPageScrollPhysics() : super();

  @override
  _FeedPageScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return const _FeedPageScrollPhysics();
  }

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) {
    // Prevent scrolling past the top (before the first page)
    if (value < position.minScrollExtent) {
      return value - position.minScrollExtent;
    }
    return super.applyBoundaryConditions(position, value);
  }

  @override
  SpringDescription get spring => const SpringDescription(
        mass: 0.5,
        stiffness: 100,
        damping: 14,
      );
}
