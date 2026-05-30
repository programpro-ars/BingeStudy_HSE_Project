import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/app_theme.dart';
import '../../../core/constants/constants.dart';
import '../../../core/services/platform/logger_service.dart';
import '../../../core/utils/snackbar_helper.dart';
import '../../../domain/entities/exam_attachment.dart';

/// Data holder for a file that has been picked but not yet persisted.
class PendingAttachment {
  final File file;
  const PendingAttachment({required this.file});
}

/// Helper that shows the attachment picker bottom sheet and handles
/// camera / gallery / file picking.
class ExamFormAttachmentPicker {
  ExamFormAttachmentPicker._();

  static Future<File?> show({
    required BuildContext context,
    required bool canAdd,
    required String Function(String) t,
    required VoidCallback onHaptic,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (!canAdd) {
      SnackBarHelper.showError(
          context,
          t('max_attachments')
              .replaceAll('{count}', '${AppConstants.maxAttachmentsPerExam}'));
      return null;
    }

    onHaptic();

    await Future.delayed(const Duration(milliseconds: 150));
    if (!context.mounted) return null;

    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        decoration: BoxDecoration(
          color: AppTheme.isDark
              ? Colors.black.withValues(alpha: 0.90)
              : AppTheme.sheetBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppTheme.overlay.withValues(alpha: 0.08),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.overlay.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  t('add_attachment'),
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                // Options grid
                Row(
                  children: [
                    Expanded(
                      child: PickerOptionCard(
                        icon: CupertinoIcons.camera_fill,
                        label: t('camera'),
                        color: AppTheme.primaryCyan,
                        onTap: () => Navigator.pop(ctx, 'camera'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PickerOptionCard(
                        icon: CupertinoIcons.photo_fill,
                        label: t('gallery'),
                        color: AppTheme.primaryPurple,
                        onTap: () => Navigator.pop(ctx, 'gallery'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PickerOptionCard(
                        icon: CupertinoIcons.doc_fill,
                        label: t('file'),
                        color: AppTheme.primaryOrange,
                        onTap: () => Navigator.pop(ctx, 'file'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (choice == null || !context.mounted) return null;

    File? file;
    switch (choice) {
      case 'camera':
        file = await _takePhoto(context, t);
      case 'gallery':
        file = await _pickFromGallery(context, t);
      case 'file':
        file = await _pickFile(context, t);
    }

    return file;
  }

  static Future<File?> _pickFile(
      BuildContext context, String Function(String) t) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg', 'webp', 'heic'],
        allowMultiple: false,
      );
      if (result == null || result.files.isEmpty) return null;
      final path = result.files.first.path;
      if (path == null) return null;
      final file = File(path);
      if (await file.length() > AppConstants.maxFileUploadSizeBytes) {
        if (context.mounted) {
          SnackBarHelper.showError(context, t('error_file_too_large'));
        }
        return null;
      }
      return file;
    } catch (e) {
      logger.warning('File picker failed', tag: 'AttachmentPicker', error: e);
      if (context.mounted) {
        SnackBarHelper.showError(context, t('error_file_picker'));
      }
      return null;
    }
  }

  static Future<File?> _takePhoto(BuildContext context, String Function(String) t) async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1536,
        maxHeight: 1536,
        imageQuality: 75,
      );
      if (image == null) return null;
      return File(image.path);
    } catch (e) {
      logger.warning('Camera capture failed', tag: 'AttachmentPicker', error: e);
      if (context.mounted) {
        SnackBarHelper.showError(context, t('error_camera'));
      }
      return null;
    }
  }

  static Future<File?> _pickFromGallery(BuildContext context, String Function(String) t) async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1536,
        maxHeight: 1536,
        imageQuality: 75,
      );
      if (image == null) return null;
      return File(image.path);
    } catch (e) {
      logger.warning('Gallery picker failed', tag: 'AttachmentPicker', error: e);
      if (context.mounted) {
        SnackBarHelper.showError(context, t('error_gallery'));
      }
      return null;
    }
  }
}

/// Chip showing an attachment file with a remove button.
class AttachmentChip extends StatelessWidget {
  final String fileName;
  final String? fileSize;
  final ExamAttachmentType type;
  final VoidCallback onRemove;

  const AttachmentChip({
    super.key,
    required this.fileName,
    this.fileSize,
    required this.type,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final icon = type == ExamAttachmentType.pdf
        ? CupertinoIcons.doc_fill
        : CupertinoIcons.photo_fill;

    // Truncate long names
    final displayName = fileName.length > 20
        ? '${fileName.substring(0, 17)}...'
        : fileName;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
      decoration: BoxDecoration(
        color: AppTheme.overlay.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppTheme.overlay.withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: AppTheme.textPrimary.withValues(alpha: 0.35),
          ),
          const SizedBox(width: 6),
          Text(
            displayName,
            style: TextStyle(
              color: AppTheme.textPrimary.withValues(alpha: 0.6),
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
          if (fileSize != null) ...[
            const SizedBox(width: 4),
            Text(
              fileSize!,
              style: TextStyle(
                color: AppTheme.textPrimary.withValues(alpha: 0.2),
                fontSize: 10,
              ),
            ),
          ],
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onRemove,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Icon(
                CupertinoIcons.xmark,
                size: 11,
                color: AppTheme.textPrimary.withValues(alpha: 0.25),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One of the three picker options (camera / gallery / file).
class PickerOptionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const PickerOptionCard({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: color.withValues(alpha: 0.15),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 18,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: AppTheme.textPrimary.withValues(alpha: 0.8),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
