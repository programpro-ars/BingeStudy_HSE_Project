import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/app_theme.dart';
import '../../../core/constants/constants.dart';
import '../../../core/providers/bridge_providers.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/providers/usecase_providers.dart';
import '../../../core/services/platform/haptic_service.dart';
import '../../../core/services/platform/logger_service.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/snackbar_helper.dart';
import '../../../domain/entities/exam.dart';
import '../../../domain/entities/exam_attachment.dart';
import '../../widgets/liquid_topic_input_widget.dart';
import 'exam_form_attachments.dart';
import 'exam_form_date_picker.dart';

part 'exam_form_builders.dart';
part 'exam_form_handlers.dart';

/// Full-screen page for creating or editing an exam.
class ExamFormPage extends ConsumerStatefulWidget {
  final Exam? existingExam;

  const ExamFormPage({super.key, this.existingExam});

  @override
  ConsumerState<ExamFormPage> createState() => _ExamFormPageState();
}

class _ExamFormPageState extends ConsumerState<ExamFormPage> {
  late TextEditingController _nameController;
  DateTime? _selectedDate;
  late int _selectedColorIndex;
  List<String> _subtopics = [];
  String _currentInputText = '';
  bool _isSaving = false;
  bool _isGeneratingTopics = false;
  double _extractionProgress = 0.0;
  Timer? _extractionTimer;
  bool _showExtractionCard = false;
  int _topicGenKey = 0; // bumped to force LiquidTopicInput rebuild

  // Attachment state
  late List<ExamAttachment> _attachments;
  final List<PendingAttachment> _pendingAdditions = [];
  final List<String> _pendingRemovals = []; // attachment IDs to remove on save

  IHapticService get _haptics => ref.read(hapticServiceProvider);
  SettingsStateNotifier get _sn => ref.read(settingsProvider.notifier);
  String _t(String key) => _sn.t(key);

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.existingExam?.name ?? '');
    _selectedDate = widget.existingExam?.examDate;
    _selectedColorIndex = widget.existingExam?.colorIndex ?? 0;
    _subtopics = List<String>.from(widget.existingExam?.subtopics ?? []);
    _attachments =
        List<ExamAttachment>.from(widget.existingExam?.attachments ?? []);
  }

  @override
  void dispose() {
    _extractionTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  int get _totalAttachmentCount =>
      _attachments.length -
      _pendingRemovals.length +
      _pendingAdditions.length;

  bool get _canAddAttachment =>
      _totalAttachmentCount < AppConstants.maxAttachmentsPerExam;

  // ── Build ─────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    const maxTopics = 20;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: SafeArea(
          child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 28),

                    // ── Name ──
                    _buildLabel(_t('exam_name')),
                    const SizedBox(height: 10),
                    _buildTextField(
                      controller: _nameController,
                      hintText: _t('exam_name_hint'),
                    ),
                    const SizedBox(height: 24),

                    // ── Date + Color (grouped) ──
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.overlay.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                        border: Border.all(
                          color: AppTheme.overlay.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDateRow(),
                          const SizedBox(height: 16),
                          _buildColorPicker(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── Subtopics ──
                    _buildLabel(
                        '${_t('subtopics')} (1-$maxTopics)'),
                    const SizedBox(height: 12),
                    LiquidTopicInput(
                      key: ValueKey('topics_$_topicGenKey'),
                      onTopicsChanged: (topics) =>
                          setState(() => _subtopics = topics),
                      onCurrentTextChanged: (text) =>
                          setState(() => _currentInputText = text),
                      maxTopics: maxTopics,
                      hintText: _t('subtopics_hint'),
                      topicLimitText: _t('max_subtopics')
                          .replaceAll(RegExp(r'\d+'), '$maxTopics'),
                      onScanExam: _showAttachmentPicker,
                      fromFileLabel: _t('add_attachment'),
                      onAITopics: _generateTopicsWithAI,
                      aiTopicsLabel: _t('ai_generate_topics'),
                      aiTopicsIcon: Icon(
                        CupertinoIcons.sparkles,
                        size: 13,
                        color: AppTheme.primaryCyan.withValues(alpha: 0.70),
                      ),
                      isGeneratingTopics: _isGeneratingTopics,
                      initialTopics: _subtopics.isNotEmpty
                          ? _subtopics
                          : widget.existingExam?.subtopics,
                    ),

                    // Attachment chips
                    _buildAttachmentChips(),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            // Sticky save button
            Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: AppTheme.overlay.withValues(alpha: 0.06),
                  ),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildExtractionCard(),
                  _buildSaveButton(),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
