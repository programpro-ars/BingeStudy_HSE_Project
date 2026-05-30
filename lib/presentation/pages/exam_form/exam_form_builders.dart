// ignore_for_file: invalid_use_of_protected_member
part of 'exam_form_page.dart';

/// UI builder methods for [_ExamFormPageState].
extension _ExamFormBuilders on _ExamFormPageState {
  // ── App Bar ───────────────────────────────────────────────────────

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.existingExam == null
                      ? _t('create_exam')
                      : _t('edit_exam'),
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.existingExam == null
                      ? _t('create_exam_desc')
                      : _t('edit_exam_desc'),
                  style: TextStyle(
                    color: AppTheme.textPrimary.withValues(alpha: 0.35),
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              _haptics.buttonTap();
              context.pop();
            },
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTheme.overlay.withValues(alpha: 0.06),
                shape: BoxShape.circle,
              ),
              child: Icon(
                CupertinoIcons.xmark,
                size: 14,
                color: AppTheme.textPrimary.withValues(alpha: 0.45),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Date Picker ───────────────────────────────────────────────────

  Widget _buildDateRow() {
    final relative = _selectedDate != null
        ? _relativeDateLabel(_selectedDate!)
        : '';

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _haptics.cardTap();
        FocusManager.instance.primaryFocus?.unfocus();
        _showDatePickerSheet();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(
              CupertinoIcons.calendar,
              size: 15,
              color: AppTheme.textPrimary.withValues(alpha: 0.40),
            ),
            const SizedBox(width: 8),
            Text(
              _selectedDate != null
                  ? _formatDate(_selectedDate!)
                  : _t('no_date'),
              style: TextStyle(
                color: _selectedDate != null
                    ? AppTheme.textPrimary.withValues(alpha: 0.80)
                    : AppTheme.textPrimary.withValues(alpha: 0.30),
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (_selectedDate != null) ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () {
                  _haptics.cardTap();
                  setState(() => _selectedDate = null);
                },
                child: Icon(
                  CupertinoIcons.xmark_circle_fill,
                  size: 14,
                  color: AppTheme.textPrimary.withValues(alpha: 0.25),
                ),
              ),
            ],
            if (relative.isNotEmpty) ...[
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.primaryCyan.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  relative,
                  style: TextStyle(
                    color: AppTheme.primaryCyan.withValues(alpha: 0.80),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const Spacer(),
            Text(
              _t('change'),
              style: TextStyle(
                color: AppTheme.textPrimary.withValues(alpha: 0.30),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDatePickerSheet() {
    showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => ExamFormDatePickerSheet(
        selectedDate: _selectedDate ?? DateTime.now().add(const Duration(days: 7)),
        t: _t,
      ),
    ).then((picked) {
      if (mounted && picked != null) {
        setState(() => _selectedDate = picked);
      }
    });
  }

  // ── Attachment Chips ─────────────────────────────────────────────

  Widget _buildAttachmentChips() {
    final visibleExisting =
        _attachments.where((a) => !_pendingRemovals.contains(a.id)).toList();
    final hasAny =
        visibleExisting.isNotEmpty || _pendingAdditions.isNotEmpty;

    if (!hasAny) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ...visibleExisting.map((a) => AttachmentChip(
                fileName: a.fileName,
                fileSize: _formatFileSize(a.fileSizeBytes),
                type: a.type,
                onRemove: () => _removeExistingAttachment(a.id),
              )),
          ..._pendingAdditions.asMap().entries.map((e) {
            final file = e.value.file;
            final name = file.path.split('/').last;
            final ext = name.split('.').last.toLowerCase();
            final isImage = ['png', 'jpg', 'jpeg', 'webp', 'heic']
                .contains(ext);
            return AttachmentChip(
              fileName: name,
              fileSize: null,
              type: isImage
                  ? ExamAttachmentType.image
                  : ExamAttachmentType.pdf,
              onRemove: () => _removePendingAttachment(e.key),
            );
          }),
        ],
      ),
    );
  }

  // ── Extraction Progress Card ─────────────────────────────────────

  Widget _buildExtractionCard() {
    return AnimatedSize(
      duration: AppTheme.animationNormal,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: _showExtractionCard
          ? AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: _showExtractionCard ? 1.0 : 0.0,
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: AppTheme.overlay.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  border: Border.all(
                    color: AppTheme.primaryCyan.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  children: [
                    PulsingIcon(
                      icon: CupertinoIcons.doc_text_search,
                      color: AppTheme.primaryCyan,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _t('analyzing_attachments'),
                            style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: _extractionProgress,
                              backgroundColor:
                                  AppTheme.overlay.withValues(alpha: 0.08),
                              valueColor: AlwaysStoppedAnimation(
                                  AppTheme.primaryCyan),
                              minHeight: 4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
          : const SizedBox(width: double.infinity),
    );
  }

  // ── Save Button ───────────────────────────────────────────────────

  Widget _buildSaveButton() {
    return GestureDetector(
      onTap: _isSaving ? null : () {
        _haptics.buttonTap();
        _saveExam();
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: _isSaving
              ? AppTheme.primaryCyan.withValues(alpha: 0.5)
              : AppTheme.primaryCyan,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: _isSaving
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppTheme.isDark ? Colors.black : Colors.white,
                  ),
                )
              : Text(
                  _t('save'),
                  style: TextStyle(
                    color: AppTheme.isDark ? Colors.black : Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }

  // ── Shared Builders ───────────────────────────────────────────────

  Widget _buildColorPicker() {
    return Row(
      children: List.generate(AppTheme.examColors.length, (i) {
        final color = AppTheme.examColors[i];
        final isSelected = _selectedColorIndex == i;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              _haptics.cardTap();
              setState(() => _selectedColorIndex = i);
            },
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color:
                      color.withValues(alpha: isSelected ? 1.0 : 0.4),
                  shape: BoxShape.circle,
                  border: isSelected
                      ? Border.all(color: AppTheme.textPrimary, width: 2)
                      : null,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.4),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        color: AppTheme.textPrimary.withValues(alpha: 0.6),
        fontSize: 13,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.overlay.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: AppTheme.overlay.withValues(alpha: 0.08)),
      ),
      child: TextField(
        controller: controller,
        maxLength: 100,
        style: TextStyle(
          color: AppTheme.textPrimary,
          fontSize: 16,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
              color: AppTheme.textPrimary.withValues(alpha: 0.3)),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          counterText: '',
        ),
      ),
    );
  }
}
