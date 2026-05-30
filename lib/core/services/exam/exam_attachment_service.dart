import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../domain/entities/exam_attachment.dart';
import '../../constants/constants.dart';

/// Manages file attachments for exams — copy, store, delete.
abstract class IExamAttachmentService {
  Future<void> init();
  Future<ExamAttachment> addAttachment(String examId, File sourceFile);
  Future<void> removeAttachment(String examId, String attachmentId, String storagePath);
  Future<void> removeAllAttachments(String examId);
  File getAttachmentFile(String storagePath);
}

class ExamAttachmentService implements IExamAttachmentService {
  late final Directory _baseDir;

  static const _allowedExtensions = {
    'pdf', 'png', 'jpg', 'jpeg', 'webp', 'heic',
  };

  static const _imageExtensions = {'png', 'jpg', 'jpeg', 'webp', 'heic'};

  @override
  Future<void> init() async {
    final appDocs = await getApplicationDocumentsDirectory();
    _baseDir = Directory(p.join(appDocs.path, 'attachments'));
    if (!_baseDir.existsSync()) {
      await _baseDir.create(recursive: true);
    }
  }

  @override
  Future<ExamAttachment> addAttachment(String examId, File sourceFile) async {
    // Validate file exists
    if (!sourceFile.existsSync()) {
      throw Exception('File not found');
    }

    // Validate size
    final size = await sourceFile.length();
    if (size > AppConstants.maxFileUploadSizeBytes) {
      throw Exception('File too large (max 10 MB)');
    }

    // Validate extension
    final ext = p.extension(sourceFile.path).toLowerCase().replaceFirst('.', '');
    if (!_allowedExtensions.contains(ext)) {
      throw Exception('Unsupported file type: .$ext');
    }

    // Create exam attachment directory
    final examDir = Directory(p.join(_baseDir.path, examId));
    if (!examDir.existsSync()) {
      await examDir.create(recursive: true);
    }

    // Generate unique ID and copy file
    final id = _generateId();
    final destFileName = '$id.$ext';
    final storagePath = p.join('attachments', examId, destFileName);
    final destFile = File(p.join(_baseDir.path, examId, destFileName));

    await sourceFile.copy(destFile.path);

    final type = _imageExtensions.contains(ext)
        ? ExamAttachmentType.image
        : ExamAttachmentType.pdf;

    return ExamAttachment(
      id: id,
      fileName: p.basename(sourceFile.path),
      storagePath: storagePath,
      fileSizeBytes: size,
      type: type,
      addedAt: DateTime.now(),
    );
  }

  @override
  Future<void> removeAttachment(String examId, String attachmentId, String storagePath) async {
    final file = getAttachmentFile(storagePath);
    if (file.existsSync()) {
      await file.delete();
    }
  }

  @override
  Future<void> removeAllAttachments(String examId) async {
    final examDir = Directory(p.join(_baseDir.path, examId));
    if (examDir.existsSync()) {
      await examDir.delete(recursive: true);
    }
  }

  @override
  File getAttachmentFile(String storagePath) {
    if (storagePath.contains('..')) {
      throw ArgumentError('Invalid storage path');
    }
    final appDocsPath = _baseDir.parent.path;
    return File(p.join(appDocsPath, storagePath));
  }

  static final _random = Random();
  String _generateId() =>
      '${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(99999)}';

  @visibleForTesting
  static IExamAttachmentService? testInstance;
}
