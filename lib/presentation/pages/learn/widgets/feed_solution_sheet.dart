import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/providers/bridge_providers.dart';
import '../../../widgets/glass_container_widget.dart';
import '../../../widgets/latex_text_widget.dart';
import '../learn_page_state.dart';

/// Shows AI-generated solution in a glass-styled bottom sheet.
///
/// Listens to the [stateStream] so the sheet updates reactively
/// when the solution finishes generating.
void showFeedSolutionSheet({
  required BuildContext context,
  required String question,
  required String correctAnswer,
  required Stream<LearnPageState> stateStream,
  required LearnPageState currentState,
  required int questionIndex,
  required String solutionLabel,
  required String aiSubtitleLabel,
  required String generatingLabel,
  required String correctAnswerLabel,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _FeedSolutionSheetContent(
      question: question,
      correctAnswer: correctAnswer,
      stateStream: stateStream,
      initialState: currentState,
      questionIndex: questionIndex,
      solutionLabel: solutionLabel,
      aiSubtitleLabel: aiSubtitleLabel,
      generatingLabel: generatingLabel,
      correctAnswerLabel: correctAnswerLabel,
    ),
  );
}

class _FeedSolutionSheetContent extends ConsumerStatefulWidget {
  final String question;
  final String correctAnswer;
  final Stream<LearnPageState> stateStream;
  final LearnPageState initialState;
  final int questionIndex;
  final String solutionLabel;
  final String aiSubtitleLabel;
  final String generatingLabel;
  final String correctAnswerLabel;

  const _FeedSolutionSheetContent({
    required this.question,
    required this.correctAnswer,
    required this.stateStream,
    required this.initialState,
    required this.questionIndex,
    required this.solutionLabel,
    required this.aiSubtitleLabel,
    required this.generatingLabel,
    required this.correctAnswerLabel,
  });

  @override
  ConsumerState<_FeedSolutionSheetContent> createState() =>
      _FeedSolutionSheetContentState();
}

class _FeedSolutionSheetContentState
    extends ConsumerState<_FeedSolutionSheetContent> {
  late bool _isLoading;
  late String? _solutionText;
  StreamSubscription<LearnPageState>? _subscription;

  // Typewriter animation state
  int _visibleChars = 0;
  Timer? _typewriterTimer;
  bool _typewriterDone = false;

  @override
  void initState() {
    super.initState();
    final interaction =
        widget.initialState.interactionFor(widget.questionIndex);
    _solutionText = interaction.solutionText;
    // Treat as loading if no solution text yet (covers the gap before
    // controller sets isLoadingSolution=true)
    _isLoading = interaction.isLoadingSolution || _solutionText == null;

    // If solution already exists (cached), show it fully
    if (_solutionText != null) {
      _visibleChars = _solutionText!.length;
      _typewriterDone = true;
    }

    _subscription = widget.stateStream.listen((state) {
      if (!mounted) return;
      final interaction = state.interactionFor(widget.questionIndex);
      final newLoading = interaction.isLoadingSolution || interaction.solutionText == null;
      final newText = interaction.solutionText;
      if (newLoading != _isLoading || newText != _solutionText) {
        final wasLoading = _isLoading;
        setState(() {
          _isLoading = newLoading;
          _solutionText = newText;
        });
        // Start typewriter when text arrives after loading
        if (wasLoading && !newLoading && newText != null && !_typewriterDone) {
          _startTypewriter(newText);
        }
      }
    });
  }

  void _startTypewriter(String text) {
    _visibleChars = 0;
    // ~30 chars per tick at 16ms = fast smooth reveal
    _typewriterTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!mounted) {
        _typewriterTimer?.cancel();
        return;
      }
      final step = (text.length / 120).ceil().clamp(1, 8);
      _visibleChars += step;
      if (_visibleChars >= text.length) {
        _visibleChars = text.length;
        _typewriterDone = true;
        _typewriterTimer?.cancel();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _typewriterTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = ref.read(settingsServiceProvider).textScale;
    final maxHeight = MediaQuery.of(context).size.height * 0.75;

    return GlassContainer(
      sigma: 25,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        decoration: BoxDecoration(
          color: AppTheme.background.withValues(alpha: 0.85),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(
            color: AppTheme.overlay.withValues(alpha: 0.15),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.overlay.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.amber.withValues(alpha: 0.25),
                          Colors.orange.withValues(alpha: 0.15),
                        ],
                      ),
                      borderRadius: AppTheme.borderRadiusLarge,
                      border: Border.all(
                          color: Colors.amber.withValues(alpha: 0.3)),
                    ),
                    child: const Icon(CupertinoIcons.sparkles,
                        color: Colors.amber, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.solutionLabel,
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          widget.aiSubtitleLabel,
                          style: TextStyle(
                            color:
                                AppTheme.textPrimary.withValues(alpha: 0.5),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Content
            Flexible(
              child: _isLoading
                  ? Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 36,
                            height: 36,
                            child: CircularProgressIndicator(
                              color: Colors.amber,
                              strokeWidth: 3,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            widget.generatingLabel,
                            style: TextStyle(
                              color: AppTheme.textPrimary
                                  .withValues(alpha: 0.6),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MarkdownLatexText(
                            (_solutionText ?? '').substring(
                              0,
                              _visibleChars.clamp(0, (_solutionText ?? '').length),
                            ),
                            baseStyle: TextStyle(
                              color: AppTheme.textPrimary
                                  .withValues(alpha: 0.9),
                              fontSize: 15 * scale,
                              height: 1.7,
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Correct answer box — fades in after typewriter finishes
                          AnimatedOpacity(
                            opacity: _typewriterDone ? 1.0 : 0.0,
                            duration: AppTheme.animationNormal,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color:
                                    AppTheme.success.withValues(alpha: 0.1),
                                borderRadius: AppTheme.borderRadiusLarge,
                                border: Border.all(
                                  color: AppTheme.success
                                      .withValues(alpha: 0.3),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.check_circle,
                                        color: AppTheme.success
                                            .withValues(alpha: 0.8),
                                        size: 14,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        widget.correctAnswerLabel
                                            .toUpperCase(),
                                        style: TextStyle(
                                          color: AppTheme.success
                                              .withValues(alpha: 0.8),
                                          fontSize: 10 * scale,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  LatexText(
                                    widget.correctAnswer,
                                    style: TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 14 * scale,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    alignment: WrapAlignment.start,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
