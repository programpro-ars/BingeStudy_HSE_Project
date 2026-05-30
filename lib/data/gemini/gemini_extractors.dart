part of 'gemini_data_source.dart';

/// Exam topic extraction methods for Gemini API.
///
/// Handles extraction from images, PDFs, and pre-extracted text,
/// with token usage logging and cost tracking.
mixin _GeminiExtractors on _GeminiDataSourceBase, _GeminiRetryHandler {
  /// Extract topics from an exam image or PDF using Gemini's vision capabilities.
  /// Returns a JSON string with extracted exam information.
  Future<String> extractExamTopics(
      Uint8List fileBytes, String mimeType, String language) async {
    return _executeWithRetry(
      () => _extractExamTopicsInternal(fileBytes, mimeType, language),
      'exam topic extraction',
      fallbackRequest: () => _extractExamTopicsInternal(fileBytes, mimeType, language, useBackup: true),
    ).timeout(
      AppConstants.totalApiTimeout,
      onTimeout: () => throw NetworkException.timeout(),
    );
  }

  Future<String> _extractExamTopicsInternal(
      Uint8List fileBytes, String mimeType, String language, {bool useBackup = false}) async {
    await _checkPreconditions('exam extraction');
    try {
      final model = useBackup ? _backupModel : _model;
      logger.debug('Extracting exam topics from file${useBackup ? ' (backup model)' : ''}', tag: 'GeminiDataSource');

      // Convert language code to full name for better AI understanding
      final languageName = AppLanguage.fromCode(language).englishName;

      final prompt = Prompts.examTopicExtraction(languageName);

      final content = [
        Content.multi([
          DataPart(mimeType, fileBytes),
          TextPart(prompt),
        ])
      ];

      // Override model-level config to bypass question schema
      final response = await model.generateContent(
        content,
        generationConfig: _GeminiDataSourceBase._jsonOnlyConfig,
      ).timeout(
        AppConstants.singleRequestTimeout,
        onTimeout: () => throw NetworkException.timeout(),
      );
      _validateResponse(response, 'exam extraction');

      // Log token usage and cost for tracking
      if (response.usageMetadata != null) {
        final inputTokens = response.usageMetadata!.promptTokenCount ?? 0;
        final outputTokens = response.usageMetadata!.candidatesTokenCount ?? 0;
        final totalTokens = response.usageMetadata!.totalTokenCount ?? 0;

        // Calculate cost: $0.25 per 1M input, $1.50 per 1M output (Mar 2026)
        final inputCost = (inputTokens * 0.25) / 1000000;
        final outputCost = (outputTokens * 1.50) / 1000000;
        final totalCost = inputCost + outputCost;

        logger.info(
          'Extraction cost: \$${totalCost.toStringAsFixed(6)} '
          '(input: $inputTokens tokens/\$${inputCost.toStringAsFixed(6)}, '
          'output: $outputTokens tokens/\$${outputCost.toStringAsFixed(6)}, '
          'total: $totalTokens tokens)',
          tag: 'GeminiDataSource',
        );
      }

      final text = response.text ?? '';
      if (text.trim().isEmpty) {
        throw const GenerationException('Empty response from AI', code: 'empty_response');
      }
      logger.debug('Exam topics extracted successfully',
          tag: 'GeminiDataSource');
      return text;
    } finally {
    }
  }

  /// Extract exam topics from pre-extracted text (cheaper than vision).
  ///
  /// Used when a PDF has a text layer — sends text tokens instead of image
  /// tokens, which is ~10x cheaper for the same content.
  Future<String> extractExamTopicsFromText(
      String documentText, String language) async {
    return _executeWithRetry(
      () => _extractExamTopicsFromTextInternal(documentText, language),
      'text-based exam extraction',
      fallbackRequest: () => _extractExamTopicsFromTextInternal(documentText, language, useBackup: true),
    ).timeout(
      AppConstants.extractionTotalTimeout,
      onTimeout: () => throw NetworkException.timeout(),
    );
  }

  Future<String> _extractExamTopicsFromTextInternal(
      String documentText, String language, {bool useBackup = false}) async {
    await _checkPreconditions('text-based exam extraction');
    try {
      final model = useBackup ? _backupModel : _model;
      logger.debug('Extracting exam topics from text${useBackup ? ' (backup model)' : ''}', tag: 'GeminiDataSource');

      final languageName = AppLanguage.fromCode(language).englishName;
      final prompt =
          Prompts.examTopicExtractionFromText(languageName) + documentText;

      final content = [Content.text(prompt)];

      final response = await model
          .generateContent(
            content,
            generationConfig: _GeminiDataSourceBase._jsonOnlyConfig,
          )
          .timeout(
            AppConstants.singleRequestTimeout,
            onTimeout: () => throw NetworkException.timeout(),
          );
      _validateResponse(response, 'text-based exam extraction');

      if (response.usageMetadata != null) {
        final inputTokens = response.usageMetadata!.promptTokenCount ?? 0;
        final outputTokens = response.usageMetadata!.candidatesTokenCount ?? 0;
        final totalTokens = response.usageMetadata!.totalTokenCount ?? 0;

        final inputCost = (inputTokens * 0.25) / 1000000;
        final outputCost = (outputTokens * 1.50) / 1000000;
        final totalCost = inputCost + outputCost;

        logger.info(
          'Text extraction cost: \$${totalCost.toStringAsFixed(6)} '
          '(input: $inputTokens tokens/\$${inputCost.toStringAsFixed(6)}, '
          'output: $outputTokens tokens/\$${outputCost.toStringAsFixed(6)}, '
          'total: $totalTokens tokens)',
          tag: 'GeminiDataSource',
        );
      }

      final text = response.text ?? '';
      if (text.trim().isEmpty) {
        throw const GenerationException(
            'Empty response from AI', code: 'empty_response');
      }
      logger.debug('Exam topics extracted from text successfully',
          tag: 'GeminiDataSource');
      return text;
    } finally {
    }
  }

  /// Process a PDF file and extract exam topics.
  /// For PDFs, we read the file bytes directly.
  Future<String> extractExamTopicsFromFile(File file, String language) async {
    final bytes = await file.readAsBytes();
    final extension = file.path.toLowerCase().split('.').last;

    String mimeType;
    switch (extension) {
      case 'pdf':
        mimeType = 'application/pdf';
        break;
      case 'png':
        mimeType = 'image/png';
        break;
      case 'jpg':
      case 'jpeg':
        mimeType = 'image/jpeg';
        break;
      case 'webp':
        mimeType = 'image/webp';
        break;
      case 'heic':
        mimeType = 'image/heic';
        break;
      default:
        throw ValidationException.invalidFormat('file', 'pdf, png, jpg, webp, heic');
    }

    return extractExamTopics(bytes, mimeType, language);
  }
}
