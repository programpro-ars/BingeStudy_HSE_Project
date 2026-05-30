import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_theme.dart';
import '../../../core/providers/bridge_providers.dart';
import '../../../domain/entities/study_session_question.dart';
import '../latex_text_widget.dart';

/// Ordering question widget — drag to arrange items in correct sequence.
class OrderingQuestion extends ConsumerStatefulWidget {
  final StudySessionQuestion question;
  final int questionIndex;
  final List<int> currentOrder;
  final bool submitted;
  final String questionLabel;
  final int? totalQuestions;
  final String submitLabel;
  final String dragHintLabel;
  final ValueChanged<List<int>> onReorder;
  final VoidCallback onSubmit;
  final Widget actionButtons;

  const OrderingQuestion({
    super.key,
    required this.question,
    required this.questionIndex,
    required this.currentOrder,
    required this.submitted,
    required this.questionLabel,
    this.totalQuestions,
    required this.submitLabel,
    required this.dragHintLabel,
    required this.onReorder,
    required this.onSubmit,
    this.actionButtons = const SizedBox.shrink(),
  });

  @override
  ConsumerState<OrderingQuestion> createState() => _OrderingQuestionState();
}

class _OrderingQuestionState extends ConsumerState<OrderingQuestion>
    with TickerProviderStateMixin {
  AnimationController? _revealController;
  List<Animation<double>> _revealAnimations = [];

  @override
  void didUpdateWidget(OrderingQuestion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.submitted && !oldWidget.submitted) {
      _startRevealAnimation(widget.currentOrder.length);
    }
  }

  void _startRevealAnimation(int itemCount) {
    _revealController?.dispose();
    _revealController = AnimationController(
      duration: Duration(milliseconds: 150 * itemCount + 200),
      vsync: this,
    );
    _revealAnimations = List.generate(itemCount, (i) {
      final start = (i / (itemCount + 1)).clamp(0.0, 1.0);
      final end = ((i + 1.5) / (itemCount + 1)).clamp(0.0, 1.0);
      return CurvedAnimation(
        parent: _revealController!,
        curve: Interval(start, end, curve: Curves.easeOut),
      );
    });
    _revealController!.forward();
  }

  @override
  void dispose() {
    _revealController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = ref.read(settingsServiceProvider).textScale;
    final options = widget.question.options;
    final correctIndices = widget.question.correctIndices;
    final order = widget.currentOrder.isEmpty
        ? List.generate(options.length, (i) => i)
        : widget.currentOrder;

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
          SizedBox(height: 8 * scale),
          if (!widget.submitted)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: AppTheme.primaryCyan.withValues(alpha: 0.12),
                border: Border.all(
                  color: AppTheme.primaryCyan.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.swap_vert,
                    size: 14 * scale,
                    color: AppTheme.primaryCyan.withValues(alpha: 0.9),
                  ),
                  SizedBox(width: 4 * scale),
                  Flexible(
                    child: Text(
                      widget.dragHintLabel,
                      style: TextStyle(
                        color: AppTheme.primaryCyan.withValues(alpha: 0.9),
                        fontSize: 13 * scale,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(height: 8 * scale),
          if (!widget.submitted)
            ReorderableListView.builder(
              shrinkWrap: true,
              buildDefaultDragHandles: false,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: order.length,
              proxyDecorator: (child, index, animation) {
                return AnimatedBuilder(
                  animation: animation,
                  builder: (context, child) {
                    final animValue =
                        Curves.easeInOut.transform(animation.value);
                    return Transform.scale(
                      scale: 1.0 + (animValue * 0.03),
                      child: Material(
                        color: Colors.transparent,
                        elevation: 4 * animValue,
                        shadowColor:
                            AppTheme.primaryCyan.withValues(alpha: 0.4),
                        borderRadius:
                            const BorderRadius.all(Radius.circular(12)),
                        child: child,
                      ),
                    );
                  },
                  child: child,
                );
              },
              onReorder: (oldIndex, newIndex) {
                ref.read(soundServiceProvider).snap();
                ref.read(hapticServiceProvider).optionSelect();
                final newOrder = List<int>.from(order);
                if (newIndex > oldIndex) newIndex--;
                final item = newOrder.removeAt(oldIndex);
                newOrder.insert(newIndex, item);
                widget.onReorder(newOrder);
              },
              itemBuilder: (context, i) {
                final optionIndex = order[i];
                return ReorderableDragStartListener(
                  key: ValueKey('order_$optionIndex'),
                  index: i,
                  child: _OrderTile(
                    position: i + 1,
                    text: options[optionIndex],
                    scale: scale,
                    animateHint: i == 0,
                  ),
                );
              },
            ),
          if (widget.submitted) ...[
            ...List.generate(order.length, (i) {
              final optionIndex = order[i];
              final isCorrectPosition =
                  correctIndices != null && i < correctIndices.length
                      ? correctIndices[i] == optionIndex
                      : false;

              final tile = Padding(
                padding: EdgeInsets.symmetric(vertical: 4.0 * scale),
                child: _OrderResultTile(
                  position: i + 1,
                  text: options[optionIndex],
                  isCorrect: isCorrectPosition,
                  correctText:
                      correctIndices != null && i < correctIndices.length
                          ? options[correctIndices[i]]
                          : null,
                  scale: scale,
                ),
              );

              if (i < _revealAnimations.length) {
                return FadeTransition(
                  opacity: _revealAnimations[i],
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.05, 0),
                      end: Offset.zero,
                    ).animate(_revealAnimations[i]),
                    child: tile,
                  ),
                );
              }
              return tile;
            }),
          ],
          SizedBox(height: 8 * scale),
          if (!widget.submitted)
            GestureDetector(
              onTap: widget.onSubmit,
              child: Container(
                width: double.infinity,
                height: AppTheme.buttonHeight,
                decoration: BoxDecoration(
                  color: AppTheme.overlay.withValues(alpha: 0.08),
                  borderRadius: AppTheme.borderRadiusMedium,
                  border: Border.all(
                    color: AppTheme.primaryCyan.withValues(alpha: 0.5),
                  ),
                ),
                child: Center(
                  child: Text(
                    widget.submitLabel,
                    style: TextStyle(
                      color: AppTheme.primaryCyan,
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

class _OrderTile extends StatefulWidget {
  final int position;
  final String text;
  final double scale;
  final bool animateHint;

  const _OrderTile({
    required this.position,
    required this.text,
    required this.scale,
    this.animateHint = false,
  });

  @override
  State<_OrderTile> createState() => _OrderTileState();
}

class _OrderTileState extends State<_OrderTile>
    with SingleTickerProviderStateMixin {
  int _hintPlayCount = 0;
  late final AnimationController _hintController;
  late final Animation<double> _wiggle;
  late final Animation<double> _handleOpacity;
  late final Animation<double> _lift;

  @override
  void initState() {
    super.initState();
    _hintController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Drag handle wiggle (rotation oscillation)
    _wiggle = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 0.08), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 0.08, end: -0.08), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -0.08, end: 0.06), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.06, end: 0), weight: 15),
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _hintController, curve: Curves.easeInOut));

    // Handle opacity pulse
    _handleOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.5, end: 0.9), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.9, end: 0.5), weight: 30),
      TweenSequenceItem(tween: ConstantTween(0.5), weight: 40),
    ]).animate(_hintController);

    // Lift and settle
    _lift = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _hintController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeInOut),
      ),
    );

    if (widget.animateHint) {
      _hintController.addStatusListener((status) {
        if (status == AnimationStatus.completed && _hintPlayCount < 2) {
          _hintPlayCount++;
          _hintController.reset();
          _hintController.forward();
        }
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _hintPlayCount = 1;
          _hintController.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _hintController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = Padding(
      padding: EdgeInsets.symmetric(vertical: 4.0 * widget.scale),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12 * widget.scale),
        decoration: BoxDecoration(
          color: AppTheme.overlay.withValues(alpha: 0.08),
          borderRadius: AppTheme.borderRadiusMedium,
          border: Border.all(
            color: AppTheme.overlay.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primaryCyan.withValues(alpha: 0.15),
                border: Border.all(
                  color: AppTheme.primaryCyan.withValues(alpha: 0.3),
                ),
              ),
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: Text(
                    '${widget.position}',
                    key: ValueKey('pos_${widget.position}'),
                    style: TextStyle(
                      color: AppTheme.primaryCyan,
                      fontSize: 14 * widget.scale,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: LatexText(
                widget.text,
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16 * widget.scale,
                ),
                alignment: WrapAlignment.start,
              ),
            ),
            AnimatedBuilder(
              animation: _hintController,
              builder: (context, child) => Transform.rotate(
                angle: _wiggle.value,
                child: Icon(
                  Icons.drag_handle,
                  color: AppTheme.textPrimary.withValues(
                    alpha: widget.animateHint ? _handleOpacity.value : 0.5,
                  ),
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (!widget.animateHint) return child;

    return AnimatedBuilder(
      animation: _hintController,
      builder: (context, _) => Transform.translate(
        offset: Offset(0, -8 * math.sin(_lift.value * math.pi)),
        child: child,
      ),
    );
  }
}

class _OrderResultTile extends StatelessWidget {
  final int position;
  final String text;
  final bool isCorrect;
  final String? correctText;
  final double scale;

  const _OrderResultTile({
    required this.position,
    required this.text,
    required this.isCorrect,
    this.correctText,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12 * scale),
      decoration: BoxDecoration(
        color: isCorrect
            ? AppTheme.success.withValues(alpha: 0.15)
            : AppTheme.error.withValues(alpha: 0.15),
        borderRadius: AppTheme.borderRadiusMedium,
        border: Border.all(
          color: isCorrect
              ? AppTheme.success.withValues(alpha: 0.5)
              : AppTheme.error.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCorrect
                  ? AppTheme.success.withValues(alpha: 0.3)
                  : AppTheme.error.withValues(alpha: 0.3),
            ),
            child: Center(
              child: Icon(
                isCorrect ? Icons.check : Icons.close,
                size: 16,
                color: isCorrect ? AppTheme.success : AppTheme.error,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LatexText(
                  text,
                  style: TextStyle(
                    color: isCorrect ? AppTheme.success : AppTheme.error,
                    fontSize: 16 * scale,
                    fontWeight: FontWeight.w600,
                    decoration:
                        isCorrect ? null : TextDecoration.lineThrough,
                  ),
                  alignment: WrapAlignment.start,
                ),
                if (!isCorrect && correctText != null) ...[
                  const SizedBox(height: 4),
                  LatexText(
                    correctText!,
                    style: TextStyle(
                      color: AppTheme.success,
                      fontSize: 14 * scale,
                    ),
                    alignment: WrapAlignment.start,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
