import 'app_exceptions.dart';

/// Maps [AppException] subtypes to localization keys.
///
/// Usage:
/// ```dart
/// final key = FailureMessages.localizationKey(exception);
/// final message = Translations.get(key, language);
/// ```
class FailureMessages {
  FailureMessages._();

  /// Returns the l10n key for the given [AppException].
  static String localizationKey(AppException exception) {
    return switch (exception) {
      NetworkException(code: 'no_connection') => 'error_no_internet',
      NetworkException(code: 'timeout') => 'error_timeout',
      NetworkException(code: 'server_error') => 'error_service_unavailable',
      NetworkException() => 'error_network',
      StorageException(code: 'storage_full') => 'error_quota_exceeded',
      StorageException() => 'error_unknown',
      QuotaExceededException(quotaType: QuotaType.questions) =>
        'error_max_questions',
      QuotaExceededException(quotaType: QuotaType.apiCalls) =>
        'error_quota_exceeded',
      QuotaExceededException() => 'error_session_limit',
      ValidationException(code: 'required') => 'error_exam_name_required',
      ValidationException(code: 'pdf_encrypted') => 'error_pdf_encrypted',
      ValidationException(code: 'file_too_large') => 'error_file_too_large',
      ValidationException(code: 'too_many_pages') => 'error_too_many_pages',
      ValidationException() => 'error_invalid_format',
      AuthException(code: 'not_authenticated') => 'error_auth_failed',
      AuthException() => 'auth_error_generic',
      ParseException() => 'error_invalid_format',
      SubscriptionException(code: 'cancelled') => 'error_unknown',
      SubscriptionException() => 'auth_error_generic',
      GenerationException(code: 'content_blocked') => 'error_content_blocked',
      GenerationException(code: 'content_filtered') => 'error_safety_filter',
      GenerationException(code: 'recitation') => 'error_recitation',
      GenerationException(code: 'empty_response') => 'error_empty_response',
      GenerationException(code: 'invalid_response') =>
        'error_invalid_structure',
      // Rate limiter codes pass through directly (e.g. 'error_rate_limit_wait')
      GenerationException(:final code) when code?.startsWith('error_') ?? false => code!,
      GenerationException() => 'error_ai_no_content',
    };
  }
}
