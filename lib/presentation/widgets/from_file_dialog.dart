import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
import 'from_file/from_file_buttons_widget.dart';
import 'from_file/from_file_controller.dart';
import 'from_file/from_file_state.dart';
import 'glass_container_widget.dart';
import 'liquid_loading_indicator_widget.dart';

// Re-export so existing importers of from_file_dialog.dart still see
// FromFileResult without changing their imports.
export 'from_file/from_file_state.dart' show FromFileResult;

/// Dialog for uploading exam files and extracting topics.
class FromFileDialog extends ConsumerStatefulWidget {
  final String Function(String) t;
  final String language;
  final bool fillTopicsOnly;

  const FromFileDialog({
    super.key,
    required this.t,
    required this.language,
    this.fillTopicsOnly = false,
  });

  /// Show the dialog and return the result.
  static Future<FromFileResult?> show({
    required BuildContext context,
    required String Function(String) t,
    required String language,
    bool fillTopicsOnly = false,
  }) {
    return Navigator.of(context).push<FromFileResult>(
      PageRouteBuilder<FromFileResult>(
        opaque: false,
        pageBuilder: (_, _, _) => FromFileDialog(
          t: t,
          language: language,
          fillTopicsOnly: fillTopicsOnly,
        ),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity:
              CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
        transitionDuration: AppTheme.animationNormal,
        reverseTransitionDuration: AppTheme.animationNormal,
      ),
    );
  }

  @override
  ConsumerState<FromFileDialog> createState() => _FromFileDialogState();
}

class _FromFileDialogState extends ConsumerState<FromFileDialog> {
  late final FromFileController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ref.read(fromFileControllerProvider(widget.language));
  }

  Future<void> _pickFile() async {
    await _controller.pickFile();
  }

  Future<void> _takePhoto() async {
    await _controller.takePhoto();
  }

  Future<void> _pickFromGallery() async {
    await _controller.pickFromGallery();
  }

  Future<void> _createExamAndStart() async {
    if (_controller.extractionResult == null) return;

    final exam = await _controller.createExamFromExtraction();

    if (mounted) {
      Navigator.of(context).pop(FromFileResult(
        topics: _controller.extractionResult!.topics,
        createdExam: exam,
        startStudySession: true,
      ));
    }
  }

  void _useTopicsOnly() {
    if (_controller.extractionResult == null) return;

    Navigator.of(context).pop(FromFileResult(
      topics: _controller.extractionResult!.topics,
      startStudySession: false,
    ));
  }

  @override
  Widget build(BuildContext context) {
    // Keep the autoDispose provider alive while dialog is mounted.
    ref.watch(fromFileControllerProvider(widget.language));

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      CupertinoIcons.xmark,
                      color: AppTheme.textPrimary.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      widget.t('from_file_title'),
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content – rebuilds when controller notifies
            Expanded(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) {
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: _buildContent(),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return GlassContainer(
      borderRadius: BorderRadius.circular(24),
      sigma: 20,
      child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppTheme.overlay.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppTheme.overlay.withValues(alpha: 0.12),
            ),
          ),
          child: AnimatedSize(
            duration: AppTheme.animationNormal,
            curve: Curves.easeInOut,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: _buildStateContent(),
            ),
          ),
        ),
    );
  }

  Widget _buildStateContent() {
    switch (_controller.state) {
      case FromFileDialogState.initial:
      case FromFileDialogState.picking:
        return _buildInitialState();
      case FromFileDialogState.extracting:
        return _buildExtractingState();
      case FromFileDialogState.results:
        return _buildResultsState();
      case FromFileDialogState.error:
        return _buildErrorState();
    }
  }

  Widget _buildInitialState() {
    final isLoading = _controller.state == FromFileDialogState.picking;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppTheme.primaryCyan.withValues(alpha: 0.3),
              ),
            ),
            child: ClipRRect(
              borderRadius: AppTheme.borderRadiusMedium,
              child: Image.asset(
                'assets/headers/scan_document.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: AppTheme.primaryCyan.withValues(alpha: 0.05),
                  child: Icon(
                    Icons.document_scanner_rounded,
                    size: 64,
                    color: AppTheme.primaryCyan.withValues(alpha: 0.8),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          widget.t('from_file_desc'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.textPrimary.withValues(alpha: 0.7),
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 20),
        // Camera button (primary)
        FromFilePrimaryButton(
          onTap: isLoading ? null : _takePhoto,
          label: widget.t('take_photo'),
          icon: CupertinoIcons.camera_fill,
          isLoading: isLoading && _controller.isFromCamera,
        ),
        const SizedBox(height: 12),
        // Gallery button (secondary)
        FromFileSecondaryButton(
          onTap: isLoading ? () {} : _pickFromGallery,
          label: widget.t('from_gallery'),
          icon: CupertinoIcons.photo,
          isLoading: isLoading && _controller.isFromGallery,
        ),
        const SizedBox(height: 12),
        // File picker button (secondary)
        FromFileSecondaryButton(
          onTap: isLoading ? () {} : _pickFile,
          label: widget.t('from_file_select'),
          icon: CupertinoIcons.folder_open,
          isLoading: isLoading && !_controller.isFromCamera && !_controller.isFromGallery,
        ),
        const SizedBox(height: 16),
        Text(
          widget.t('from_file_formats'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.textPrimary.withValues(alpha: 0.4),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildExtractingState() {
    final step = _controller.extractionStep;
    final progress = _controller.extractionProgress;

    // Map step keys to translated text
    String stepText;
    if (step.startsWith('processing_chunk_')) {
      final parts = step.split('_');
      // processing_chunk_N_M
      if (parts.length >= 4) {
        stepText = widget.t('from_file_processing_chunk')
            .replaceAll('{current}', parts[2])
            .replaceAll('{total}', parts[3]);
      } else {
        stepText = widget.t('from_file_extracting');
      }
    } else if (step == 'extracting_text') {
      stepText = widget.t('from_file_extracting_text');
    } else if (step == 'merging_results') {
      stepText = widget.t('from_file_merging_results');
    } else {
      stepText = widget.t('from_file_extracting');
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const LiquidLoadingIndicator(),
        const SizedBox(height: 24),
        Text(
          widget.t('from_file_analyzing'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.textPrimary.withValues(alpha: 0.7),
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor:
                  AppTheme.primaryCyan.withValues(alpha: 0.15),
              valueColor:
                  AlwaysStoppedAnimation<Color>(AppTheme.primaryCyan),
              minHeight: 4,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          stepText,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.primaryCyan.withValues(alpha: 0.7),
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildResultsState() {
    final result = _controller.extractionResult!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.t('from_file_success'),
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),

        // Exam name
        if (result.examName != null && !widget.fillTopicsOnly) ...[
          const SizedBox(height: 4),
          Text(
            result.examName!,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 20),

        // Topics section
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.overlay.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppTheme.overlay.withValues(alpha: 0.08),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    CupertinoIcons.book,
                    color: AppTheme.primaryCyan.withValues(alpha: 0.7),
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${widget.t('from_file_topics')} · ${result.topics.length}',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: result.topics.map(_buildTopicChip).toList(),
              ),
            ],
          ),
        ),

        // Summary
        if (result.summary != null) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.overlay.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppTheme.overlay.withValues(alpha: 0.08),
              ),
            ),
            child: Text(
              result.summary!,
              style: TextStyle(
                color: AppTheme.textPrimary.withValues(alpha: 0.7),
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),

        // Action buttons
        if (widget.fillTopicsOnly) ...[
          FromFilePrimaryButton(
            onTap: _useTopicsOnly,
            label: widget.t('use_topics'),
          ),
        ] else ...[
          FromFilePrimaryButton(
            onTap: _createExamAndStart,
            label: widget.t('from_file_create_exam'),
          ),
        ],
      ],
    );
  }

  Widget _buildErrorState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          CupertinoIcons.exclamationmark_circle,
          size: 56,
          color: AppTheme.error.withValues(alpha: 0.8),
        ),
        const SizedBox(height: 20),
        Text(
          widget.t('error'),
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _controller.errorMessage ?? widget.t('from_file_error'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.textPrimary.withValues(alpha: 0.6),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 24),
        FromFilePrimaryButton(
          onTap: _pickFile,
          label: widget.t('retry'),
          icon: CupertinoIcons.refresh,
        ),
      ],
    );
  }

  Widget _buildTopicChip(String topic) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primaryCyan.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        border: Border.all(
          color: AppTheme.primaryCyan.withValues(alpha: 0.2),
        ),
      ),
      child: Text(
        topic,
        style: TextStyle(
          color: AppTheme.primaryCyan.withValues(alpha: 0.85),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
