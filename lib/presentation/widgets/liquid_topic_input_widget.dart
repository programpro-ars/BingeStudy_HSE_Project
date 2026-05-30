import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import 'glass_container_widget.dart';

class LiquidTopicInput extends StatefulWidget {
  final Function(List<String>) onTopicsChanged;
  final Function(String)? onCurrentTextChanged;
  final int maxTopics;
  final TextEditingController? controller;
  final String? hintText;
  final String? topicLimitText;
  final String? addTopicLabel;
  final String? fromFileLabel;
  final VoidCallback? onSubmit;
  final VoidCallback? onScanExam;
  final VoidCallback? onAITopics;
  final String? aiTopicsLabel;
  final Widget? aiTopicsIcon;
  final bool isGeneratingTopics;
  final List<String>? initialTopics;

  const LiquidTopicInput({
    super.key,
    required this.onTopicsChanged,
    this.onCurrentTextChanged,
    this.maxTopics = 3,
    this.controller,
    this.hintText,
    this.topicLimitText,
    this.addTopicLabel,
    this.fromFileLabel,
    this.onSubmit,
    this.onScanExam,
    this.onAITopics,
    this.aiTopicsLabel,
    this.aiTopicsIcon,
    this.isGeneratingTopics = false,
    this.initialTopics,
  });

  @override
  State<LiquidTopicInput> createState() => _LiquidTopicInputState();
}

class _LiquidTopicInputState extends State<LiquidTopicInput>
    with SingleTickerProviderStateMixin {
  late TextEditingController _controller;
  late List<String> _topics;
  late AnimationController _gradientController;
  VoidCallback? _textListener;

  List<Color> get _topicColors => [
    AppTheme.primaryCyan,
    AppTheme.primaryPurple,
    AppTheme.primaryOrange,
    AppTheme.primaryGreen,
    AppTheme.primaryPink,
    AppTheme.primaryYellow,
  ];

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _topics = List<String>.from(widget.initialTopics ?? []);
    _gradientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);

    // Listen to text changes and notify parent
    _textListener = () {
      widget.onCurrentTextChanged?.call(_controller.text.trim());
    };
    _controller.addListener(_textListener!);
  }

  void _addTopic() {
    final text = _controller.text.trim();
    if (text.isNotEmpty &&
        _topics.length < widget.maxTopics &&
        !_topics.contains(text)) {
      setState(() {
        _topics.add(text);
        _controller.clear();
      });
      widget.onTopicsChanged(_topics);
    }
  }

  void _removeTopic(String topic) {
    setState(() {
      _topics.remove(topic);
    });
    widget.onTopicsChanged(_topics);
  }

  @override
  void dispose() {
    if (_textListener != null) {
      _controller.removeListener(_textListener!);
    }
    _gradientController.dispose();
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool limitReached = _topics.length >= widget.maxTopics;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_topics.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _topics
                  .asMap()
                  .entries
                  .map((entry) => _buildGlassTag(entry.value, entry.key))
                  .toList(),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: Stack(
                children: [
                  GlassContainer(
                    borderRadius: AppTheme.borderRadiusLarge,
                    sigma: 10,
                    child: TextField(
                      controller: _controller,
                      style:
                          TextStyle(color: AppTheme.textPrimary, fontSize: 16),
                      decoration: InputDecoration(
                        hintText: limitReached
                            ? ''
                            : (widget.hintText ??
                                (_topics.isEmpty
                                    ? 'Enter topic...'
                                    : 'Add another topic...')),
                        hintStyle: TextStyle(
                            color: AppTheme.textPrimary.withValues(alpha: 0.5)),
                        border: InputBorder.none,
                        filled: true,
                        fillColor: AppTheme.overlay.withValues(alpha: 0.08),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 16),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: AppTheme.borderRadiusLarge,
                          borderSide: BorderSide(
                              color: AppTheme.overlay.withValues(alpha: 0.1)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: AppTheme.borderRadiusLarge,
                          borderSide: BorderSide(
                              color: AppTheme.overlay.withValues(alpha: 0.3)),
                        ),
                      ),
                      onSubmitted: (_) => _addTopic(),
                      enabled: !limitReached,
                    ),
                  ),
                  if (limitReached)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.2),
                          borderRadius: AppTheme.borderRadiusLarge,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          widget.topicLimitText ?? "Topic Limit Reached",
                          style: TextStyle(
                            color: AppTheme.textPrimary.withValues(alpha: 0.6),
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (widget.onSubmit != null) ...[
              const SizedBox(width: 12),
              GestureDetector(
                onTap: widget.onSubmit,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.overlay.withValues(alpha: 0.1),
                    border: Border.all(
                      color: AppTheme.overlay.withValues(alpha: 0.2),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    CupertinoIcons.arrow_up_circle,
                    color: AppTheme.textPrimary.withValues(alpha: 0.8),
                    size: 32,
                  ),
                ),
              ),
            ],
          ],
        ),
        if ((widget.onScanExam != null || widget.addTopicLabel != null || widget.onAITopics != null) &&
            _topics.length < widget.maxTopics) ...[
          const SizedBox(height: 12),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.onScanExam != null) ...[
                  GestureDetector(
                    onTap: widget.onScanExam,
                    behavior: HitTestBehavior.opaque,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            CupertinoIcons.arrow_down_doc,
                            color: AppTheme.textPrimary.withValues(alpha: 0.6),
                            size: 15,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            widget.fromFileLabel ?? "From File",
                            style: TextStyle(
                              color: AppTheme.textPrimary.withValues(alpha: 0.6),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (widget.addTopicLabel != null || widget.onAITopics != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Container(
                        width: 1,
                        height: 14,
                        color: AppTheme.overlay.withValues(alpha: 0.2),
                      ),
                    ),
                ],
                if (widget.onAITopics != null) ...[
                  GestureDetector(
                    onTap: widget.isGeneratingTopics ? null : widget.onAITopics,
                    child: widget.isGeneratingTopics
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CupertinoActivityIndicator(
                                radius: 6,
                                color: AppTheme.primaryCyan.withValues(alpha: 0.6),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                widget.aiTopicsLabel ?? 'AI Topics',
                                style: TextStyle(
                                  color: AppTheme.primaryCyan.withValues(alpha: 0.6),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.aiTopicsIcon != null) ...[
                                widget.aiTopicsIcon!,
                                const SizedBox(width: 5),
                              ],
                              Text(
                                widget.aiTopicsLabel ?? 'AI Topics',
                                style: TextStyle(
                                  color: AppTheme.primaryCyan.withValues(alpha: 0.70),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                  ),
                  if (widget.addTopicLabel != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Container(
                        width: 1,
                        height: 14,
                        color: AppTheme.overlay.withValues(alpha: 0.2),
                      ),
                    ),
                ],
                if (widget.addTopicLabel != null)
                  GestureDetector(
                    onTap: _addTopic,
                    behavior: HitTestBehavior.opaque,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          widget.addTopicLabel!,
                          style: TextStyle(
                            color: AppTheme.textPrimary.withValues(alpha: 0.6),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildGlassTag(String topic, int index) {
    final color = _topicColors[index % _topicColors.length];
    return GlassContainer(
      key: ValueKey('topic_${index}_$topic'),
      borderRadius: BorderRadius.circular(20),
      sigma: 10,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                topic,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: color, fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _removeTopic(topic),
              child: Icon(CupertinoIcons.xmark,
                  size: 16, color: color.withValues(alpha: 0.8)),
            ),
          ],
        ),
      ),
    );
  }
}
