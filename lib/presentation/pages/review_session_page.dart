import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_theme.dart';
import '../../core/providers/bridge_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../domain/entities/review_card.dart';
import '../../domain/entities/study_session_question.dart';
import '../widgets/glass_container_widget.dart';
import 'review/widgets/review_feed_page.dart';
import 'review/widgets/widgets.dart';

/// TikTok-style review session page with vertical scrolling feed.
class ReviewSessionPage extends ConsumerStatefulWidget {
  final String? examId;

  const ReviewSessionPage({
    super.key,
    this.examId,
  });

  @override
  ConsumerState<ReviewSessionPage> createState() => _ReviewSessionPageState();
}

class _ReviewSessionPageState extends ConsumerState<ReviewSessionPage>
    with TickerProviderStateMixin {
  // Settings helpers
  SettingsState get _settings => ref.read(settingsProvider);
  String _t(String key) => ref.read(settingsProvider.notifier).t(key);

  late List<ReviewCard> _cards;
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  // Per-card interaction state
  final Map<int, ReviewCardInteraction> _interactions = {};

  // Stats
  int _correctCount = 0;
  int _totalReviewed = 0;

  // Timing
  DateTime _questionStartTime = DateTime.now();

  // Streak tracking
  int _sessionCorrectStreak = 0;

  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    try {
      _cards = ref.read(srsServiceProvider).getDueCards(examId: widget.examId);
    } catch (e) {
      _cards = [];
    }
    if (_cards.isNotEmpty) _questionStartTime = DateTime.now();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 5));
  }

  @override
  void dispose() {
    _pageController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  ReviewCardInteraction _interactionFor(int index) =>
      _interactions[index] ?? const ReviewCardInteraction();

  void _updateInteraction(int index, ReviewCardInteraction interaction) {
    setState(() => _interactions[index] = interaction);
  }

  StudySessionQuestion _questionAt(int index) =>
      _cards[index].toStudySessionQuestion();

  void _handleAnswer(int cardIndex, bool isCorrect) {
    final responseTimeMs =
        DateTime.now().difference(_questionStartTime).inMilliseconds;

    _totalReviewed++;
    if (isCorrect) _correctCount++;

    final haptics = ref.read(hapticServiceProvider);
    final sound = ref.read(soundServiceProvider);

    if (isCorrect) {
      _sessionCorrectStreak++;
      if (_settings.hapticsEnabled) {
        haptics.correctAnswerWithStreak(_sessionCorrectStreak);
      }
      if (_settings.soundEnabled) {
        sound.correctAnswerWithStreak(_sessionCorrectStreak);
      }
    } else {
      _sessionCorrectStreak = 0;
      if (_settings.hapticsEnabled) haptics.wrongAnswer();
      if (_settings.soundEnabled) sound.wrongAnswer();
    }

    ref.read(srsServiceProvider).recordReview(
      cardId: _cards[cardIndex].id,
      isCorrect: isCorrect,
      responseTimeMs: responseTimeMs,
    );
  }

  void _onOptionSelected(int optionIndex) {
    final ix = _interactionFor(_currentIndex);
    if (ix.hasAnswer) return;

    if (_settings.hapticsEnabled) {
      ref.read(hapticServiceProvider).optionSelect();
    }

    final q = _questionAt(_currentIndex);
    final isCorrect = optionIndex == q.correctIndex;
    _updateInteraction(
      _currentIndex,
      ReviewCardInteraction(selectedOption: optionIndex),
    );
    _handleAnswer(_currentIndex, isCorrect);
  }

  void _onMultiAnswerToggle(int index) {
    final ix = _interactionFor(_currentIndex);
    if (ix.multiAnswerSubmitted) return;

    if (_settings.hapticsEnabled) {
      ref.read(hapticServiceProvider).optionSelect();
    }

    final current = List<int>.from(ix.selectedMultiAnswers);
    if (current.contains(index)) {
      current.remove(index);
    } else {
      current.add(index);
    }
    _updateInteraction(
      _currentIndex,
      ReviewCardInteraction(selectedMultiAnswers: current),
    );
  }

  void _onMultiAnswerSubmit() {
    final ix = _interactionFor(_currentIndex);
    if (ix.multiAnswerSubmitted || ix.selectedMultiAnswers.isEmpty) return;

    final q = _questionAt(_currentIndex);
    final isCorrect = q.validateAnswer(selectedIndices: ix.selectedMultiAnswers);
    _updateInteraction(
      _currentIndex,
      ReviewCardInteraction(
        selectedMultiAnswers: ix.selectedMultiAnswers,
        multiAnswerSubmitted: true,
      ),
    );
    _handleAnswer(_currentIndex, isCorrect);
  }

  void _onWrittenAnswerSubmit(String answer) {
    final ix = _interactionFor(_currentIndex);
    if (ix.writtenAnswerSubmitted || answer.isEmpty) return;

    FocusScope.of(context).unfocus();

    final q = _questionAt(_currentIndex);
    final isCorrect = q.validateAnswer(writtenAnswer: answer);
    _updateInteraction(
      _currentIndex,
      ReviewCardInteraction(
        writtenAnswer: answer,
        writtenAnswerSubmitted: true,
      ),
    );
    _handleAnswer(_currentIndex, isCorrect);
  }

  void _onOrderingReorder(List<int> newOrder) {
    final ix = _interactionFor(_currentIndex);
    if (ix.orderingSubmitted) return;
    _updateInteraction(
      _currentIndex,
      ReviewCardInteraction(orderingArrangement: newOrder),
    );
  }

  void _onOrderingSubmit() {
    final ix = _interactionFor(_currentIndex);
    if (ix.orderingSubmitted) return;

    final q = _questionAt(_currentIndex);
    final order = ix.orderingArrangement.isEmpty
        ? List.generate(q.options.length, (i) => i)
        : ix.orderingArrangement;
    final isCorrect = q.validateAnswer(orderedIndices: order);
    _updateInteraction(
      _currentIndex,
      ReviewCardInteraction(
        orderingArrangement: order,
        orderingSubmitted: true,
      ),
    );
    _handleAnswer(_currentIndex, isCorrect);
  }

  void _onMatchingPairSelect(String term, String definition) {
    final ix = _interactionFor(_currentIndex);
    if (ix.matchingSubmitted) return;
    final pairs = Map<String, String>.from(ix.matchingPairs)
      ..[term] = definition;
    _updateInteraction(
      _currentIndex,
      ReviewCardInteraction(matchingPairs: pairs),
    );
  }

  void _onMatchingPairRemove(String term) {
    final ix = _interactionFor(_currentIndex);
    if (ix.matchingSubmitted) return;
    final pairs = Map<String, String>.from(ix.matchingPairs)..remove(term);
    _updateInteraction(
      _currentIndex,
      ReviewCardInteraction(matchingPairs: pairs),
    );
  }

  void _onMatchingSubmit() {
    final ix = _interactionFor(_currentIndex);
    if (ix.matchingSubmitted) return;

    final q = _questionAt(_currentIndex);
    final isCorrect = q.validateAnswer(userMatchPairs: ix.matchingPairs);
    _updateInteraction(
      _currentIndex,
      ReviewCardInteraction(
        matchingPairs: ix.matchingPairs,
        matchingSubmitted: true,
      ),
    );
    _handleAnswer(_currentIndex, isCorrect);
  }

  void _onPageChanged(int index) {
    if (index == _currentIndex) return;
    if (index < _cards.length) {
      setState(() {
        _currentIndex = index;
        _questionStartTime = DateTime.now();
      });
    }
  }

  void _finishSession() {
    _confettiController.play();
    if (_settings.hapticsEnabled) {
      ref.read(hapticServiceProvider).sessionComplete();
    }
    if (_settings.soundEnabled) {
      ref.read(soundServiceProvider).sessionComplete();
    }
    setState(() => _currentIndex = _cards.length);
  }

  void _showExitConfirmation() {
    if (_totalReviewed == 0) {
      context.pop();
      return;
    }

    ExitConfirmationSheet.show(
      context,
      t: _t,
      onExit: () {
        if (context.mounted) context.pop();
      },
      reviewedCount: _totalReviewed,
      correctCount: _correctCount,
      totalCards: _cards.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(settingsProvider.select((s) => s.themeMode));

    if (_cards.isEmpty) {
      return SessionEmptyState(
        noReviewsLabel: _t('no_reviews_due'),
        onBack: () => context.pop(),
      );
    }

    if (_currentIndex >= _cards.length) {
      return SessionCompleteView(
        totalReviewed: _totalReviewed,
        correctCount: _correctCount,
        confettiController: _confettiController,
        t: _t,
        onDone: () => context.pop(),
      );
    }

    final viewPadding = MediaQuery.of(context).viewPadding;
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          // Feed
          PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            physics: keyboardOpen
                ? const NeverScrollableScrollPhysics()
                : const _ReviewFeedPhysics(),
            itemCount: _cards.length + 1, // +1 for end card
            onPageChanged: _onPageChanged,
            itemBuilder: (context, index) {
              // End-of-review card
              if (index >= _cards.length) {
                return _buildEndCard();
              }

              final question = _questionAt(index);
              final interaction = _interactionFor(index);
              final isReadOnly = index < _currentIndex;

              return ReviewFeedPage(
                key: ValueKey('review_feed_$index'),
                question: question,
                questionIndex: index,
                interaction: interaction,
                isReadOnly: isReadOnly,
                t: _t,
                onOptionSelected: _onOptionSelected,
                onMultiAnswerToggle: _onMultiAnswerToggle,
                onMultiAnswerSubmit: _onMultiAnswerSubmit,
                onWrittenAnswerSubmit: _onWrittenAnswerSubmit,
                onOrderingReorder: _onOrderingReorder,
                onOrderingSubmit: _onOrderingSubmit,
                onMatchingPairSelect: _onMatchingPairSelect,
                onMatchingPairRemove: _onMatchingPairRemove,
                onMatchingSubmit: _onMatchingSubmit,
              );
            },
          ),
          // Floating X button (top-right)
          Positioned(
            top: viewPadding.top + 12,
            right: 16,
            child: _GlassCircleButton(
              icon: Icons.close,
              iconColor: AppTheme.textPrimary.withValues(alpha: 0.7),
              onTap: _showExitConfirmation,
            ),
          ),
          // Confetti
          Align(
            alignment: Alignment.topCenter,
            child: IgnorePointer(
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: AppTheme.confettiColors,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEndCard() {
    final accuracy =
        _totalReviewed > 0 ? (_correctCount / _totalReviewed * 100) : 0.0;

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: GlassContainer(
            borderRadius: AppTheme.borderRadiusLarge,
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: AppTheme.glassDecoration(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    accuracy >= 80 ? '🎉' : accuracy >= 50 ? '👍' : '💪',
                    style: const TextStyle(fontSize: 48),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    accuracy >= 80
                        ? _t('outstanding')
                        : accuracy >= 50
                            ? _t('good_job')
                            : _t('keep_practicing'),
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _StatColumn(
                        value: '$_correctCount',
                        label: _t('correct_short'),
                        color: AppTheme.success,
                      ),
                      Container(
                        width: 1,
                        height: 32,
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        color: AppTheme.overlay.withValues(alpha: 0.15),
                      ),
                      _StatColumn(
                        value: '${_totalReviewed - _correctCount}',
                        label: _t('wrong_short'),
                        color: AppTheme.primaryRed,
                      ),
                      Container(
                        width: 1,
                        height: 32,
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        color: AppTheme.overlay.withValues(alpha: 0.15),
                      ),
                      _StatColumn(
                        value: '${_cards.length}',
                        label: _t('total_short'),
                        color: AppTheme.primaryCyan,
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  GestureDetector(
                    onTap: _finishSession,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.primaryCyan.withValues(alpha: 0.8),
                            AppTheme.primaryBlue.withValues(alpha: 0.8),
                          ],
                        ),
                        borderRadius: AppTheme.borderRadiusMedium,
                      ),
                      child: Text(
                        _t('finish'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassCircleButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _GlassCircleButton({
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        sigma: 20,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.overlay.withValues(alpha: 0.12),
            border: Border.all(
              color: AppTheme.overlay.withValues(alpha: 0.15),
            ),
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatColumn({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: AppTheme.textPrimary.withValues(alpha: 0.5),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _ReviewFeedPhysics extends PageScrollPhysics {
  const _ReviewFeedPhysics() : super();

  @override
  _ReviewFeedPhysics applyTo(ScrollPhysics? ancestor) {
    return const _ReviewFeedPhysics();
  }

  @override
  SpringDescription get spring => const SpringDescription(
        mass: 0.5,
        stiffness: 100,
        damping: 14,
      );
}
