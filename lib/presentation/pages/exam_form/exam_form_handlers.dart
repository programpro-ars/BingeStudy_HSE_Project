// ignore_for_file: invalid_use_of_protected_member
part of 'exam_form_page.dart';

/// Handlers for [_ExamFormPageState]: save, attachments, AI generation, helpers.
extension _ExamFormHandlers on _ExamFormPageState {
  // ── Extraction Progress ─────────────────────────────────────────

  void _startExtractionProgress() {
    setState(() {
      _extractionProgress = 0.08;
      _showExtractionCard = true;
    });
    _extractionTimer?.cancel();
    _extractionTimer = Timer.periodic(
      const Duration(milliseconds: 100),
      (_) {
        if (_extractionProgress >= 0.97) return;
        final remaining = 0.98 - _extractionProgress;
        final increment = (remaining * 0.04).clamp(0.002, 0.03);
        setState(() => _extractionProgress += increment);
      },
    );
  }

  void _stopExtractionProgress() {
    _extractionTimer?.cancel();
    _extractionTimer = null;
    setState(() => _extractionProgress = 1.0);
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _showExtractionCard = false);
    });
  }

  // ── Save ──────────────────────────────────────────────────────────

  Future<void> _saveExam() async {
    if (_isSaving) return;

    if (_nameController.text.trim().isEmpty) {
      SnackBarHelper.showError(context, _t('error_exam_name_required'));
      return;
    }

    final finalSubtopics = List<String>.from(_subtopics);
    if (_currentInputText.isNotEmpty &&
        !finalSubtopics.contains(_currentInputText)) {
      finalSubtopics.add(_currentInputText);
    }

    // Allow empty subtopics if attachments are present (topics will be extracted)
    final hasAttachments = _totalAttachmentCount > 0;
    if (finalSubtopics.isEmpty && !hasAttachments) {
      SnackBarHelper.showError(context, _t('error_subtopic_required'));
      return;
    }

    setState(() => _isSaving = true);

    final attachmentService = ref.read(examAttachmentServiceProvider);
    final examId = widget.existingExam?.id ?? Exam.generateId();
    final newAttachments = <ExamAttachment>[];

    try {
      // Process pending removals
      for (final id in _pendingRemovals) {
        final existing = _attachments.where((a) => a.id == id).firstOrNull;
        if (existing == null) continue;
        await attachmentService.removeAttachment(
            examId, id, existing.storagePath);
      }

      // Process pending additions
      for (final pending in _pendingAdditions) {
        final attachment =
            await attachmentService.addAttachment(examId, pending.file);
        newAttachments.add(attachment);
      }

      // Build final attachment list
      final finalAttachments = [
        ..._attachments.where((a) => !_pendingRemovals.contains(a.id)),
        ...newAttachments,
      ];

      var exam = Exam(
        id: examId,
        name: _nameController.text.trim(),
        examDate: _selectedDate,
        subtopics: finalSubtopics,
        createdAt: widget.existingExam?.createdAt ?? DateTime.now(),
        lastStudiedAt: widget.existingExam?.lastStudiedAt,
        colorIndex: _selectedColorIndex,
        keyConcepts: widget.existingExam?.keyConcepts,
        topicTerminology: widget.existingExam?.topicTerminology,
        difficultyIndicators: widget.existingExam?.difficultyIndicators,
        documentContext: widget.existingExam?.documentContext,
        attachments:
            finalAttachments.isEmpty ? null : finalAttachments,
      );

      final examService = ref.read(examServiceProvider);
      if (widget.existingExam == null) {
        await examService.createExam(exam);
      } else {
        await examService.updateExam(exam);
      }

      // Extract content from new attachments (always synchronous)
      if (_pendingAdditions.isNotEmpty) {
        _startExtractionProgress();
        try {
          final extractor = ref.read(attachmentContextExtractorProvider);
          final language = ref.read(settingsProvider).language;
          final enrichedExam =
              await extractor.processNewAttachments(exam, language);
          await examService.updateExam(enrichedExam);
          exam = enrichedExam;
        } catch (e) {
          logger.warning('Attachment extraction failed',
              tag: 'ExamFormPage', error: e);
          if (mounted) {
            SnackBarHelper.showError(context, _t('error_extraction_failed'));
          }
        }
        _stopExtractionProgress();
      }

      if (mounted) {
        context.pop(true);
      }
    } catch (e) {
      // Clean up any attachments copied before the failure
      for (final added in newAttachments) {
        try {
          await attachmentService.removeAttachment(
              examId, added.id, added.storagePath);
        } catch (_) {
          // Best-effort cleanup
        }
      }
      if (mounted) {
        setState(() => _isSaving = false);
        SnackBarHelper.showError(context, _t('error_save_exam'));
      }
    }
  }

  // ── Attachments ───────────────────────────────────────────────────

  Future<void> _showAttachmentPicker() async {
    final file = await ExamFormAttachmentPicker.show(
      context: context,
      canAdd: _canAddAttachment,
      t: _t,
      onHaptic: _haptics.buttonTap,
    );

    if (file != null && mounted) {
      setState(() {
        _pendingAdditions.add(PendingAttachment(file: file));
      });
    }
  }

  void _removeExistingAttachment(String attachmentId) {
    _haptics.cardTap();
    setState(() => _pendingRemovals.add(attachmentId));
  }

  void _removePendingAttachment(int index) {
    _haptics.cardTap();
    setState(() => _pendingAdditions.removeAt(index));
  }

  // ── AI Topic Generation ──────────────────────────────────────────

  Future<void> _generateTopicsWithAI() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      SnackBarHelper.showError(context, _t('error_name_required_for_ai'));
      return;
    }

    if (_isGeneratingTopics) return;

    const maxTopics = 20;
    if (_subtopics.length >= maxTopics) return;

    _haptics.buttonTap();
    setState(() => _isGeneratingTopics = true);

    try {
      final language = ref.read(settingsProvider).language;
      final topics = await ref
          .read(geminiDataSourceProvider)
          .generateTopicsForExam(name, language);

      if (!mounted) return;

      final existing = _subtopics.map((t) => t.toLowerCase()).toSet();
      for (final topic in topics) {
        final trimmed = topic.trim();
        if (trimmed.isNotEmpty &&
            existing.add(trimmed.toLowerCase()) &&
            _subtopics.length < maxTopics) {
          _subtopics.add(trimmed);
        }
      }

      setState(() => _topicGenKey++);
    } catch (_) {
      if (mounted) {
        SnackBarHelper.showError(context, _t('error_generate_topics'));
      }
    } finally {
      if (mounted) setState(() => _isGeneratingTopics = false);
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────

  String _formatDate(DateTime date) {
    final lang = ref.read(settingsProvider).language;
    return '${DateFormatter.monthShort(date.month, lang)} ${date.day}, ${date.year}';
  }

  String _relativeDateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = target.difference(today).inDays;
    if (diff == 0) return _t('today').replaceAll('!', '');
    if (diff == 1) return _t('tomorrow');
    if (diff < 0) return _t('past');
    if (diff <= 7) return '$diff ${_t('days_until')}';
    return '';
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
