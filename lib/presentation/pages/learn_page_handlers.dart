part of 'learn_page.dart';

extension _LearnPageHandlers on _LearnPageState {
  void _handleAnswerSelection(int questionIndex, int index) {
    controller.handleAnswerSelection(questionIndex, index);
  }

  void _handleMultiAnswerSubmit(int questionIndex) {
    controller.handleMultiAnswerSubmit(questionIndex);
  }

  void _handleWrittenAnswerSubmit(int questionIndex, String userAnswer) {
    FocusScope.of(context).unfocus();
    controller.writtenAnswerController.text = userAnswer;
    controller.handleWrittenAnswerSubmit(questionIndex);
  }

  void _handleTrueFalseSelection(int questionIndex, int index) {
    controller.handleTrueFalseSelection(questionIndex, index);
  }

  void _handleOrderingSubmit(int questionIndex) {
    controller.handleOrderingSubmit(questionIndex);
  }

  void _handleMatchingSubmit(int questionIndex) {
    controller.handleMatchingSubmit(questionIndex);
  }

  void _finishSession() {
    controller.finishSession();
    confettiController.play();
  }

  Future<void> _showFinishConfirmation() async {
    final confirm = await FinishConfirmationDialog.show(
      context,
      title: sn.t('finish_quiz_title'),
      message: sn.t('finish_quiz_message'),
      cancelLabel: sn.t('cancel'),
      finishLabel: sn.t('finish'),
    );

    if (!mounted) return;
    if (confirm == true) {
      _finishSession();
    }
  }

  void _resetSession() {
    if (widget.examContext != null || widget.roadmapContext != null) {
      context.pop();
      return;
    }
    controller.resetSession();
    if (feedPageController.hasClients) {
      feedPageController.jumpToPage(0);
    }
  }

  Future<void> _handleFromFileTap() async {
    final result = await FromFileDialog.show(
      context: context,
      t: sn.t,
      language: sn.language,
    );

    if (result == null || !mounted) return;

    // Exam created from scan — push a new LearnPage with exam context
    // so study progress is tracked against the exam
    if (result.createdExam != null && result.startStudySession) {
      context.push(
        AppRoutes.study,
        extra: StudyRouteExtra(examContext: result.createdExam),
      );
      return;
    }

    if (result.startStudySession && result.topics.isNotEmpty) {
      if (!await _checkAiConsent()) return;
      controller.setInputTopics(result.topics);
      controller.topicController.clear();
      await controller.startStudySession();
    }
  }

  Future<void> _navigateToRoadmapStudy(Roadmap roadmap) async {
    final full = await ref.read(roadmapServiceProvider).loadRoadmap(roadmap.id);
    if (!mounted || full == null) return;

    await context.push(AppRoutes.roadmap, extra: full);
  }

  void _handleShowSolution() {
    final state = controller.state;
    final q = state.currentQuestion;
    if (q == null) return;

    final questionIndex = state.session.currentQuestionIndex;

    // Open sheet immediately (shows loading), then generate solution async
    showFeedSolutionSheet(
      context: context,
      question: q.question,
      correctAnswer: controller.currentCorrectAnswerText,
      stateStream: controller.stream,
      currentState: state,
      questionIndex: questionIndex,
      solutionLabel: sn.t('solution'),
      aiSubtitleLabel: sn.t('solution_ai_subtitle'),
      generatingLabel: sn.t('solution_generating'),
      correctAnswerLabel: sn.t('correct_answer'),
    );

    // Fire-and-forget: solution generation updates state → sheet rebuilds
    controller.handleShowSolution();
  }
}
