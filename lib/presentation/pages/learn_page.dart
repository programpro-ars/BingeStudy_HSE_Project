import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_router.dart';
import '../../core/app_theme.dart';
import '../../core/constants/constants.dart';
import '../../core/localization/translations.dart';
import '../../core/providers/bridge_providers.dart';
import '../../core/providers/nav_providers.dart';
import '../../core/providers/progress_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/providers/usecase_providers.dart';
import '../../core/services/progress/achievement_service.dart';
import '../../core/services/progress/xp_service.dart';
import '../../core/utils/responsive_utils.dart';
import '../../domain/entities/exam.dart';
import '../../domain/entities/roadmap.dart';
import '../utils/safe_state_mixin.dart';
import '../widgets/from_file_dialog.dart';
import '../widgets/glass_container_widget.dart';
import '../widgets/learn/learn_widgets.dart';
import '../widgets/liquid_loading_indicator_widget.dart';
import 'learn/hint_animation_controller.dart';
import 'learn/learn_page_controller.dart';
import 'learn/learn_page_state.dart';
import 'learn/widgets/feed_floating_buttons.dart';
import 'learn/widgets/feed_solution_sheet.dart';
import 'learn/widgets/learn_content_switcher.dart';
import 'learn/widgets/learn_notifications.dart';
import 'settings/settings_page.dart';

part 'learn_page_dialogs.dart';
part 'learn_page_handlers.dart';
part 'learn_page_notifications.dart';

class LearnPage extends ConsumerStatefulWidget {
  final Exam? examContext;
  final RoadmapStudyContext? roadmapContext;
  /// When true, quiz state changes update [navBarVisibleProvider].
  final bool managesNavBar;

  const LearnPage({
    super.key,
    this.examContext,
    this.roadmapContext,
    this.managesNavBar = false,
  });

  @override
  ConsumerState<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends ConsumerState<LearnPage>
    with TickerProviderStateMixin, WidgetsBindingObserver, SafeStateMixin {

  // Settings
  SettingsStateNotifier get sn => ref.read(settingsProvider.notifier);

  // Controller
  late final LearnPageController controller;

  // UI-only state (animations, scroll, etc.)
  late final ConfettiController confettiController;
  late final AnimationController _gradientController;
  final ScrollController _scrollController = ScrollController();
  final PageController feedPageController = PageController();

  // Hint animation
  late final HintAnimationController _hintController;

  // Continue studying card dismissed state (static to persist across rebuilds)
  static bool _continueStudyingDismissed = false;

  // Guard against ref access after Riverpod invalidates during unmount
  bool _disposing = false;

  // Previous state for granular rebuild checks
  LearnPageState? _previousState;

  // Tracked overlay for cleanup on dispose
  OverlayEntry? xpOverlayEntry;

  // Tracks navbar visibility for reactive notification
  bool? _prevShouldHideNavBar;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Seed dismissal state from storage so the card doesn't flash on restart
    if (!_continueStudyingDismissed) {
      final dismissedAt =
          ref.read(settingsServiceProvider).continueStudyingDismissedAt;
      if (dismissedAt != null) {
        final stats = ref.read(statisticsServiceProvider).stats;
        final lastSession = stats.lastSessionDate;
        if (lastSession == null || dismissedAt.isAfter(lastSession)) {
          _continueStudyingDismissed = true;
        }
      }
    }
    _hintController = HintAnimationController(
      hasActiveQuestions: () => controller.state.session.questions.isNotEmpty,
      getInputTopics: () => controller.state.difficulty.inputTopics,
      getLanguage: () => sn.language,
    );
    _initializeController();
    _initializeAnimations();
    _hintController.startHintAnimation();
    _hintController.startTipRotation();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _gradientController.stop();
    } else if (state == AppLifecycleState.resumed) {
      _updateGradientAnimation();
    }
  }

  /// Auto-finish session if user has answered questions but didn't press Finish.
  /// Called on dispose, lifecycle pause, and back navigation.
  void _autoFinishIfNeeded() {
    final state = controller.state;
    if (!state.session.isStudySessionFinished &&
        state.history.userAnswerIndices.isNotEmpty &&
        state.session.questions.isNotEmpty) {
      controller.finishSession(skipAnalysis: true);
    }
  }

  void _updateLoadingSound(LearnPageState? prev, LearnPageState next) {
    if (!sn.soundEnabled) return;
    final wasLoading = prev?.ui.isLoading ?? false;
    final isLoading = next.ui.isLoading;
    if (!wasLoading && isLoading) {
      ref.read(soundServiceProvider).startLoadingLoop();
    } else if (wasLoading && !isLoading) {
      ref.read(soundServiceProvider).stopLoadingLoop();
    }
  }

  void _updateGradientAnimation() {
    final state = controller.state;
    // Only run gradient animation during active quiz (not finished, not idle)
    final shouldAnimate = state.session.questions.isNotEmpty &&
                          !state.session.isStudySessionFinished &&
                          !state.ui.isLoading;
    if (shouldAnimate && !_gradientController.isAnimating) {
      _gradientController.repeat(reverse: true);
    } else if (!shouldAnimate && _gradientController.isAnimating) {
      _gradientController.stop();
    }
  }

  void _onControllerStateChanged() {
    if (!mounted) return;
    final newState = controller.state;

    if (_shouldRebuild(_previousState, newState)) {
      final questionChanged = _previousState == null ||
          _previousState!.session.currentQuestionIndex !=
              newState.session.currentQuestionIndex;
      if (questionChanged) {
        controller.startQuestionTimer();
      }
      _updateLoadingSound(_previousState, newState);
      _previousState = newState;
      setState(() {});
      _updateGradientAnimation();
    } else {
      _updateLoadingSound(_previousState, newState);
      _previousState = newState;
      _updateGradientAnimation();
    }

    final hide = newState.shouldHideNavBar;
    if (hide != _prevShouldHideNavBar) {
      _prevShouldHideNavBar = hide;
      if (mounted && widget.managesNavBar) {
        ref.read(navBarVisibleProvider.notifier).set(!hide);
      }
    }
  }

  /// Determines if the UI should rebuild based on state changes.
  /// Only rebuilds for UI-impacting field changes, skipping internal state updates.
  bool _shouldRebuild(LearnPageState? prev, LearnPageState next) {
    if (prev == null) return true;

    // Core UI state changes that require rebuild
    return prev.ui.isLoading != next.ui.isLoading ||
           prev.ui.isLoadingMore != next.ui.isLoadingMore ||
           prev.interaction.isLoadingSolution != next.interaction.isLoadingSolution ||
           prev.ui.isAnalyzing != next.ui.isAnalyzing ||
           prev.session.questions.length != next.session.questions.length ||
           prev.session.currentQuestionIndex != next.session.currentQuestionIndex ||
           prev.session.score != next.session.score ||
           prev.session.isStudySessionFinished != next.session.isStudySessionFinished ||
           prev.interaction.selectedOption != next.interaction.selectedOption ||
           prev.interaction.selectedMultiAnswers.length != next.interaction.selectedMultiAnswers.length ||
           prev.interaction.multiAnswerSubmitted != next.interaction.multiAnswerSubmitted ||
           prev.interaction.submittedWrittenAnswer != next.interaction.submittedWrittenAnswer ||
           prev.interaction.writtenAnswerResult != next.interaction.writtenAnswerResult ||
           prev.interaction.isShowingSolution != next.interaction.isShowingSolution ||
           prev.interaction.solutionText != next.interaction.solutionText ||
           prev.ui.errorMessage != next.ui.errorMessage ||
           prev.session.analysisResults != next.session.analysisResults ||
           prev.interaction.orderingArrangement.length != next.interaction.orderingArrangement.length ||
           prev.interaction.orderingSubmitted != next.interaction.orderingSubmitted ||
           prev.interaction.matchingPairs.length != next.interaction.matchingPairs.length ||
           prev.interaction.matchingSubmitted != next.interaction.matchingSubmitted ||
           prev.combo.comboMultiplier != next.combo.comboMultiplier ||
           prev.combo.sessionCorrectStreak != next.combo.sessionCorrectStreak ||
           prev.binge.estimatedSessionXP != next.binge.estimatedSessionXP;
    // Note: topicDifficultyIndex, topicAnswerHistory,
    // answerHistory, currentTipIndex etc. don't need immediate rebuilds
  }

  void _initializeController() {
    controller = LearnPageController(
      generateStudySessionUseCase: ref.read(generateStudySessionProvider),
      generateSolutionUseCase: ref.read(generateSolutionProvider),
      analyzeStudySessionUseCase: ref.read(analyzeStudySessionProvider),
      language: sn.language,
      examContext: widget.examContext,
      roadmapContext: widget.roadmapContext,
      soundEnabled: sn.soundEnabled,
      hapticsEnabled: sn.hapticsEnabled,
      onQuizStateChanged: _notifyQuizState,
      onXPGained: _showXPNotification,
      onAchievementsUnlocked: _showAchievementNotifications,
      onStatsRecorded: () {
        if (mounted) ref.read(progressProvider.notifier).refresh();
      },
      // Injected services
      statisticsService: ref.read(statisticsServiceProvider),
      xpService: ref.read(xpServiceProvider),
      soundService: ref.read(soundServiceProvider),
      hapticService: ref.read(hapticServiceProvider),
      dailyChallengeService: ref.read(dailyChallengeServiceProvider),
      examService: ref.read(examServiceProvider),
      adaptiveDifficultyService: ref.read(adaptiveDifficultyServiceProvider),
      srsService: ref.read(srsServiceProvider),
      roadmapProgressService: ref.read(roadmapProgressServiceProvider),
      connectivityService: ref.read(connectivityServiceProvider),
      questionHistoryService: ref.read(questionHistoryServiceProvider),
    );

    // Listen to state changes for UI updates with granular rebuild checks
    controller.addListener(_onControllerStateChanged);

    // Initialize (start exam/roadmap session if context provided)
    // Gate behind AI consent check when auto-starting a session
    if (widget.examContext != null || widget.roadmapContext != null) {
      _initializeWithConsentCheck();
    }
  }

  void _initializeAnimations() {
    confettiController =
        ConfettiController(duration: AppConstants.confettiDuration);
    _gradientController = AnimationController(
      vsync: this,
      duration: AppConstants.gradientAnimationDuration,
    ); // Don't auto-start - controlled by _updateGradientAnimation
  }

  @override
  void dispose() {
    _disposing = true;
    WidgetsBinding.instance.removeObserver(this);
    // Guard provider reads in dispose — the element may already be deactivated.
    try {
      if (controller.state.ui.isLoading) {
        ref.read(soundServiceProvider).stopLoadingLoop();
      }
    } catch (_) {}
    if (xpOverlayEntry?.mounted ?? false) {
      xpOverlayEntry!.remove();
    }
    try {
      _autoFinishIfNeeded();
    } catch (_) {}
    controller.removeListener(_onControllerStateChanged);
    controller.dispose();
    _hintController.dispose();
    confettiController.dispose();
    _gradientController.dispose();
    _scrollController.dispose();
    feedPageController.dispose();
    super.dispose();
  }

  void _notifyQuizState() {
    if (_disposing) return;
    if (widget.managesNavBar) {
      ref.read(navBarVisibleProvider.notifier).set(
          !controller.state.shouldHideNavBar);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(settingsProvider.select((s) => (s.language, s.themeMode)));
    final state = controller.state;

    final content = Stack(
      children: [
        _buildConfetti(),
        Positioned.fill(child: _buildMainContent(state)),
        if (state.session.questions.isEmpty && !state.ui.isLoading) _buildHeader(),
      ],
    );

    final hasActiveSession = state.session.questions.isNotEmpty &&
        !state.session.isStudySessionFinished &&
        state.history.userAnswerIndices.isNotEmpty;

    return PopScope(
      canPop: !hasActiveSession,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final confirm = await FinishConfirmationDialog.show(
          context,
          title: sn.t('finish_quiz_title'),
          message: sn.t('finish_quiz_message'),
          cancelLabel: sn.t('cancel'),
          finishLabel: sn.t('finish'),
        );
        if (!mounted || confirm != true) return;
        _finishSession();
        if (context.mounted) context.pop();
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: content,
      ),
    );
  }

  Widget _buildConfetti() {
    return Align(
      alignment: Alignment.topCenter,
      child: IgnorePointer(
        child: ConfettiWidget(
          confettiController: confettiController,
          blastDirectionality: BlastDirectionality.explosive,
          shouldLoop: false,
          colors: AppTheme.confettiColors,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Column(
            children: [
              LearnPageHeader(
                onSettingsTap: _openSettings,
                t: sn.t,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent(LearnPageState state) {
    final viewPadding = MediaQuery.of(context).viewPadding;
    final navHeight = ResponsiveUtils.navBarHeight(context);
    final bool isQuizActive = state.session.questions.isNotEmpty &&
        !state.session.isStudySessionFinished;

    if (isQuizActive) {
      return Stack(
        children: [
          Positioned.fill(
            child: _buildContentSwitcher(state),
          ),
          // In-quiz feedback: streak badge (top-left)
          Positioned(
            top: viewPadding.top + 14,
            left: 16,
            child: ComboBadge(
              multiplier: state.combo.comboMultiplier,
              streak: state.combo.sessionCorrectStreak,
            ),
          ),
          // Floating buttons: lamp bulb (solution) + X (finish)
          Positioned(
            top: viewPadding.top + 12,
            right: 16,
            child: FeedFloatingButtons(
              hasAnsweredCurrent: state.hasSubmittedAnswer,
              answerFirstLabel: sn.t('answer_first'),
              onShowSolution: _handleShowSolution,
              onFinish: _showFinishConfirmation,
            ),
          ),
        ],
      );
    }

    if (state.ui.isLoading) {
      final padding = EdgeInsets.only(
        left: AppTheme.spacingLg,
        right: AppTheme.spacingLg,
        top: viewPadding.top,
        bottom: viewPadding.bottom + navHeight,
      );
      return Padding(
        padding: padding,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const LiquidLoadingIndicator(),
              const SizedBox(height: 24),
              ValueListenableBuilder<int>(
                valueListenable: _hintController.tipIndexNotifier,
                builder: (context, tipIndex, _) => AnimatedSwitcher(
                  duration: AppTheme.animationSlow,
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  child: Text(
                    Translations.get(
                        AppConstants.studyTipKeys[tipIndex], sn.language),
                    key: ValueKey<int>(tipIndex),
                    textAlign: TextAlign.center,
                    style: AppTheme.bodySmall.copyWith(
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final padding = state.session.isStudySessionFinished
        ? EdgeInsets.only(
            left: AppTheme.spacingLg,
            right: AppTheme.spacingLg,
            top: viewPadding.top + AppTheme.spacingLg,
            bottom: viewPadding.bottom + navHeight + AppTheme.spacingLg,
          )
        : EdgeInsets.only(
            left: AppTheme.spacingLg,
            right: AppTheme.spacingLg,
            top: viewPadding.top + AppTheme.contentPaddingTop,
            bottom: viewPadding.bottom + AppTheme.contentPaddingBottom + navHeight,
          );

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (state.session.questions.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/icon.png',
                    width: 40,
                    height: 40,
                    cacheWidth: 120,
                    cacheHeight: 120,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Binge Study',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        GlassContainer(
          borderRadius: AppTheme.borderRadiusLarge,
          child: Container(
            decoration: AppTheme.glassDecoration(),
            child: AnimatedSwitcher(
              duration: AppConstants.animatedSwitcherDuration,
              child: _buildContentSwitcher(state),
            ),
          ),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight = constraints.maxHeight;
        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.translucent,
          child: SingleChildScrollView(
            controller: _scrollController,
            clipBehavior: Clip.none,
            physics: const ClampingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: availableHeight),
              child: Padding(
                padding: padding,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [content],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContentSwitcher(LearnPageState state) {
    return LearnContentSwitcher(
      state: state,
      t: sn.t,
      continueStudyingDismissed: _continueStudyingDismissed,
      topicController: controller.topicController,
      hintNotifier: _hintController.hintNotifier,
      feedPageController: feedPageController,
      hasExamContext: widget.examContext != null,
      hasRoadmapContext: widget.roadmapContext != null,
      onClearError: controller.clearError,
      onResetSession: _resetSession,
      onFinishSession: () => controller.finishSession(),
      onLoadMoreQuestions: controller.loadMoreQuestions,
      onStartExamSession: controller.startExamStudySession,
      onStartRoadmapSession: controller.startRoadmapStudySession,
      onStartStudySession: controller.startStudySession,
      onNavigateToRoadmapStudy: _navigateToRoadmapStudy,
      onDismissContinueStudying: () {
        setState(() => _continueStudyingDismissed = true);
        ref.read(settingsServiceProvider)
            .setContinueStudyingDismissedAt(DateTime.now());
      },
      onTopicsChanged: (topics) => controller.setInputTopics(topics),
      onSubmitTopics: () async {
        if (await _checkAiConsent()) {
          controller.startStudySession();
        }
      },
      onScanExam: _handleFromFileTap,
      onTryAgain: _resetSession,
      onAnswerTapped: _handleAnswerSelection,
      onMultiAnswerSubmit: _handleMultiAnswerSubmit,
      onMultiAnswerToggle: controller.handleMultiAnswerToggle,
      onWrittenAnswerSubmit: _handleWrittenAnswerSubmit,
      onTrueFalseSelected: _handleTrueFalseSelection,
      onOrderingReorder: controller.handleOrderingReorder,
      onOrderingSubmit: _handleOrderingSubmit,
      onMatchingPairSelect: controller.handleMatchingPairSelect,
      onMatchingPairRemove: controller.handleMatchingPairRemove,
      onMatchingSubmit: _handleMatchingSubmit,
      onPageChanged: (index) {
        ref.read(hapticServiceProvider).swipe();
        controller.setCurrentPage(index);
      },
    );
  }
}
