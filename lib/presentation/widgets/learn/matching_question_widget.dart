import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_theme.dart';
import '../../../core/providers/bridge_providers.dart';
import '../../../domain/entities/study_session_question.dart';
import '../latex_text_widget.dart';

/// Matching question widget — tap or drag to connect term-definition pairs.
class MatchingQuestion extends ConsumerStatefulWidget {
  final StudySessionQuestion question;
  final int questionIndex;
  final Map<String, String> matchedPairs;
  final bool submitted;
  final String questionLabel;
  final int? totalQuestions;
  final String submitLabel;
  final void Function(String term, String definition) onPairSelect;
  final void Function(String term) onPairRemove;
  final VoidCallback onSubmit;
  final Widget actionButtons;

  const MatchingQuestion({
    super.key,
    required this.question,
    required this.questionIndex,
    required this.matchedPairs,
    required this.submitted,
    required this.questionLabel,
    this.totalQuestions,
    required this.submitLabel,
    required this.onPairSelect,
    required this.onPairRemove,
    required this.onSubmit,
    this.actionButtons = const SizedBox.shrink(),
  });

  @override
  ConsumerState<MatchingQuestion> createState() => _MatchingQuestionState();
}

class _MatchingQuestionState extends ConsumerState<MatchingQuestion>
    with TickerProviderStateMixin {
  String? _selectedTerm;

  // Pulse animation for selected term
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Staggered reveal for submit results
  AnimationController? _revealController;
  List<Animation<double>> _revealAnimations = [];

  // Drag-to-connect state
  final GlobalKey _stackKey = GlobalKey();
  final Map<String, GlobalKey> _termKeys = {};
  final Map<String, GlobalKey> _defKeys = {};
  String? _dragSource; // the term or def text being dragged
  bool _dragFromTerm = true; // true = dragging from term column
  Offset? _dragStartOffset; // in Stack-local coords
  Offset? _dragCurrentOffset; // in Stack-local coords
  String? _dragHoverTarget; // item currently under finger

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(MatchingQuestion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.submitted && !oldWidget.submitted) {
      _pulseController.stop();
      _pulseController.reset();
      _cancelDrag();
      _startRevealAnimation();
    }
  }

  void _startRevealAnimation() {
    final count = (widget.question.matchPairs ?? {}).keys.length;
    _revealController?.dispose();
    _revealController = AnimationController(
      duration: Duration(milliseconds: 200 * count + 200),
      vsync: this,
    );
    _revealAnimations = List.generate(count, (i) {
      final start = (i / (count + 1)).clamp(0.0, 1.0);
      final end = ((i + 1.5) / (count + 1)).clamp(0.0, 1.0);
      return CurvedAnimation(
        parent: _revealController!,
        curve: Interval(start, end, curve: Curves.easeOut),
      );
    });
    _revealController!.forward();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _revealController?.dispose();
    super.dispose();
  }

  int? _pairIndex(String term) {
    final entries = widget.matchedPairs.entries.toList();
    for (int i = 0; i < entries.length; i++) {
      if (entries[i].key == term) return i + 1;
    }
    return null;
  }

  int? _pairIndexForDef(String def) {
    final entries = widget.matchedPairs.entries.toList();
    for (int i = 0; i < entries.length; i++) {
      if (entries[i].value == def) return i + 1;
    }
    return null;
  }

  // --- Drag helpers ---

  Offset? _globalToStack(Offset global) {
    final rb = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (rb == null) return null;
    return rb.globalToLocal(global);
  }

  Offset? _tileCenterInStack(GlobalKey key) {
    final rb = key.currentContext?.findRenderObject() as RenderBox?;
    if (rb == null) return null;
    final size = rb.size;
    final global = rb.localToGlobal(Offset(size.width / 2, size.height / 2));
    return _globalToStack(global);
  }

  void _onPanStart(DragStartDetails details, String item, bool fromTerm) {
    final stackOffset = _globalToStack(details.globalPosition);
    if (stackOffset == null) return;

    // Find the tile's center for the line start point
    final keys = fromTerm ? _termKeys : _defKeys;
    final tileCenter = _tileCenterInStack(keys[item]!);

    setState(() {
      _dragSource = item;
      _dragFromTerm = fromTerm;
      _dragStartOffset = tileCenter ?? stackOffset;
      _dragCurrentOffset = stackOffset;
      _dragHoverTarget = null;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final stackOffset = _globalToStack(details.globalPosition);
    if (stackOffset == null) return;

    // Hit-test the opposite column
    final targetKeys = _dragFromTerm ? _defKeys : _termKeys;
    String? hover;
    for (final entry in targetKeys.entries) {
      final rb = entry.value.currentContext?.findRenderObject() as RenderBox?;
      if (rb == null) continue;
      final topLeft = rb.localToGlobal(Offset.zero);
      final rect = topLeft & rb.size;
      if (rect.contains(details.globalPosition)) {
        hover = entry.key;
        break;
      }
    }

    setState(() {
      _dragCurrentOffset = stackOffset;
      _dragHoverTarget = hover;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_dragSource == null || _dragHoverTarget == null) {
      _cancelDrag();
      return;
    }

    final source = _dragSource!;
    final target = _dragHoverTarget!;

    if (_dragFromTerm) {
      // source = term, target = def
      final matchedDefs = widget.matchedPairs.values.toSet();
      if (!matchedDefs.contains(target)) {
        ref.read(soundServiceProvider).connect();
        ref.read(hapticServiceProvider).success();
        widget.onPairSelect(source, target);
      }
    } else {
      // source = def, target = term
      if (!widget.matchedPairs.containsKey(target)) {
        ref.read(soundServiceProvider).connect();
        ref.read(hapticServiceProvider).success();
        widget.onPairSelect(target, source);
      }
    }

    _cancelDrag();
  }

  void _cancelDrag() {
    setState(() {
      _dragSource = null;
      _dragStartOffset = null;
      _dragCurrentOffset = null;
      _dragHoverTarget = null;
    });
  }

  bool get _isDragging => _dragSource != null && _dragCurrentOffset != null;

  @override
  Widget build(BuildContext context) {
    final scale = ref.read(settingsServiceProvider).textScale;
    final correctPairs = widget.question.matchPairs ?? {};
    final terms = correctPairs.keys.toList();
    // Options contain shuffled definitions
    final definitions = widget.question.options;
    final matchedDefs = widget.matchedPairs.values.toSet();
    final allMatched = widget.matchedPairs.length == terms.length;
    final isDraggingActive = _isDragging;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${widget.questionLabel} ${widget.questionIndex + 1}${widget.totalQuestions != null ? ' / ${widget.totalQuestions}' : ''}',
            style: TextStyle(
              color: AppTheme.textPrimary.withValues(alpha: 0.7),
              fontSize: 14 * scale,
            ),
          ),
          SizedBox(height: 6 * scale),
          LatexText(
            widget.question.question,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18 * scale,
              fontWeight: FontWeight.bold,
            ),
            alignment: WrapAlignment.start,
          ),
          SizedBox(height: 16 * scale),
          // Two-column layout with line overlay
          Stack(
            key: _stackKey,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Terms column
                  Expanded(
                    child: Column(
                      children: List.generate(terms.length, (termIdx) {
                        final term = terms[termIdx];
                        final isMatched =
                            widget.matchedPairs.containsKey(term);
                        final isSelected = _selectedTerm == term;
                        final isCorrectMatch = widget.submitted &&
                            isMatched &&
                            widget.matchedPairs[term] == correctPairs[term];
                        final isWrongMatch = widget.submitted &&
                            isMatched &&
                            widget.matchedPairs[term] != correctPairs[term];
                        final pairIdx = _pairIndex(term);
                        final isDragHover =
                            !_dragFromTerm && _dragHoverTarget == term;

                        _termKeys.putIfAbsent(term, GlobalKey.new);

                        Widget tile = Padding(
                          padding:
                              EdgeInsets.symmetric(vertical: 4.0 * scale),
                          child: GestureDetector(
                            onTap: widget.submitted
                                ? null
                                : () {
                                    if (isMatched) {
                                      ref
                                          .read(soundServiceProvider)
                                          .disconnect();
                                      ref
                                          .read(hapticServiceProvider)
                                          .optionSelect();
                                      widget.onPairRemove(term);
                                      setState(
                                          () => _selectedTerm = null);
                                    } else {
                                      ref
                                          .read(hapticServiceProvider)
                                          .optionSelect();
                                      setState(() {
                                        _selectedTerm =
                                            _selectedTerm == term
                                                ? null
                                                : term;
                                        if (_selectedTerm != null) {
                                          _pulseController.repeat(
                                              reverse: true);
                                        } else {
                                          _pulseController.stop();
                                          _pulseController.reset();
                                        }
                                      });
                                    }
                                  },
                            onPanStart: widget.submitted || isMatched
                                ? null
                                : (d) =>
                                    _onPanStart(d, term, true),
                            onPanUpdate: widget.submitted || isMatched
                                ? null
                                : (_dragSource == term
                                    ? _onPanUpdate
                                    : null),
                            onPanEnd: widget.submitted || isMatched
                                ? null
                                : (_dragSource == term
                                    ? _onPanEnd
                                    : null),
                            child: AnimatedContainer(
                              key: _termKeys[term],
                              duration:
                                  const Duration(milliseconds: 200),
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10 * scale),
                              decoration: BoxDecoration(
                                color: isCorrectMatch
                                    ? AppTheme.success
                                        .withValues(alpha: 0.15)
                                    : isWrongMatch
                                        ? AppTheme.error
                                            .withValues(alpha: 0.15)
                                        : isDragHover
                                            ? AppTheme.primaryCyan
                                                .withValues(alpha: 0.2)
                                            : isSelected
                                                ? AppTheme.primaryCyan
                                                    .withValues(
                                                        alpha: 0.15)
                                                : isMatched &&
                                                        pairIdx != null
                                                    ? _pairColor(
                                                            pairIdx - 1)
                                                        .withValues(
                                                            alpha: 0.12)
                                                    : AppTheme.overlay
                                                        .withValues(
                                                            alpha: 0.08),
                                borderRadius:
                                    AppTheme.borderRadiusMedium,
                                border: Border.all(
                                  color: isCorrectMatch
                                      ? AppTheme.success
                                          .withValues(alpha: 0.5)
                                      : isWrongMatch
                                          ? AppTheme.error
                                              .withValues(alpha: 0.5)
                                          : isDragHover
                                              ? AppTheme.primaryCyan
                                                  .withValues(
                                                      alpha: 0.6)
                                              : isSelected
                                                  ? AppTheme.primaryCyan
                                                      .withValues(
                                                          alpha: 0.5)
                                                  : isMatched &&
                                                          pairIdx != null
                                                      ? _pairColor(
                                                              pairIdx -
                                                                  1)
                                                          .withValues(
                                                              alpha: 0.4)
                                                      : AppTheme.overlay
                                                          .withValues(
                                                              alpha:
                                                                  0.15),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: LatexText(
                                      term,
                                      style: TextStyle(
                                        color: isCorrectMatch
                                            ? AppTheme.success
                                            : isWrongMatch
                                                ? AppTheme.error
                                                : AppTheme.textPrimary,
                                        fontSize: 14 * scale,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      alignment: WrapAlignment.start,
                                    ),
                                  ),
                                  if (isMatched &&
                                      !widget.submitted &&
                                      pairIdx != null)
                                    _PairBadge(
                                        index: pairIdx,
                                        scale: scale,
                                        color:
                                            _pairColor(pairIdx - 1)),
                                ],
                              ),
                            ),
                          ),
                        );

                        // Pulse animation for selected term
                        if (isSelected) {
                          tile = AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (context, child) =>
                                Transform.scale(
                              scale: _pulseAnimation.value,
                              child: child,
                            ),
                            child: tile,
                          );
                        }

                        // Staggered reveal on submit
                        if (widget.submitted &&
                            termIdx < _revealAnimations.length) {
                          tile = FadeTransition(
                            opacity: _revealAnimations[termIdx],
                            child: tile,
                          );
                        }

                        return tile;
                      }),
                    ),
                  ),
                  SizedBox(width: 8 * scale),
                  // Definitions column
                  Expanded(
                    child: Column(
                      children: definitions.map((def) {
                        final isUsed = matchedDefs.contains(def);
                        final userTerm = widget.matchedPairs.entries
                            .where((e) => e.value == def)
                            .map((e) => e.key)
                            .firstOrNull;
                        final isCorrectForThisDef = widget.submitted &&
                            userTerm != null &&
                            correctPairs[userTerm] == def;
                        final pairIdx = _pairIndexForDef(def);
                        final isDragHover =
                            _dragFromTerm && _dragHoverTarget == def;

                        _defKeys.putIfAbsent(def, GlobalKey.new);

                        return Padding(
                          padding:
                              EdgeInsets.symmetric(vertical: 4.0 * scale),
                          child: GestureDetector(
                            onTap: widget.submitted || isUsed
                                ? null
                                : () {
                                    if (_selectedTerm != null) {
                                      ref
                                          .read(soundServiceProvider)
                                          .connect();
                                      ref
                                          .read(hapticServiceProvider)
                                          .success();
                                      widget.onPairSelect(
                                          _selectedTerm!, def);
                                      setState(() {
                                        _selectedTerm = null;
                                        _pulseController.stop();
                                        _pulseController.reset();
                                      });
                                    }
                                  },
                            onPanStart: widget.submitted || isUsed
                                ? null
                                : (d) =>
                                    _onPanStart(d, def, false),
                            onPanUpdate: widget.submitted || isUsed
                                ? null
                                : (_dragSource == def
                                    ? _onPanUpdate
                                    : null),
                            onPanEnd: widget.submitted || isUsed
                                ? null
                                : (_dragSource == def
                                    ? _onPanEnd
                                    : null),
                            child: AnimatedContainer(
                              key: _defKeys[def],
                              duration:
                                  const Duration(milliseconds: 200),
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10 * scale),
                              decoration: BoxDecoration(
                                color: isUsed
                                    ? (widget.submitted
                                        ? (isCorrectForThisDef
                                            ? AppTheme.success
                                                .withValues(alpha: 0.15)
                                            : AppTheme.error
                                                .withValues(alpha: 0.15))
                                        : pairIdx != null
                                            ? _pairColor(pairIdx - 1)
                                                .withValues(alpha: 0.12)
                                            : AppTheme.primaryPurple
                                                .withValues(alpha: 0.12))
                                    : isDragHover
                                        ? AppTheme.primaryCyan
                                            .withValues(alpha: 0.2)
                                        : (_selectedTerm != null ||
                                                isDraggingActive)
                                            ? AppTheme.primaryCyan
                                                .withValues(alpha: 0.08)
                                            : AppTheme.overlay
                                                .withValues(alpha: 0.08),
                                borderRadius:
                                    AppTheme.borderRadiusMedium,
                                border: Border.all(
                                  color: isUsed
                                      ? (widget.submitted
                                          ? (isCorrectForThisDef
                                              ? AppTheme.success
                                                  .withValues(
                                                      alpha: 0.5)
                                              : AppTheme.error
                                                  .withValues(
                                                      alpha: 0.5))
                                          : pairIdx != null
                                              ? _pairColor(pairIdx - 1)
                                                  .withValues(
                                                      alpha: 0.4)
                                              : AppTheme.primaryPurple
                                                  .withValues(
                                                      alpha: 0.4))
                                      : isDragHover
                                          ? AppTheme.primaryCyan
                                              .withValues(alpha: 0.6)
                                          : (_selectedTerm != null ||
                                                  isDraggingActive)
                                              ? AppTheme.primaryCyan
                                                  .withValues(
                                                      alpha: 0.3)
                                              : AppTheme.overlay
                                                  .withValues(
                                                      alpha: 0.15),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  if (isUsed &&
                                      !widget.submitted &&
                                      pairIdx != null) ...[
                                    _PairBadge(
                                        index: pairIdx,
                                        scale: scale,
                                        color:
                                            _pairColor(pairIdx - 1)),
                                    const SizedBox(width: 6),
                                  ],
                                  Expanded(
                                    child: LatexText(
                                      def,
                                      style: TextStyle(
                                        color: isUsed &&
                                                widget.submitted
                                            ? (isCorrectForThisDef
                                                ? AppTheme.success
                                                : AppTheme.error)
                                            : AppTheme.textPrimary
                                                .withValues(
                                                    alpha: isUsed
                                                        ? 0.5
                                                        : 1.0),
                                        fontSize: 14 * scale,
                                      ),
                                      alignment: WrapAlignment.start,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
              // Connection line overlay
              if (_isDragging &&
                  _dragStartOffset != null &&
                  _dragCurrentOffset != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _ConnectionLinePainter(
                        start: _dragStartOffset!,
                        end: _dragCurrentOffset!,
                        color: AppTheme.primaryCyan,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 12 * scale),
          if (!widget.submitted)
            GestureDetector(
              onTap: allMatched ? widget.onSubmit : null,
              child: AnimatedContainer(
                duration: AppTheme.animationFast,
                width: double.infinity,
                height: AppTheme.buttonHeight,
                decoration: BoxDecoration(
                  color: AppTheme.overlay.withValues(alpha: 0.08),
                  borderRadius: AppTheme.borderRadiusMedium,
                  border: Border.all(
                    color: allMatched
                        ? AppTheme.primaryCyan.withValues(alpha: 0.5)
                        : AppTheme.overlay.withValues(alpha: 0.15),
                  ),
                ),
                child: Center(
                  child: Text(
                    widget.submitLabel,
                    style: TextStyle(
                      color: allMatched
                          ? AppTheme.primaryCyan
                          : AppTheme.textPrimary.withValues(alpha: 0.3),
                      fontSize: 16 * scale,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          widget.actionButtons,
        ],
      ),
    );
  }
}

/// Draws a bezier curve from [start] to [end] with a dot at the endpoint.
class _ConnectionLinePainter extends CustomPainter {
  final Offset start;
  final Offset end;
  final Color color;

  _ConnectionLinePainter({
    required this.start,
    required this.end,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Horizontal offset for control points — creates a natural curve
    final dx = (end.dx - start.dx).abs() * 0.4;
    final cp1 = Offset(start.dx + (end.dx > start.dx ? dx : -dx), start.dy);
    final cp2 = Offset(end.dx + (end.dx > start.dx ? -dx : dx), end.dy);

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, end.dx, end.dy);

    canvas.drawPath(path, paint);

    // Dot at finger position
    final dotPaint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(end, 5, dotPaint);
  }

  @override
  bool shouldRepaint(_ConnectionLinePainter oldDelegate) =>
      start != oldDelegate.start ||
      end != oldDelegate.end ||
      color != oldDelegate.color;
}

/// Returns a distinct color for each matched pair (avoids green/red used for
/// correct/wrong feedback).
Color _pairColor(int pairIndex) {
  final colors = [
    AppTheme.primaryCyan,
    AppTheme.primaryPurple,
    AppTheme.primaryOrange,
    AppTheme.primaryBlue,
    AppTheme.primaryPink,
    AppTheme.primaryYellow,
  ];
  return colors[pairIndex % colors.length];
}

/// Small numbered badge showing which pair a term/definition belongs to.
class _PairBadge extends StatelessWidget {
  final int index;
  final double scale;
  final Color color;

  const _PairBadge(
      {required this.index, required this.scale, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      duration: const Duration(milliseconds: 200),
      scale: 1.0,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.25),
          border: Border.all(
            color: color.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            '$index',
            style: TextStyle(
              color: color,
              fontSize: 11 * scale,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
