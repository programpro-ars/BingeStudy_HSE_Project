import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/bridge_providers.dart';
import '../../../core/providers/usecase_providers.dart';
import '../../../core/services/exam/exam_facade.dart';
import '../../../core/services/exam/pdf_text_extractor_service.dart';
import '../../../core/utils/app_exceptions.dart';
import '../../../core/utils/failure_messages.dart';
import '../../../domain/entities/exam.dart';
import '../../../domain/repositories/gemini_repository.dart';
import 'from_file_state.dart';

/// Riverpod provider for [FromFileController].
///
/// Keyed by language code. Manages lifecycle (auto-dispose) and
/// injects all dependencies via Riverpod.
final fromFileControllerProvider =
    Provider.autoDispose.family<FromFileController, String>((ref, language) {
  final controller = FromFileController(
    geminiDataSource: ref.read(geminiDataSourceProvider),
    examService: ref.read(examServiceProvider),
    pdfTextExtractorService: ref.read(pdfTextExtractorServiceProvider),
    language: language,
  );
  ref.onDispose(controller.dispose);
  return controller;
});

/// Controller for the from-file dialog business logic.
///
/// Owns all state and delegates to [ExamFileService], [ISubscriptionFacade],
/// and [IDocumentUploadService]. The dialog widget listens via
/// [ChangeNotifier] and rebuilds accordingly.
class FromFileController extends ChangeNotifier {
  final IGeminiDataSource _geminiDataSource;
  final String language;
  late final ExamFileService _examFileService;

  FromFileDialogState _state = FromFileDialogState.initial;
  File? _selectedFile;
  ExamExtractionResult? _extractionResult;
  String? _errorMessage;
  bool _isFromCamera = false;
  bool _isFromGallery = false;

  // Progress tracking for extraction
  double _extractionProgress = 0.0;
  String _extractionStep = '';

  // Simulated progress — keeps the slider moving between real callbacks
  Timer? _progressTimer;
  double _progressCeiling = 0.28;

  FromFileDialogState get state => _state;
  File? get selectedFile => _selectedFile;
  ExamExtractionResult? get extractionResult => _extractionResult;
  String? get errorMessage => _errorMessage;
  bool get isFromCamera => _isFromCamera;
  bool get isFromGallery => _isFromGallery;

  /// Extraction progress from 0.0 to 1.0.
  double get extractionProgress => _extractionProgress;

  /// Current extraction step key (for translation lookup).
  String get extractionStep => _extractionStep;

  FromFileController({
    required IGeminiDataSource geminiDataSource,
    required IExamService examService,
    required IPdfTextExtractorService pdfTextExtractorService,
    required this.language,
  })  : _geminiDataSource = geminiDataSource {
    _examFileService = ExamFileService(
      _geminiDataSource,
      examService: examService,
      pdfExtractor: pdfTextExtractorService,
    );
  }

  void releaseUpload() {}
  Future<void> commitUpload() async {}

  /// Pick a file from the device. Updates [state] and [selectedFile].
  /// After a successful pick the extraction is started automatically.
  ///
  /// Upload quota reservation / release must be handled by the caller
  /// **before** invoking this method (because the premium-dialog UI lives in
  /// the widget layer).
  Future<void> pickFile() async {
    _state = FromFileDialogState.picking;
    _errorMessage = null;
    _isFromCamera = false;
    notifyListeners();

    try {
      final file = await _examFileService.pickExamFile();

      if (file == null) {
        // User cancelled
        releaseUpload();
        _state = FromFileDialogState.initial;
        notifyListeners();
        return;
      }

      _selectedFile = file;
      _state = FromFileDialogState.extracting;
      notifyListeners();

      await _extractTopics();
    } catch (e) {
      releaseUpload();
      _state = FromFileDialogState.error;
      _errorMessage = cleanErrorMessage(e);
      notifyListeners();
    }
  }

  /// Take a photo using the camera. Updates [state] and [selectedFile].
  /// After a successful capture the extraction is started automatically.
  ///
  /// Upload quota reservation / release must be handled by the caller
  /// **before** invoking this method.
  Future<void> takePhoto() async {
    _state = FromFileDialogState.picking;
    _errorMessage = null;
    _isFromCamera = true;
    notifyListeners();

    try {
      final file = await _examFileService.takeExamPhoto();

      if (file == null) {
        // User cancelled
        releaseUpload();
        _state = FromFileDialogState.initial;
        notifyListeners();
        return;
      }

      _selectedFile = file;
      _state = FromFileDialogState.extracting;
      notifyListeners();

      await _extractTopics();
    } catch (e) {
      releaseUpload();
      _state = FromFileDialogState.error;
      _errorMessage = cleanErrorMessage(e);
      notifyListeners();
    }
  }

  /// Pick an image from the photo gallery. Updates [state] and [selectedFile].
  /// After a successful pick the extraction is started automatically.
  ///
  /// Upload quota reservation / release must be handled by the caller
  /// **before** invoking this method.
  Future<void> pickFromGallery() async {
    _state = FromFileDialogState.picking;
    _errorMessage = null;
    _isFromCamera = false;
    _isFromGallery = true;
    notifyListeners();

    try {
      final file = await _examFileService.pickFromGallery();

      if (file == null) {
        // User cancelled
        releaseUpload();
        _state = FromFileDialogState.initial;
        _isFromGallery = false;
        notifyListeners();
        return;
      }

      _selectedFile = file;
      _state = FromFileDialogState.extracting;
      notifyListeners();

      await _extractTopics();
    } catch (e) {
      releaseUpload();
      _state = FromFileDialogState.error;
      _isFromGallery = false;
      _errorMessage = cleanErrorMessage(e);
      notifyListeners();
    }
  }

  void _onExtractionProgress(double progress, String step) {
    _extractionProgress = progress;
    _extractionStep = step;

    // Update ceiling based on next expected milestone
    if (step == 'done') {
      _stopProgressSimulation();
      _extractionProgress = 1.0;
    } else if (step == 'extracting_text') {
      _progressCeiling = 0.28;
    } else if (step == 'merging_results') {
      _progressCeiling = 0.99;
    } else if (step.startsWith('processing_chunk_')) {
      final parts = step.split('_');
      if (parts.length >= 4) {
        final current = int.tryParse(parts[2]) ?? 1;
        final total = int.tryParse(parts[3]) ?? 1;
        _progressCeiling = 0.3 + (0.6 * (current + 1) / total) - 0.01;
      }
    } else {
      // analyzing_content or unknown — ceiling before done
      _progressCeiling = 0.93;
    }

    _ensureProgressSimulationRunning();
    notifyListeners();
  }

  void _ensureProgressSimulationRunning() {
    if (_progressTimer != null) return;
    _progressTimer = Timer.periodic(
      const Duration(milliseconds: 100),
      (_) => _onSimulationTick(),
    );
  }

  void _stopProgressSimulation() {
    _progressTimer?.cancel();
    _progressTimer = null;
  }

  void _onSimulationTick() {
    if (_extractionProgress >= _progressCeiling - 0.005) return;
    final remaining = _progressCeiling - _extractionProgress;
    final increment = (remaining * 0.02).clamp(0.001, 0.02);
    _extractionProgress += increment;
    notifyListeners();
  }

  Future<void> _extractTopics() async {
    if (_selectedFile == null) return;

    _state = FromFileDialogState.extracting;
    _errorMessage = null;
    _extractionProgress = 0.0;
    _extractionStep = 'analyzing_content';
    _progressCeiling = 0.28;
    _ensureProgressSimulationRunning();
    notifyListeners();

    try {
      final result = await _examFileService.extractTopicsFromFile(
        _selectedFile!,
        language,
        onProgress: _onExtractionProgress,
      );

      _stopProgressSimulation();

      if (!result.isValid || result.topics.isEmpty) {
        releaseUpload();
        _state = FromFileDialogState.error;
        _errorMessage = result.errorMessage;
        notifyListeners();
        return;
      }

      // Commit the reserved credit for a successful extraction
      await commitUpload();
      _extractionResult = result;
      _state = FromFileDialogState.results;
      notifyListeners();
    } catch (e) {
      _stopProgressSimulation();
      releaseUpload();
      _state = FromFileDialogState.error;
      _errorMessage = cleanErrorMessage(e);
      notifyListeners();
    }
  }

  /// Create an [Exam] from the current extraction result.
  /// Returns the created exam, or `null` if creation failed.
  Future<Exam?> createExamFromExtraction() async {
    if (_extractionResult == null) return null;

    return _examFileService.createExamFromExtraction(_extractionResult!);
  }

  @override
  void dispose() {
    _stopProgressSimulation();
    super.dispose();
  }

  /// Extract a user-facing l10n key from an error.
  String cleanErrorMessage(Object error) {
    if (error is AppException) return FailureMessages.localizationKey(error);

    var cleaned = error.toString().replaceAll(RegExp(r'^Exception:\s*'), '');
    final lines = cleaned.split('\n');
    if (lines.isNotEmpty) {
      cleaned = lines.first.trim();
    }

    return cleaned;
  }
}
