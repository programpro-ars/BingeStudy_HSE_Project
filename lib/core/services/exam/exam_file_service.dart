import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

import '../../../domain/entities/exam.dart';
import '../../../domain/entities/topic_concept.dart';
import '../../../domain/repositories/gemini_repository.dart';
import '../../constants/constants.dart';
import '../../utils/app_exceptions.dart';
import '../platform/logger_service.dart';
import 'document_chunker.dart';
import 'exam_service.dart';
import 'extraction_result_merger.dart';
import 'pdf_text_extractor_service.dart';

/// Result of extracting exam information from a file.
class ExamExtractionResult {
  final bool isValid;
  final String? examName;
  final List<String> topics;
  final String? summary;
  final String? errorMessage;
  final List<TopicConcept>? keyConcepts;
  final Map<String, List<String>>? topicTerminology;
  final DifficultyIndicators? difficultyIndicators;
  final List<String>? testableTopics;
  final String? studyContext;

  const ExamExtractionResult({
    required this.isValid,
    this.examName,
    this.topics = const [],
    this.summary,
    this.errorMessage,
    this.keyConcepts,
    this.topicTerminology,
    this.difficultyIndicators,
    this.testableTopics,
    this.studyContext,
  });

  factory ExamExtractionResult.error(String message) {
    return ExamExtractionResult(
      isValid: false,
      errorMessage: message,
    );
  }

  factory ExamExtractionResult.fromJson(Map<String, dynamic> json) {
    final isValidExam = json['isValidExam'] as bool? ?? false;
    if (!isValidExam) {
      return const ExamExtractionResult(
        isValid: false,
        errorMessage: 'error_invalid_exam_file',
      );
    }

    final rawTopics = (json['topics'] as List<dynamic>?)
            ?.where((e) => e != null)
            .toList() ??
        [];

    // Extract topic names
    final topicsList = rawTopics
        .map((e) {
          if (e is Map<String, dynamic> && e.containsKey('name')) {
            return e['name'] as String;
          }
          return e.toString();
        })
        .where((t) => t.trim().isNotEmpty)
        .toList();

    // Extract keyConcepts and terminology from each topic
    List<TopicConcept>? keyConcepts;
    Map<String, List<String>>? topicTerminology;
    try {
      final concepts = <TopicConcept>[];
      final terminology = <String, List<String>>{};

      for (final topic in rawTopics) {
        if (topic is! Map<String, dynamic>) continue;
        final topicName = topic['name'] as String? ?? '';
        if (topicName.isEmpty) continue;

        // Parse keyConcepts for this topic
        final conceptsList = topic['keyConcepts'] as List<dynamic>?;
        if (conceptsList != null) {
          for (final concept in conceptsList) {
            concepts.add(TopicConcept(
              name: concept.toString(),
              parentTopic: topicName,
            ));
          }
        }

        // Parse terminology for this topic
        final termsList = topic['terminology'] as List<dynamic>?;
        if (termsList != null && termsList.isNotEmpty) {
          terminology[topicName] =
              termsList.map((t) => t.toString()).toList();
        }
      }

      if (concepts.isNotEmpty) keyConcepts = concepts;
      if (terminology.isNotEmpty) topicTerminology = terminology;
    } catch (e) {
      logger.debug('Failed to parse keyConcepts/terminology: $e',
          tag: 'ExamFileService');
    }

    // Parse difficultyIndicators
    DifficultyIndicators? difficultyIndicators;
    try {
      final diffJson = json['difficultyIndicators'] as Map<String, dynamic>?;
      if (diffJson != null) {
        difficultyIndicators = DifficultyIndicators.fromJson(diffJson);
      }
    } catch (e) {
      logger.debug('Failed to parse difficultyIndicators: $e',
          tag: 'ExamFileService');
    }

    // Parse testableTopics
    final testableTopics = (json['testableTopics'] as List<dynamic>?)
        ?.map((e) => e.toString())
        .where((t) => t.trim().isNotEmpty)
        .toList();

    return ExamExtractionResult(
      isValid: true,
      examName: json['examName'] as String?,
      topics: topicsList,
      summary: json['summary'] as String?,
      keyConcepts: keyConcepts,
      topicTerminology: topicTerminology,
      difficultyIndicators: difficultyIndicators,
      testableTopics: testableTopics,
      studyContext: json['studyContext'] as String?,
    );
  }
}

/// Callback for reporting extraction progress.
typedef ExtractionProgressCallback = void Function(
    double progress, String step);

/// Service for handling exam file uploads and topic extraction.
class ExamFileService {
  final IGeminiDataSource _geminiDataSource;
  final IExamService _examService;
  final IPdfTextExtractorService _pdfExtractor;

  ExamFileService(
    IGeminiDataSource geminiDataSource, {
    required IExamService examService,
    required IPdfTextExtractorService pdfExtractor,
  })  : _geminiDataSource = geminiDataSource,
        _examService = examService,
        _pdfExtractor = pdfExtractor;

  /// Allowed file extensions for exam upload.
  static const List<String> allowedExtensions = [
    'pdf',
    'png',
    'jpg',
    'jpeg',
    'webp',
    'heic',
  ];

  /// Maximum file size in bytes.
  static const int maxFileSize = AppConstants.maxFileUploadSizeBytes;

  /// Maximum number of pages allowed in PDF uploads.
  static const int maxPdfPages = AppConstants.maxPdfPages;

  /// Pick an exam file from the device.
  /// Returns the selected file or null if cancelled.
  Future<File?> pickExamFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return null;
      }

      final file = result.files.first;
      if (file.path == null) {
        logger.warning('Selected file has no path', tag: 'ExamFileService');
        return null;
      }

      // Check file size
      final fileSize = file.size;
      if (fileSize > maxFileSize) {
        throw const ValidationException(
          'File is too large. Maximum size is 10 MB.',
          code: 'file_too_large',
        );
      }

      // Check PDF page count if it's a PDF
      final filePath = file.path!;
      final extension = filePath.toLowerCase().split('.').last;
      if (extension == 'pdf') {
        final pdfFile = File(filePath);
        final bytes = await pdfFile.readAsBytes();
        final info = _pdfExtractor.analyzeDocument(bytes);

        if (info.isEncrypted) {
          throw const ValidationException(
            'This PDF is password-protected and cannot be processed.',
            code: 'pdf_encrypted',
          );
        }

        if (info.pageCount > maxPdfPages) {
          throw ValidationException(
            'PDF has too many pages (${info.pageCount}). Maximum $maxPdfPages pages allowed.',
            code: 'too_many_pages',
          );
        }

        logger.info(
          'PDF validated: ${info.pageCount} page${info.pageCount == 1 ? '' : 's'}, '
          'textLayer=${info.hasTextLayer}, ~${info.estimatedTextLength} chars',
          tag: 'ExamFileService',
        );
      }

      return File(filePath);
    } catch (e, stackTrace) {
      logger.error(
        'Error picking file',
        tag: 'ExamFileService',
        error: e,
        stackTrace: stackTrace,
      );
      if (e is AppException) rethrow;
      throw StorageException('Failed to pick file',
          originalError: e, code: 'read_failed');
    }
  }

  /// Extract exam topics from a file.
  ///
  /// Smart routing:
  /// - **Images**: vision API (unchanged)
  /// - **PDFs with text layer**: extract text locally, send text to Gemini
  ///   (cheaper, faster, handles larger docs)
  /// - **Scanned PDFs** (no text, <15MB): vision API fallback
  /// - **Scanned PDFs** (no text, >15MB): error with camera suggestion
  ///
  /// Large text-based PDFs are chunked and results are merged.
  Future<ExamExtractionResult> extractTopicsFromFile(
    File file,
    String language, {
    ExtractionProgressCallback? onProgress,
  }) async {
    final extension = file.path.toLowerCase().split('.').last;

    if (extension == 'pdf') {
      return _extractFromPdf(file, language, onProgress: onProgress);
    }

    // Images: use vision path directly
    return _extractViaVision(file, language, onProgress: onProgress);
  }

  /// Extract from a PDF using text extraction or vision fallback.
  Future<ExamExtractionResult> _extractFromPdf(
    File file,
    String language, {
    ExtractionProgressCallback? onProgress,
  }) async {
    try {
      final bytes = await file.readAsBytes();
      final info = _pdfExtractor.analyzeDocument(bytes);

      if (info.isEncrypted) {
        return ExamExtractionResult.error('error_pdf_encrypted');
      }

      if (info.hasTextLayer) {
        // Text-based PDF: extract text locally, send text to Gemini
        onProgress?.call(0.1, 'extracting_text');
        final pageTexts = _pdfExtractor.extractTextByPage(bytes);

        final allText = pageTexts.join('\n');
        if (allText.trim().isEmpty) {
          // Fallback to vision if text extraction yielded nothing useful
          return _extractViaVision(file, language, onProgress: onProgress);
        }

        return _extractFromText(pageTexts, language, onProgress: onProgress);
      }

      // Scanned PDF (no text layer): check size for vision API limit
      final fileSize = bytes.length;
      if (fileSize > AppConstants.maxFileUploadSizeBytesForVision) {
        return ExamExtractionResult.error('error_scanned_pdf_too_large');
      }

      return _extractViaVision(file, language, onProgress: onProgress);
    } on FormatException catch (e) {
      logger.warning('Failed to parse PDF extraction response',
          tag: 'ExamFileService', error: e);
      return ExamExtractionResult.error(
        'Could not understand the exam content. Please try a clearer image.',
      );
    } catch (e, stackTrace) {
      logger.error('Error extracting from PDF',
          tag: 'ExamFileService', error: e, stackTrace: stackTrace);
      if (e is AppException) {
        return ExamExtractionResult.error(_cleanErrorMessage(e.toString()));
      }
      return ExamExtractionResult.error(_cleanErrorMessage(e.toString()));
    }
  }

  /// Extract topics from pre-extracted page texts, with chunking for large docs.
  Future<ExamExtractionResult> _extractFromText(
    List<String> pageTexts,
    String language, {
    ExtractionProgressCallback? onProgress,
  }) async {
    final chunks = DocumentChunker.chunkDocument(pageTexts);

    if (chunks.length == 1) {
      // Single chunk: simple path
      onProgress?.call(0.3, 'analyzing_content');
      final result = await _extractSingleTextChunk(chunks.first.text, language);
      onProgress?.call(1.0, 'done');
      return result;
    }

    // Multi-chunk: process sequentially, merge results
    logger.info(
      'Processing ${chunks.length} chunks for ${pageTexts.length}-page PDF',
      tag: 'ExamFileService',
    );

    final results = <ExamExtractionResult>[];
    for (final chunk in chunks) {
      final progress =
          0.3 + (0.6 * (chunk.chunkIndex + 1) / chunk.totalChunks);
      onProgress?.call(
        progress,
        'processing_chunk_${chunk.chunkIndex + 1}_${chunk.totalChunks}',
      );

      try {
        final result = await _extractSingleTextChunk(chunk.text, language);
        results.add(result);
      } catch (e) {
        logger.warning(
          'Chunk ${chunk.chunkIndex + 1}/${chunk.totalChunks} failed: $e',
          tag: 'ExamFileService',
        );
        // Continue with other chunks — partial results are better than nothing
      }
    }

    if (results.isEmpty) {
      return ExamExtractionResult.error(
          'Failed to extract content from any part of the document.');
    }

    onProgress?.call(0.95, 'merging_results');
    final merged = ExtractionResultMerger.merge(results);
    onProgress?.call(1.0, 'done');
    return merged;
  }

  /// Extract topics from a single text chunk.
  Future<ExamExtractionResult> _extractSingleTextChunk(
    String text,
    String language,
  ) async {
    final jsonResponse =
        await _geminiDataSource.extractExamTopicsFromText(text, language);

    final cleanedJson = _cleanJsonResponse(jsonResponse);
    final json = _decodeJsonResponse(cleanedJson);

    final result = ExamExtractionResult.fromJson(json);

    if (result.isValid && result.topics.isNotEmpty) {
      logger.info(
        'Extracted ${result.topics.length} topics from text chunk',
        tag: 'ExamFileService',
      );
    }

    return result;
  }

  /// Extract via Gemini vision API (for images and scanned PDFs).
  Future<ExamExtractionResult> _extractViaVision(
    File file,
    String language, {
    ExtractionProgressCallback? onProgress,
  }) async {
    try {
      onProgress?.call(0.3, 'analyzing_content');

      final jsonResponse =
          await _geminiDataSource.extractExamTopicsFromFile(file, language);

      final cleanedJson = _cleanJsonResponse(jsonResponse);
      final json = _decodeJsonResponse(cleanedJson);

      final result = ExamExtractionResult.fromJson(json);

      if (result.isValid && result.topics.isNotEmpty) {
        logger.info(
          'Successfully extracted ${result.topics.length} topics via vision',
          tag: 'ExamFileService',
        );
      }

      onProgress?.call(1.0, 'done');
      return result;
    } on FormatException catch (e) {
      logger.warning('Failed to parse extraction response',
          tag: 'ExamFileService', error: e);
      return ExamExtractionResult.error(
        'Could not understand the exam content. Please try a clearer image.',
      );
    } catch (e, stackTrace) {
      logger.error('Error extracting via vision',
          tag: 'ExamFileService', error: e, stackTrace: stackTrace);
      return ExamExtractionResult.error(_cleanErrorMessage(e.toString()));
    }
  }

  /// Clean JSON response from potential markdown code blocks.
  String _cleanJsonResponse(String response) {
    var cleaned = response.trim();

    // Remove markdown code block if present
    if (cleaned.startsWith('```json')) {
      cleaned = cleaned.substring(7);
    } else if (cleaned.startsWith('```')) {
      cleaned = cleaned.substring(3);
    }

    if (cleaned.endsWith('```')) {
      cleaned = cleaned.substring(0, cleaned.length - 3);
    }

    return cleaned.trim();
  }

  /// Decode JSON response, handling both Map and bare List formats.
  ///
  /// Gemini sometimes returns a bare JSON array of topics instead of the
  /// expected `{"isValidExam": true, "topics": [...]}` object wrapper.
  Map<String, dynamic> _decodeJsonResponse(String cleanedJson) {
    final decoded = jsonDecode(cleanedJson);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    if (decoded is List) {
      return {'isValidExam': true, 'topics': decoded};
    }
    throw FormatException(
        'Unexpected response format: ${decoded.runtimeType}');
  }

  /// Clean error messages by removing technical prefixes and stack traces.
  String _cleanErrorMessage(String error) {
    // Remove 'Exception: ' prefix
    var cleaned = error.replaceAll(RegExp(r'^Exception:\s*'), '');

    // Take only the first line (removes stack traces)
    final lines = cleaned.split('\n');
    if (lines.isNotEmpty) {
      cleaned = lines.first.trim();
    }

    return cleaned;
  }

  /// Create an exam from the extraction result.
  /// Returns the created exam or null if creation failed.
  Future<Exam?> createExamFromExtraction(
    ExamExtractionResult result, {
    DateTime? examDate,
  }) async {
    if (!result.isValid || result.topics.isEmpty) {
      return null;
    }

    final exam = Exam(
      id: Exam.generateId(),
      name: result.examName ?? 'Uploaded Exam',
      examDate: examDate,
      subtopics: result.topics,
      createdAt: DateTime.now(),
      keyConcepts: result.keyConcepts,
      topicTerminology: result.topicTerminology,
      difficultyIndicators: result.difficultyIndicators,
      documentContext: result.studyContext,
    );

    await _examService.createExam(exam);
    return exam;
  }

  /// Pick an image from the photo gallery.
  /// Returns the selected image file or null if cancelled.
  Future<File?> pickFromGallery() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
        maxWidth: 1536,
        maxHeight: 1536,
      );

      if (image == null) {
        return null;
      }

      final file = File(image.path);

      // Check file size
      final fileSize = await file.length();
      if (fileSize > maxFileSize) {
        throw const ValidationException(
          'Image is too large. Maximum size is 10 MB.',
          code: 'file_too_large',
        );
      }

      return file;
    } catch (e, stackTrace) {
      logger.error(
        'Error picking from gallery',
        tag: 'ExamFileService',
        error: e,
        stackTrace: stackTrace,
      );
      if (e is AppException) rethrow;
      throw StorageException('Failed to pick from gallery', originalError: e, code: 'read_failed');
    }
  }

  /// Take a photo of an exam using the camera.
  /// Returns the captured image file or null if cancelled.
  /// Optimized for complex math: 1536x1536 @ 75% quality balances clarity and cost.
  /// Cost: ~$0.000290/image (2.25x cheaper than original 2048x2048 @ 85%)
  Future<File?> takeExamPhoto() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 75, // Balanced quality for math symbols/formulas
        maxWidth:
            1536, // Optimal for complex content (subscripts, superscripts)
        maxHeight: 1536, // Still 44% cheaper than original 2048x2048
      );

      if (image == null) {
        return null;
      }

      final file = File(image.path);

      // Check file size
      final fileSize = await file.length();
      if (fileSize > maxFileSize) {
        throw const ValidationException(
          'Image is too large. Maximum size is 10 MB.',
          code: 'file_too_large',
        );
      }

      return file;
    } catch (e, stackTrace) {
      logger.error(
        'Error taking photo',
        tag: 'ExamFileService',
        error: e,
        stackTrace: stackTrace,
      );
      if (e is AppException) rethrow;
      throw StorageException('Failed to capture photo', originalError: e, code: 'read_failed');
    }
  }
}
