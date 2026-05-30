import '../../../core/constants/constants.dart';
import '../../../core/services/exam/exam_facade.dart';
import '../../../core/services/platform/logger_service.dart';
import '../../../core/services/platform/platform_facade.dart';
import '../../../core/services/review/srs_service.dart';
import '../../../domain/entities/exam.dart';
import '../../../domain/entities/roadmap.dart';
import '../../../domain/entities/study_session_question.dart';
import '../../../domain/services/flow_state_detector.dart';
import 'learn_page_state.dart';

/// Processes user answers: selection, recording, feedback, and offline queueing.
///
/// Extracted from [LearnPageController] to isolate answer handling logic.
class AnswerProcessor {
  final LearnPageState Function() _getState;
  final void Function(LearnPageState) _setState;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final Exam? examContext;
  final RoadmapStudyContext? roadmapContext;
  final Future<void> Function() _loadMoreQuestions;

  // Injected services
  final IHapticService _hapticService;
  final ISoundService _soundService;
  final IAdaptiveDifficultyService _adaptiveDifficultyService;
  final ISRSService _srsService;
  final IRoadmapProgressService _roadmapProgressService;

  DateTime? questionStartTime;

  /// Session-scoped flow state detector for engagement optimization.
  final FlowStateDetector flowStateDetector = FlowStateDetector();

  /// Tracks prefetch retry attempts to avoid infinite retries.
  int _prefetchRetries = 0;

  /// Guards against stacking prefetch calls from both answer handler and scroll handler.
  bool _prefetchInFlight = false;

  /// Tracks in-flight record futures so they can be flushed before session end.
  final List<Future<void>> _pendingRecords = [];

  /// Reset session-scoped state between study sessions.
  void resetSessionState() {
    _prefetchRetries = 0;
    _prefetchInFlight = false;
    flowStateDetector.reset();
    _pendingRecords.clear();
    questionStartTime = null;
  }

  AnswerProcessor({
    required LearnPageState Function() getState,
    required void Function(LearnPageState) setState,
    required this.soundEnabled,
    required this.hapticsEnabled,
    required this.examContext,
    required this.roadmapContext,
    required Future<void> Function() loadMoreQuestions,
    required IHapticService hapticService,
    required ISoundService soundService,
    required IAdaptiveDifficultyService adaptiveDifficultyService,
    required ISRSService srsService,
    required IRoadmapProgressService roadmapProgressService,
  })  : _getState = getState,
        _setState = setState,
        _loadMoreQuestions = loadMoreQuestions,
        _hapticService = hapticService,
        _soundService = soundService,
        _adaptiveDifficultyService = adaptiveDifficultyService,
        _srsService = srsService,
        _roadmapProgressService = roadmapProgressService;

  LearnPageState get state => _getState();

  void _update(LearnPageState s) => _setState(s);

  /// Handle multiple choice answer selection.
  void handleAnswerSelection(int questionIndex, int index) {
    if (state.isQuestionAnswered(questionIndex)) return;
    final q = questionIndex < state.session.questions.length
        ? state.session.questions[questionIndex]
        : null;
    if (q == null || index < 0 || index >= q.options.length) return;

    if (hapticsEnabled) {
      _hapticService.optionSelect();
    }

    final responseTimeMs = questionStartTime != null
        ? DateTime.now().difference(questionStartTime!).inMilliseconds
        : 0;

    final isCorrect = q.correctIndex >= 0 &&
        q.correctIndex < q.options.length &&
        index == q.correctIndex;
    final newScore = isCorrect ? state.session.score + 1 : state.session.score;
    final mercy = _calculateStreakWithMercy(isCorrect);

    final feedback = _buildFeedback(isCorrect, mercy.streak);
    _update(state.copyWith(
      currentQuestionIndex: questionIndex,
      selectedOption: index,
      score: newScore,
      sessionCorrectStreak: mercy.streak,
      comboMultiplier: _comboMultiplier(mercy.streak),
      comboShieldAvailable: mercy.shieldAvailable,
      comebackCounter: mercy.comebackCounter,
      comebackTargetStreak: mercy.comebackTargetStreak,
      lastAnswerFeedback: feedback,
      estimatedSessionXP: state.binge.estimatedSessionXP + feedback.estimatedXP,
    ));

    _trackRecord(_recordAnswer(questionIndex, q, isCorrect, responseTimeMs, selectedAnswer: index));
    _playAnswerFeedback(isCorrect, mercy.streak);
    _prefetchIfNeeded();
  }

  /// Handle multi-answer toggle.
  void handleMultiAnswerToggle(int questionIndex, int index) {
    if (hapticsEnabled) {
      _hapticService.optionSelect();
    }

    final newSelected = List<int>.from(state.interactionFor(questionIndex).selectedMultiAnswers);
    if (newSelected.contains(index)) {
      newSelected.remove(index);
    } else {
      newSelected.add(index);
    }
    _update(state.copyWith(currentQuestionIndex: questionIndex, selectedMultiAnswers: newSelected));
  }

  /// Submit multi-answer selection.
  void handleMultiAnswerSubmit(int questionIndex) {
    final ix = state.interactionFor(questionIndex);
    if (ix.multiAnswerSubmitted) return; // Prevent double-tap in frame gap
    final q = questionIndex < state.session.questions.length
        ? state.session.questions[questionIndex]
        : null;
    if (q == null) return;

    final isCorrect = q.validateAnswer(selectedIndices: ix.selectedMultiAnswers);
    final responseTimeMs = questionStartTime != null
        ? DateTime.now().difference(questionStartTime!).inMilliseconds
        : 0;

    final newScore = isCorrect ? state.session.score + 1 : state.session.score;
    final mercy = _calculateStreakWithMercy(isCorrect);

    final feedback = _buildFeedback(isCorrect, mercy.streak);
    _update(state.copyWith(
      currentQuestionIndex: questionIndex,
      multiAnswerSubmitted: true,
      score: newScore,
      sessionCorrectStreak: mercy.streak,
      comboMultiplier: _comboMultiplier(mercy.streak),
      comboShieldAvailable: mercy.shieldAvailable,
      comebackCounter: mercy.comebackCounter,
      comebackTargetStreak: mercy.comebackTargetStreak,
      lastAnswerFeedback: feedback,
      estimatedSessionXP: state.binge.estimatedSessionXP + feedback.estimatedXP,
    ));

    final partial = isCorrect ? 1.0 : q.getPartialCredit(ix.selectedMultiAnswers);
    _trackRecord(_recordAnswer(questionIndex, q, isCorrect, responseTimeMs,
        multiAnswers: ix.selectedMultiAnswers, partialCredit: partial));
    _playAnswerFeedback(isCorrect, mercy.streak);
    _prefetchIfNeeded();
  }

  /// Handle true/false selection — delegates to MC handler since TF uses correctIndex.
  void handleTrueFalseSelection(int questionIndex, int index) => handleAnswerSelection(questionIndex, index);

  /// Update ordering arrangement (user reorders items).
  void handleOrderingReorder(int questionIndex, List<int> newOrder) {
    _update(state.copyWith(currentQuestionIndex: questionIndex, orderingArrangement: newOrder));
  }

  /// Submit ordering answer.
  void handleOrderingSubmit(int questionIndex) {
    final ix = state.interactionFor(questionIndex);
    if (ix.orderingSubmitted) return;
    final q = questionIndex < state.session.questions.length
        ? state.session.questions[questionIndex]
        : null;
    if (q == null) return;

    final isCorrect = q.validateAnswer(orderedIndices: ix.orderingArrangement);
    final responseTimeMs = questionStartTime != null
        ? DateTime.now().difference(questionStartTime!).inMilliseconds
        : 0;

    final newScore = isCorrect ? state.session.score + 1 : state.session.score;
    final mercy = _calculateStreakWithMercy(isCorrect);

    final feedback = _buildFeedback(isCorrect, mercy.streak);
    _update(state.copyWith(
      currentQuestionIndex: questionIndex,
      orderingSubmitted: true,
      score: newScore,
      sessionCorrectStreak: mercy.streak,
      comboMultiplier: _comboMultiplier(mercy.streak),
      comboShieldAvailable: mercy.shieldAvailable,
      comebackCounter: mercy.comebackCounter,
      comebackTargetStreak: mercy.comebackTargetStreak,
      lastAnswerFeedback: feedback,
      estimatedSessionXP: state.binge.estimatedSessionXP + feedback.estimatedXP,
    ));

    final partial = isCorrect ? 1.0 : q.getOrderingPartialCredit(ix.orderingArrangement);
    _trackRecord(_recordAnswer(questionIndex, q, isCorrect, responseTimeMs, partialCredit: partial));
    _playAnswerFeedback(isCorrect, mercy.streak);
    _prefetchIfNeeded();
  }

  /// Update matching pair (user connects a term to a definition).
  void handleMatchingPairSelect(int questionIndex, String term, String definition) {
    final newPairs = Map<String, String>.from(state.interactionFor(questionIndex).matchingPairs);
    newPairs[term] = definition;
    _update(state.copyWith(currentQuestionIndex: questionIndex, matchingPairs: newPairs));
  }

  /// Remove a matching pair.
  void handleMatchingPairRemove(int questionIndex, String term) {
    final newPairs = Map<String, String>.from(state.interactionFor(questionIndex).matchingPairs);
    newPairs.remove(term);
    _update(state.copyWith(currentQuestionIndex: questionIndex, matchingPairs: newPairs));
  }

  /// Submit matching answer.
  void handleMatchingSubmit(int questionIndex) {
    final ix = state.interactionFor(questionIndex);
    if (ix.matchingSubmitted) return;
    final q = questionIndex < state.session.questions.length
        ? state.session.questions[questionIndex]
        : null;
    if (q == null) return;

    final isCorrect = q.validateAnswer(userMatchPairs: ix.matchingPairs);
    final responseTimeMs = questionStartTime != null
        ? DateTime.now().difference(questionStartTime!).inMilliseconds
        : 0;

    final newScore = isCorrect ? state.session.score + 1 : state.session.score;
    final mercy = _calculateStreakWithMercy(isCorrect);

    final feedback = _buildFeedback(isCorrect, mercy.streak);
    _update(state.copyWith(
      currentQuestionIndex: questionIndex,
      matchingSubmitted: true,
      score: newScore,
      sessionCorrectStreak: mercy.streak,
      comboMultiplier: _comboMultiplier(mercy.streak),
      comboShieldAvailable: mercy.shieldAvailable,
      comebackCounter: mercy.comebackCounter,
      comebackTargetStreak: mercy.comebackTargetStreak,
      lastAnswerFeedback: feedback,
      estimatedSessionXP: state.binge.estimatedSessionXP + feedback.estimatedXP,
    ));

    final partial = isCorrect ? 1.0 : q.getMatchingPartialCredit(ix.matchingPairs);
    _trackRecord(_recordAnswer(questionIndex, q, isCorrect, responseTimeMs, partialCredit: partial));
    _playAnswerFeedback(isCorrect, mercy.streak);
    _prefetchIfNeeded();
  }

  /// Compute combo multiplier from streak length.
  static double _comboMultiplier(int streak) {
    if (streak >= 12) return 3.0;
    if (streak >= 8) return 2.5;
    if (streak >= 5) return 2.0;
    if (streak >= 3) return 1.5;
    return 1.0;
  }

  /// Build an answer feedback event for in-quiz XP/streak animations.
  /// Returns the event and the updated estimatedSessionXP.
  static const int _baseAnswerXP = 10;

  AnswerFeedbackEvent _buildFeedback(bool isCorrect, int streak) {
    final multiplier = _comboMultiplier(streak);
    final xp = isCorrect ? (_baseAnswerXP * multiplier).round() : 0;
    return AnswerFeedbackEvent(
      isCorrect: isCorrect,
      estimatedXP: xp,
      streak: streak,
      timestamp: DateTime.now(),
    );
  }

  /// Calculate streak with combo mercy mechanics.
  ///
  /// - **Shield:** After [comboShieldThreshold]+ streak, first wrong answer
  ///   halves the streak instead of resetting to 0.
  /// - **Comeback:** After a streak break from 3+, getting [comebackLength]
  ///   correct in a row restores half the lost streak.
  ({
    int streak,
    bool shieldAvailable,
    int comebackCounter,
    int comebackTargetStreak,
  }) _calculateStreakWithMercy(bool isCorrect) {
    final currentStreak = state.combo.sessionCorrectStreak;

    if (isCorrect) {
      // Check for comeback completion
      if (state.combo.comebackCounter > 0 &&
          state.combo.comebackCounter + 1 >= AppConstants.comebackLength) {
        // Comeback! Restore half of lost streak + current run
        final restoredStreak =
            (state.combo.comebackTargetStreak ~/ 2) + AppConstants.comebackLength;
        return (
          streak: restoredStreak,
          shieldAvailable: true,
          comebackCounter: 0,
          comebackTargetStreak: 0,
        );
      }
      if (state.combo.comebackCounter > 0) {
        return (
          streak: currentStreak + 1,
          shieldAvailable: state.combo.comboShieldAvailable,
          comebackCounter: state.combo.comebackCounter + 1,
          comebackTargetStreak: state.combo.comebackTargetStreak,
        );
      }
      return (
        streak: currentStreak + 1,
        shieldAvailable: true,
        comebackCounter: 0,
        comebackTargetStreak: 0,
      );
    }

    // Incorrect answer — check shield
    if (currentStreak >= AppConstants.comboShieldThreshold &&
        state.combo.comboShieldAvailable) {
      // Shield activates: halve streak instead of full reset
      final shielded = currentStreak ~/ 2;
      return (
        streak: shielded,
        shieldAvailable: false,
        comebackCounter: 0,
        comebackTargetStreak: 0,
      );
    }

    // No shield: break streak, start comeback tracking if streak was 3+
    return (
      streak: 0,
      shieldAvailable: true,
      comebackCounter: 0,
      comebackTargetStreak: currentStreak >= 3 ? currentStreak : 0,
    );
  }

  /// Submit written answer.
  /// Score always increments (practice-friendly), but SRS and adaptive
  /// difficulty use the actual validation result so the learning algorithm
  /// remains accurate.
  void handleWrittenAnswerSubmit(int questionIndex, String userAnswer) {
    final ix = state.interactionFor(questionIndex);
    if (ix.submittedWrittenAnswer != null) return; // Prevent double-tap in frame gap
    final q = questionIndex < state.session.questions.length
        ? state.session.questions[questionIndex]
        : null;
    if (q == null) return;
    if (userAnswer.isEmpty) return;

    // Validate answer — used for SRS, adaptive difficulty, AND UI feedback
    final displayResult = q.validateAnswer(writtenAnswer: userAnswer);
    final responseTimeMs = questionStartTime != null
        ? DateTime.now().difference(questionStartTime!).inMilliseconds
        : 0;

    // Score always increments for written answers (practice-friendly),
    // but record the actual result for SRS and adaptive difficulty.
    final newScore = state.session.score + 1;
    final mercy = _calculateStreakWithMercy(displayResult);

    final feedback = _buildFeedback(displayResult, mercy.streak);
    _update(state.copyWith(
      currentQuestionIndex: questionIndex,
      submittedWrittenAnswer: userAnswer,
      writtenAnswerResult: displayResult,
      score: newScore,
      sessionCorrectStreak: mercy.streak,
      comboMultiplier: _comboMultiplier(mercy.streak),
      comboShieldAvailable: mercy.shieldAvailable,
      comebackCounter: mercy.comebackCounter,
      comebackTargetStreak: mercy.comebackTargetStreak,
      lastAnswerFeedback: feedback,
      estimatedSessionXP: state.binge.estimatedSessionXP + feedback.estimatedXP,
    ));

    // Record actual validation result for SRS/adaptive difficulty accuracy
    final partial = displayResult ? 1.0 : q.getWrittenPartialCredit(userAnswer);
    _trackRecord(_recordAnswer(questionIndex, q, displayResult, responseTimeMs,
        writtenAnswer: userAnswer, partialCredit: partial));
    _playAnswerFeedback(displayResult, mercy.streak);
    _prefetchIfNeeded();
  }

  /// Trigger prefetch only if near the end of the current batch
  /// and no load is already in flight. Retries up to 2 times on failure.
  void _prefetchIfNeeded() {
    if (state.session.hasReachedEnd) return;
    if (_prefetchInFlight) return;
    if (state.session.currentQuestionIndex < state.session.questions.length - AppConstants.prefetchThreshold) return;

    _prefetchInFlight = true;
    final questionCountBefore = state.session.questions.length;
    _loadMoreQuestions().then((_) {
      _prefetchInFlight = false;
      // Check if load actually produced new questions (loadMoreQuestions
      // catches errors internally and never throws, so .catchError is dead)
      if (state.session.questions.length > questionCountBefore) {
        _prefetchRetries = 0;
      } else if (!state.session.hasReachedEnd && !state.session.isStudySessionFinished) {
        _prefetchRetries++;
        if (_prefetchRetries < 2) {
          Future.delayed(Duration(seconds: 3 * _prefetchRetries), () {
            if (!state.ui.isLoadingMore &&
                !state.session.hasReachedEnd &&
                !state.session.isStudySessionFinished) {
              _prefetchIfNeeded();
            }
          });
        }
      }
    });
  }

  void _playAnswerFeedback(bool isCorrect, int streak) {
    if (isCorrect) {
      if (hapticsEnabled) {
        _hapticService.correctAnswerWithStreak(streak);
      }
      if (soundEnabled) {
        _soundService.correctAnswerWithStreak(streak);
      }
    } else {
      if (hapticsEnabled) {
        _hapticService.wrongAnswer();
      }
      if (soundEnabled) {
        _soundService.wrongAnswer();
      }
    }
  }

  /// Check for binge mode batch completions and mid-session milestones.
  ///
  /// Awards small XP bonuses at question count milestones (10, 25, 50)
  /// and increases the binge multiplier with each completed batch.
  void _checkBingeMilestones(int totalAnswered) {
    const batchSize = AppConstants.defaultQuestionCount;

    // Check for batch completion (new batch every N questions)
    final newBatches = totalAnswered ~/ batchSize;
    if (newBatches > state.binge.batchesCompleted) {
      final newMultiplier = (1.0 + newBatches * AppConstants.bingeMultiplierStep)
          .clamp(1.0, AppConstants.maxBingeMultiplier);
      _update(state.copyWith(
        batchesCompleted: newBatches,
        bingeMultiplier: newMultiplier,
      ));
    }

    // Mid-session milestone XP bonuses
    int milestoneBonus = 0;
    if (totalAnswered == 50) {
      milestoneBonus = AppConstants.milestoneBonusLarge;
    } else if (totalAnswered == 25) {
      milestoneBonus = AppConstants.milestoneBonusMedium;
    } else if (totalAnswered > 0 && totalAnswered % 10 == 0) {
      milestoneBonus = AppConstants.milestoneBonusSmall;
    }

    if (milestoneBonus > 0) {
      _update(state.copyWith(
        midSessionBonusXP: state.binge.midSessionBonusXP + milestoneBonus,
      ));

      if (hapticsEnabled) _hapticService.correctAnswer();
      if (soundEnabled) _soundService.correctAnswerWithStreak(5);
    }
  }

  /// Track a record future so it can be flushed before session end.
  void _trackRecord(Future<void> future) {
    _pendingRecords.add(future);
    future.whenComplete(() => _pendingRecords.remove(future));
  }

  /// Wait for all pending answer recordings to complete.
  /// Called by SessionFinisher before recording final statistics.
  Future<void> flushPendingRecords() async {
    if (_pendingRecords.isNotEmpty) {
      await Future.wait(List.from(_pendingRecords));
    }
  }

  Future<void> _recordAnswer(
    int questionIndex,
    StudySessionQuestion q,
    bool isCorrect,
    int responseTimeMs, {
    int? selectedAnswer,
    List<int>? multiAnswers,
    String? writtenAnswer,
    double partialCredit = 0.0,
  }) async {
    // Feed flow state detector for engagement optimization
    flowStateDetector.recordAnswer(
      isCorrect: isCorrect,
      responseTimeMs: responseTimeMs,
    );

    // Build answer history
    final newAnswerHistory = List<bool>.from(state.history.answerHistory);
    final newUserAnswerIndices = List<int>.from(state.history.userAnswerIndices);
    final qi = questionIndex;

    if (qi < newUserAnswerIndices.length && newUserAnswerIndices[qi] == -2) {
      // Replace skip marker with actual answer
      newUserAnswerIndices[qi] = isCorrect ? 0 : -1;
      if (qi < newAnswerHistory.length) {
        newAnswerHistory[qi] = isCorrect;
      } else {
        newAnswerHistory.add(isCorrect);
      }
    } else {
      newUserAnswerIndices.add(isCorrect ? 0 : -1);
      newAnswerHistory.add(isCorrect);
    }

    // Build topic history
    final subtopic = q.subtopic;
    final newTopicAnswerHistory =
        Map<String, List<bool>>.from(state.history.topicAnswerHistory);
    final newDiffIndex = Map<String, int>.from(state.difficulty.topicDifficultyIndex);

    if (newTopicAnswerHistory.containsKey(subtopic)) {
      newTopicAnswerHistory[subtopic] = [
        ...newTopicAnswerHistory[subtopic]!,
        isCorrect
      ];
    } else {
      newTopicAnswerHistory[subtopic] = [isCorrect];
      newDiffIndex[subtopic] = DifficultyLevels.defaultIndex;
    }

    final currentDiff = newDiffIndex[subtopic] ?? DifficultyLevels.defaultIndex;

    // Record with adaptive difficulty service
    final adjustment = _adaptiveDifficultyService.recordAnswer(
      subtopic: subtopic,
      isCorrect: isCorrect,
      responseTimeMs: responseTimeMs,
      questionType: q.type,
      currentDifficulty: currentDiff,
    );

    // Apply difficulty adjustment with smooth transitions.
    // Defers the actual change by 2 bridge questions so the jump isn't jarring.
    // Also respects flow state: suppress changes when user is in the zone.
    int transitionRemaining = state.difficulty.transitionQuestionsRemaining;
    var pendingDiffs = Map<String, int>.from(state.difficulty.pendingDifficultyIndex);

    if (transitionRemaining > 0) {
      // Counting down bridge questions
      transitionRemaining--;
      if (transitionRemaining == 0) {
        // Apply all pending difficulty changes
        for (final entry in pendingDiffs.entries) {
          newDiffIndex[entry.key] = entry.value;
          _adaptiveDifficultyService.updateDifficulty(entry.key, entry.value);
        }
        pendingDiffs = {};
      }
    } else if (adjustment != DifficultyAdjustment.none) {
      // Suppress difficulty changes when in flow state
      final flowState = flowStateDetector.currentState;
      if (flowState != FlowState.flow) {
        final targetDiff = adjustment == DifficultyAdjustment.increase
            ? (currentDiff + 1).clamp(0, DifficultyLevels.values.length - 1)
            : (currentDiff - 1).clamp(0, DifficultyLevels.values.length - 1);

        if (targetDiff != currentDiff) {
          // Defer the change: 2 bridge questions at current difficulty
          transitionRemaining = 2;
          pendingDiffs[subtopic] = targetDiff;
        }
      }
    }

    // Single state update (consolidated from 3 separate updates)
    _update(state.copyWith(
      answerHistory: newAnswerHistory,
      userAnswerIndices: newUserAnswerIndices,
      topicAnswerHistory: newTopicAnswerHistory,
      topicDifficultyIndex: newDiffIndex,
      transitionQuestionsRemaining: transitionRemaining,
      pendingDifficultyIndex: pendingDiffs,
    ));

    // Binge mode: track batch completions and mid-session milestones
    _checkBingeMilestones(newAnswerHistory.length);

    // Process SRS and roadmap progress concurrently, awaiting both
    final futures = <Future<void>>[];

    futures.add(
      _srsService.processAnswer(
        question: q,
        isCorrect: isCorrect,
        responseTimeMs: responseTimeMs,
        examId: examContext?.id,
        partialCredit: partialCredit,
      ).catchError((e, stackTrace) {
        logger.warning(
          'Failed to process SRS answer',
          tag: 'AnswerProcessor',
          error: e,
        );
      }),
    );

    if (roadmapContext != null) {
      final newDiff = newDiffIndex[subtopic];
      futures.add(
        _roadmapProgressService
            .recordAnswer(
              roadmapId: roadmapContext!.roadmapId,
              subtopicId: roadmapContext!.subtopicId,
              isCorrect: isCorrect,
              responseTimeMs: responseTimeMs,
              questionType: q.type,
              newDifficultyIndex: newDiff,
            )
            .then((result) {
              if (result.justCompletedSubtopic && soundEnabled) {
                _soundService.sessionComplete();
              }
            })
            .catchError((e, stackTrace) {
              logger.warning(
                'Failed to record roadmap answer',
                tag: 'AnswerProcessor',
                error: e,
              );
            }),
      );
    }

    // Await with timeout to prevent blocking UI if writes hang
    await Future.wait(futures).timeout(
      const Duration(seconds: 2),
      onTimeout: () {
        logger.warning('Answer recording timed out', tag: 'AnswerProcessor');
        return <void>[];
      },
    );
  }

}
