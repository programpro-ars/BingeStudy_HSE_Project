import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/bridge_providers.dart';
import 'hook_loading_view.dart';
import 'hook_mini_app_controller.dart';
import 'hook_mini_app_state.dart';
import 'hook_question_view.dart';
import 'hook_results_view.dart';
import 'hook_topic_input.dart';

/// Main assembler widget for the onboarding hook mini app.
///
/// Occupies a single slot in the onboarding PageView but manages
/// its own internal phase transitions via [AnimatedSwitcher].
class HookMiniAppPage extends ConsumerStatefulWidget {
  final String Function(String) t;
  final String language;
  final String? displayName;
  final String? avatarId;
  final VoidCallback onComplete;
  final VoidCallback onSkip;

  const HookMiniAppPage({
    super.key,
    required this.t,
    required this.language,
    required this.displayName,
    required this.avatarId,
    required this.onComplete,
    required this.onSkip,
  });

  @override
  ConsumerState<HookMiniAppPage> createState() => _HookMiniAppPageState();
}

class _HookMiniAppPageState extends ConsumerState<HookMiniAppPage>
    with AutomaticKeepAliveClientMixin {
  late HookMiniAppController _controller;
  final PageController _quizPageController = PageController();
  HookPhase _previousPhase = HookPhase.topicInput;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _controller = ref.read(hookMiniAppControllerProvider(widget.language));
    _controller.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChanged);
    _quizPageController.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    if (!mounted) return;
    final newPhase = _controller.state.phase;
    // Stop loading sound immediately on phase change — AnimatedSwitcher
    // delays widget disposal, so the HookLoadingView.dispose() fires too late.
    if (_previousPhase == HookPhase.loading && newPhase != HookPhase.loading) {
      try {
        ref.read(soundServiceProvider).stopLoadingLoop();
      } catch (_) {}
    }
    _previousPhase = newPhase;

    // Auto-scroll PageView to match controller's question index
    if (newPhase == HookPhase.quiz && _quizPageController.hasClients) {
      final targetPage = _controller.state.currentQuestionIndex;
      if (_quizPageController.page?.round() != targetPage) {
        _quizPageController.animateToPage(
          targetPage,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    // Keep the autoDispose provider alive while this widget is mounted.
    // Without this watch, Riverpod disposes the provider (and the controller's
    // listeners) before the async question generation completes.
    ref.watch(hookMiniAppControllerProvider(widget.language));
    final state = _controller.state;

    return SizedBox.expand(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: _buildPhase(state),
      ),
    );
  }

  Widget _buildPhase(HookMiniAppState state) {
    return switch (state.phase) {
      HookPhase.topicInput => HookTopicInput(
          key: const ValueKey('topic_input'),
          t: widget.t,
          language: widget.language,
          onSubmit: _controller.submitTopic,
          onSkip: widget.onSkip,
          errorMessage: state.errorMessage,
        ),
      HookPhase.loading => HookLoadingView(
          key: const ValueKey('loading'),
          t: widget.t,
          sound: ref.read(soundServiceProvider),
        ),
      HookPhase.quiz => _buildQuiz(state),
      HookPhase.results => HookResultsView(
          key: const ValueKey('results'),
          score: state.score,
          total: state.totalQuestions,
          topic: state.topic,
          displayName: widget.displayName,
          avatarId: widget.avatarId,
          t: widget.t,
          onContinue: widget.onComplete,
        ),
    };
  }

  Widget _buildQuiz(HookMiniAppState state) {
    return PageView.builder(
      key: const ValueKey('hook_quiz_feed'),
      controller: _quizPageController,
      scrollDirection: Axis.vertical,
      physics: const NeverScrollableScrollPhysics(), // auto-advance only
      itemCount: state.totalQuestions,
      itemBuilder: (context, index) {
        final question = state.questions[index];
        return HookQuestionView(
          key: ValueKey('hook_question_$index'),
          question: question,
          questionIndex: index,
          totalQuestions: state.totalQuestions,
          t: widget.t,
          onAnswered: _controller.recordAnswer,
          haptics: ref.read(hapticServiceProvider),
          sound: ref.read(soundServiceProvider),
        );
      },
    );
  }
}
