import 'package:flutter/material.dart';
import '../../../../domain/entities/roadmap.dart';
import '../../../widgets/cards/continue_studying_card.dart';
import '../../../widgets/learn/learn_widgets.dart';
import '../../../widgets/study_session_score_view_widget.dart';
import '../learn_page_state.dart';
import 'learn_feed_view.dart';

/// Switches between the different content states of the learn page:
/// error, daily limit, topic input, score, or active feed.
class LearnContentSwitcher extends StatelessWidget {
  final LearnPageState state;
  final String Function(String) t;
  final bool continueStudyingDismissed;

  // Controller interactions
  final TextEditingController topicController;
  final ValueNotifier<String> hintNotifier;
  final PageController feedPageController;

  // Callbacks
  final VoidCallback onClearError;
  final VoidCallback onResetSession;
  final VoidCallback onFinishSession;
  final VoidCallback onLoadMoreQuestions;
  final VoidCallback onStartExamSession;
  final VoidCallback onStartRoadmapSession;
  final VoidCallback onStartStudySession;
  final void Function(Roadmap) onNavigateToRoadmapStudy;
  final VoidCallback onDismissContinueStudying;
  final void Function(List<String>) onTopicsChanged;
  final VoidCallback onSubmitTopics;
  final VoidCallback onScanExam;
  final VoidCallback onTryAgain;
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
  final void Function(int) onPageChanged;

  // Context flags
  final bool hasExamContext;
  final bool hasRoadmapContext;

  const LearnContentSwitcher({
    super.key,
    required this.state,
    required this.t,
    required this.continueStudyingDismissed,
    required this.topicController,
    required this.hintNotifier,
    required this.feedPageController,
    required this.onClearError,
    required this.onResetSession,
    required this.onFinishSession,
    required this.onLoadMoreQuestions,
    required this.onStartExamSession,
    required this.onStartRoadmapSession,
    required this.onStartStudySession,
    required this.onNavigateToRoadmapStudy,
    required this.onDismissContinueStudying,
    required this.onTopicsChanged,
    required this.onSubmitTopics,
    required this.onScanExam,
    required this.onTryAgain,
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
    required this.onPageChanged,
    required this.hasExamContext,
    required this.hasRoadmapContext,
  });

  @override
  Widget build(BuildContext context) {
    if (state.ui.errorMessage != null) {
      return _buildErrorContent();
    }

    if (state.session.questions.isEmpty) {
      return _buildIdleContent();
    }

    if (state.session.isStudySessionFinished) {
      return StudySessionScoreView(
        score: state.actualCorrect,
        totalAnswered: state.actualAnswered,
        analysisResults: state.session.analysisResults,
        isAnalyzing: state.ui.isAnalyzing,
        scoreLabel: t('score'),
        tryAgainLabel: t('try_again'),
        outstandingText: t('outstanding'),
        goodJobText: t('good_job'),
        keepPracticingText: t('keep_practicing'),
        correctLabel: t('correct_short'),
        wrongLabel: t('wrong_short'),
        totalLabel: t('total_short'),
        analyzingLabel: t('analyzing'),
        onTryAgain: onTryAgain,
      );
    }

    // Active quiz: TikTok-style vertical feed
    return LearnFeedView(
      state: state,
      pageController: feedPageController,
      t: t,
      onPageChanged: onPageChanged,
      onAnswerTapped: onAnswerTapped,
      onMultiAnswerSubmit: onMultiAnswerSubmit,
      onMultiAnswerToggle: onMultiAnswerToggle,
      onWrittenAnswerSubmit: onWrittenAnswerSubmit,
      onTrueFalseSelected: onTrueFalseSelected,
      onOrderingReorder: onOrderingReorder,
      onOrderingSubmit: onOrderingSubmit,
      onMatchingPairSelect: onMatchingPairSelect,
      onMatchingPairRemove: onMatchingPairRemove,
      onMatchingSubmit: onMatchingSubmit,
      onFinish: onFinishSession,
    );
  }

  Widget _buildErrorContent() {
    // daily_limit_reached is handled by full-screen DailyLimitOverlay;
    // the error is cleared before the widget rebuilds, but guard just in case.
    if (state.ui.errorMessage == 'daily_limit_reached') {
      return const SizedBox.shrink();
    }

    // Mid-quiz error: offer retry + finish with current score
    if (state.session.questions.isNotEmpty) {
      return ErrorView(
        errorLabel: t('error'),
        errorMessage: t(state.ui.errorMessage!),
        unknownErrorLabel: t('error_unknown'),
        backLabel: t('finish'),
        onBack: () {
          onClearError();
          onFinishSession();
        },
        retryLabel: t('retry'),
        onRetry: () {
          onClearError();
          onLoadMoreQuestions();
        },
      );
    }

    // Initial error: offer retry + back to input
    return ErrorView(
      errorLabel: t('error'),
      errorMessage: t(state.ui.errorMessage!),
      unknownErrorLabel: t('error_unknown'),
      backLabel: t('back'),
      onBack: () {
        onClearError();
        onResetSession();
      },
      retryLabel: t('retry'),
      onRetry: () {
        onClearError();
        if (hasExamContext) {
          onStartExamSession();
        } else if (hasRoadmapContext) {
          onStartRoadmapSession();
        } else {
          onStartStudySession();
        }
      },
    );
  }

  Widget _buildIdleContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!hasExamContext && !hasRoadmapContext && !continueStudyingDismissed)
          ContinueStudyingCard(
            t: t,
            onResume: onNavigateToRoadmapStudy,
            onClose: onDismissContinueStudying,
          ),
        ValueListenableBuilder<String>(
          valueListenable: hintNotifier,
          builder: (context, animatedHintText, _) => TopicInputSection(
            controller: topicController,
            hintText: animatedHintText.isEmpty ? t('hint') : animatedHintText,
            topicLimitText: t('topic_limit'),
            addTopicLabel: t('add_topic'),
            t: t,
            onTopicsChanged: onTopicsChanged,
            onSubmit: onSubmitTopics,
            onScanExam: onScanExam,
          ),
        ),
      ],
    );
  }
}
