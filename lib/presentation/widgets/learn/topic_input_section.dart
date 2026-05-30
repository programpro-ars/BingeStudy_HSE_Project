import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../liquid_topic_input_widget.dart';

class TopicInputSection extends ConsumerWidget {
  final TextEditingController controller;
  final String hintText;
  final String topicLimitText;
  final String addTopicLabel;
  final String Function(String) t;
  final ValueChanged<List<String>> onTopicsChanged;
  final VoidCallback onSubmit;
  final VoidCallback? onScanExam;

  const TopicInputSection({
    super.key,
    required this.controller,
    required this.hintText,
    required this.topicLimitText,
    required this.addTopicLabel,
    required this.t,
    required this.onTopicsChanged,
    required this.onSubmit,
    this.onScanExam,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const maxTopics = 20;

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LiquidTopicInput(
            controller: controller,
            maxTopics: maxTopics,
            onTopicsChanged: onTopicsChanged,
            hintText: hintText,
            topicLimitText: topicLimitText,
            addTopicLabel: addTopicLabel,
            fromFileLabel: t('from_file'),
            onSubmit: onSubmit,
            onScanExam: onScanExam,
          ),
        ],
      ),
    );
  }
}
