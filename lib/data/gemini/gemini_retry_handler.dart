part of 'gemini_data_source.dart';

/// Retry logic and error handling for Gemini API calls.
///
/// Provides exponential backoff with jitter, backup model fallback,
/// and error classification (retryable vs non-retryable).
mixin _GeminiRetryHandler on _GeminiDataSourceBase {
  /// Execute a request with exponential backoff retry for transient failures.
  ///
  /// If [fallbackRequest] is provided and the primary request fails with an
  /// overload/unavailable error after exhausting retries, the fallback
  /// (backup model) is attempted once before throwing.
  Future<String> _executeWithRetry(
    Future<String> Function() request,
    String operationName, {
    Future<String> Function()? fallbackRequest,
  }) async {
    int attempts = 0;
    Object? lastError;

    while (attempts <= AppConstants.maxRetries) {
      try {
        return await request();
      } catch (e, stackTrace) {
        lastError = e;
        attempts++;

        // Rate limit errors from _checkPreconditions are transient — retry with backoff
        if (e is GenerationException &&
            (e.code?.startsWith('error_rate_limit') == true ||
             e.code == 'error_too_many_concurrent')) {
          if (attempts > AppConstants.maxRetries) rethrow;
          final delayMs = 2000 * attempts + Random().nextInt(500);
          logger.info(
            'Rate limited, retry $attempts/${AppConstants.maxRetries} after ${delayMs}ms',
            tag: 'GeminiDataSource',
          );
          await Future.delayed(Duration(milliseconds: delayMs));
          continue;
        }

        // Safety filter has some non-determinism — retry once
        if (e is GenerationException && e.code == 'content_filtered') {
          if (attempts > 1) rethrow; // Only retry once for safety filter
          logger.info('Safety filter triggered, retrying once',
              tag: 'GeminiDataSource');
          await Future.delayed(const Duration(seconds: 1));
          continue;
        }

        // Primary model timeout — skip retries, go straight to backup
        if (e is NetworkException && e.code == 'timeout') {
          if (fallbackRequest != null) {
            logger.info(
              'Primary model timed out for $operationName, falling back to ${AppConstants.geminiBackupModel}',
              tag: 'GeminiDataSource',
            );
            try {
              return await fallbackRequest();
            } catch (fallbackError, fallbackStack) {
              logger.error(
                'Backup model also failed for $operationName',
                tag: 'GeminiDataSource',
                error: fallbackError,
                stackTrace: fallbackStack,
              );
              throw _toAppException(fallbackError);
            }
          }
          rethrow;
        }

        // Other AppException subtypes — pass through directly
        if (e is AppException) {
          rethrow;
        }

        if (!_isRetryableError(e)) {
          // Non-retryable error - fail immediately with user-friendly message
          logger.error(
            'Non-retryable error in $operationName',
            tag: 'GeminiDataSource',
            error: e,
            stackTrace: stackTrace,
          );
          throw _toAppException(e);
        }

        if (attempts > AppConstants.maxRetries) {
          // Primary model exhausted — try backup model on overload errors
          if (fallbackRequest != null && _isOverloadError(e)) {
            logger.info(
              'Primary model overloaded for $operationName, falling back to ${AppConstants.geminiBackupModel}',
              tag: 'GeminiDataSource',
            );
            try {
              return await fallbackRequest();
            } catch (fallbackError, fallbackStack) {
              logger.error(
                'Backup model also failed for $operationName',
                tag: 'GeminiDataSource',
                error: fallbackError,
                stackTrace: fallbackStack,
              );
              throw _toAppException(fallbackError);
            }
          }

          logger.error(
            'Max retries (${AppConstants.maxRetries}) reached for $operationName',
            tag: 'GeminiDataSource',
            error: e,
            stackTrace: stackTrace,
          );
          throw _toAppException(e);
        }

        // Exponential backoff with jitter; longer delays for quota errors
        final errorString = e.toString().toLowerCase();
        final isQuotaError = errorString.contains('429') ||
            errorString.contains('resource exhausted');
        final baseDelayMs = isQuotaError
            ? 5000 * attempts // 5s, 10s for quota errors
            : pow(2, attempts - 1) * 1000; // 1s, 2s for transient errors
        final jitter = Random().nextInt(500);
        final totalDelayMs = baseDelayMs.toInt() + jitter;
        logger.info(
          'Retry $attempts/${AppConstants.maxRetries} for $operationName after ${totalDelayMs}ms${isQuotaError ? ' (quota)' : ''}',
          tag: 'GeminiDataSource',
        );
        await Future.delayed(Duration(milliseconds: totalDelayMs));
      }
    }

    throw _toAppException(lastError ?? 'Unknown error');
  }

  /// Check if an error is transient and worth retrying.
  /// Includes 429/quota errors — they're often transient on Gemini API.
  bool _isRetryableError(Object error) {
    final errorString = error.toString().toLowerCase();

    return errorString.contains('429') ||
        errorString.contains('resource exhausted') ||
        errorString.contains('quota') ||
        errorString.contains('timeout') ||
        errorString.contains('503') ||
        errorString.contains('temporary') ||
        errorString.contains('unavailable') ||
        errorString.contains('overloaded') ||
        errorString.contains('preempted') ||
        errorString.contains('socket') ||
        errorString.contains('connection') ||
        errorString.contains('too many attempts');
  }

  /// Check if the error indicates model overload or slow response — triggers backup model fallback.
  bool _isOverloadError(Object error) {
    if (error is NetworkException && error.code == 'timeout') return true;
    final errorString = error.toString().toLowerCase();
    return errorString.contains('overloaded') ||
        errorString.contains('preempted') ||
        errorString.contains('503') ||
        errorString.contains('unavailable') ||
        errorString.contains('resource exhausted');
  }

  /// Convert a raw error into a typed [AppException].
  AppException _toAppException(Object error) {
    final errorString = error.toString().toLowerCase();

    if (errorString.contains('quota') || errorString.contains('429')) {
      return QuotaExceededException.apiCalls();
    }
    if (errorString.contains('network') ||
        errorString.contains('socket') ||
        errorString.contains('connection')) {
      return NetworkException('Network error', originalError: error, code: 'network');
    }
    if (errorString.contains('timeout')) {
      return NetworkException.timeout();
    }
    if (errorString.contains('safety') || errorString.contains('blocked')) {
      return GenerationException.contentFiltered();
    }
    if (errorString.contains('503') || errorString.contains('unavailable')) {
      return NetworkException.serverError(503);
    }
    if (errorString.contains('too many attempts') ||
        errorString.contains('app_check')) {
      return const NetworkException('Service temporarily unavailable. Please try again in a moment.',
          code: 'server_error');
    }
    return GenerationException(
      error.toString().replaceAll(RegExp(r'Exception: '), ''),
      originalError: error,
      code: 'unknown',
    );
  }

  /// Validate response and provide detailed error messages for failures.
  void _validateResponse(GenerateContentResponse response, String operation) {
    // Check if response has no candidates (completely blocked)
    if (response.candidates.isEmpty) {
      logger.warning('No candidates returned for $operation',
          tag: 'GeminiDataSource');
      throw GenerationException.invalidResponse();
    }

    // Check finish reason for the first candidate
    final candidate = response.candidates.first;
    final finishReason = candidate.finishReason;

    if (finishReason == FinishReason.safety) {
      logger.warning('Content blocked by safety filter for $operation',
          tag: 'GeminiDataSource');
      throw GenerationException.contentFiltered();
    }

    if (finishReason == FinishReason.recitation) {
      logger.warning('Content blocked due to recitation for $operation',
          tag: 'GeminiDataSource');
      throw const GenerationException('Content blocked due to recitation', code: 'recitation');
    }

    if (finishReason == FinishReason.maxTokens) {
      logger.warning(
        'Response truncated due to maxTokens for $operation — will attempt partial parse',
        tag: 'GeminiDataSource',
      );
      // Don't throw — let downstream parsing salvage complete questions
      // from the truncated JSON array. Per-question parsing isolates failures.
    }

    // Check for null or empty text
    if (response.text == null || response.text!.trim().isEmpty) {
      logger.warning(
          'API returned null text for $operation (reason: $finishReason)',
          tag: 'GeminiDataSource');
      throw const GenerationException('Empty response from AI', code: 'empty_response');
    }
  }
}
