sealed class AppException implements Exception {
  final String message;
  final Object? originalError;
  final String? code;

  const AppException(
    this.message, {
    this.originalError,
    this.code,
  });

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  final int? statusCode;

  const NetworkException(
    super.message, {
    this.statusCode,
    super.originalError,
    super.code,
  });

  factory NetworkException.noConnection() => const NetworkException(
        'No internet connection',
        code: 'no_connection',
      );

  factory NetworkException.timeout() => const NetworkException(
        'Request timed out',
        code: 'timeout',
      );

  factory NetworkException.serverError([int? statusCode]) => NetworkException(
        'Server error${statusCode != null ? ' ($statusCode)' : ''}',
        statusCode: statusCode,
        code: 'server_error',
      );
}

class StorageException extends AppException {
  const StorageException(
    super.message, {
    super.originalError,
    super.code,
  });

  factory StorageException.readFailed(String? path) => StorageException(
        'Failed to read from storage${path != null ? ': $path' : ''}',
        code: 'read_failed',
      );

  factory StorageException.writeFailed(String? path) => StorageException(
        'Failed to write to storage${path != null ? ': $path' : ''}',
        code: 'write_failed',
      );

  factory StorageException.storageFull() => const StorageException(
        'Storage is full',
        code: 'storage_full',
      );

  factory StorageException.notFound(String path) => StorageException(
        'File not found: $path',
        code: 'not_found',
      );
}

class QuotaExceededException extends AppException {
  final QuotaType quotaType;
  final Duration? resetIn;

  const QuotaExceededException(
    super.message, {
    required this.quotaType,
    this.resetIn,
    super.code,
  });

  factory QuotaExceededException.questions({Duration? resetIn}) =>
      QuotaExceededException(
        'Daily question limit reached',
        quotaType: QuotaType.questions,
        resetIn: resetIn,
        code: 'questions_quota',
      );

  factory QuotaExceededException.solutions({Duration? resetIn}) =>
      QuotaExceededException(
        'Daily solution limit reached',
        quotaType: QuotaType.solutions,
        resetIn: resetIn,
        code: 'solutions_quota',
      );

  factory QuotaExceededException.apiCalls({Duration? resetIn}) =>
      QuotaExceededException(
        'API rate limit reached',
        quotaType: QuotaType.apiCalls,
        resetIn: resetIn,
        code: 'api_quota',
      );
}

enum QuotaType {
  questions,
  solutions,
  apiCalls,
  storage,
}

class ValidationException extends AppException {
  final String? field;

  const ValidationException(
    super.message, {
    this.field,
    super.code,
  });

  factory ValidationException.required(String field) => ValidationException(
        '$field is required',
        field: field,
        code: 'required',
      );

  factory ValidationException.invalidFormat(String field, [String? expected]) =>
      ValidationException(
        'Invalid $field format${expected != null ? '. Expected: $expected' : ''}',
        field: field,
        code: 'invalid_format',
      );

  factory ValidationException.outOfRange(
    String field, {
    num? min,
    num? max,
  }) {
    String msg = '$field is out of range';
    if (min != null && max != null) {
      msg = '$field must be between $min and $max';
    } else if (min != null) {
      msg = '$field must be at least $min';
    } else if (max != null) {
      msg = '$field must be at most $max';
    }
    return ValidationException(msg, field: field, code: 'out_of_range');
  }
}

class AuthException extends AppException {
  const AuthException(
    super.message, {
    super.originalError,
    super.code,
  });

  factory AuthException.notAuthenticated() => const AuthException(
        'Not authenticated',
        code: 'not_authenticated',
      );

  factory AuthException.forbidden() => const AuthException(
        'Permission denied',
        code: 'forbidden',
      );

  factory AuthException.sessionExpired() => const AuthException(
        'Session expired',
        code: 'session_expired',
      );

  factory AuthException.emailAlreadyInUse({Object? originalError}) =>
      AuthException(
        'An account with this email already exists',
        originalError: originalError,
        code: 'email-already-in-use',
      );

  factory AuthException.invalidCredential({Object? originalError}) =>
      AuthException(
        'Invalid email or password',
        originalError: originalError,
        code: 'invalid-credential',
      );

  factory AuthException.accountDeleted({Object? originalError}) =>
      AuthException(
        'This account has been deleted',
        originalError: originalError,
        code: 'account-deleted',
      );

  factory AuthException.linkFailed({Object? originalError}) => AuthException(
        'Failed to link account',
        originalError: originalError,
        code: 'link-failed',
      );
}

class ParseException extends AppException {
  final String? targetType;

  const ParseException(
    super.message, {
    this.targetType,
    super.originalError,
    super.code,
  });

  factory ParseException.json([Object? error]) => ParseException(
        'Failed to parse JSON',
        targetType: 'JSON',
        originalError: error,
        code: 'json_parse',
      );

  factory ParseException.date(String value) => ParseException(
        'Invalid date format: $value',
        targetType: 'DateTime',
        code: 'date_parse',
      );

  factory ParseException.unexpectedStructure([String? details]) =>
      ParseException(
        'Unexpected data structure${details != null ? ': $details' : ''}',
        code: 'unexpected_structure',
      );
}

class SubscriptionException extends AppException {
  const SubscriptionException(
    super.message, {
    super.originalError,
    super.code,
  });

  factory SubscriptionException.purchaseFailed([String? reason]) =>
      SubscriptionException(
        'Purchase failed${reason != null ? ': $reason' : ''}',
        code: 'purchase_failed',
      );

  factory SubscriptionException.cancelled() => const SubscriptionException(
        'Purchase was cancelled',
        code: 'cancelled',
      );

  factory SubscriptionException.restoreFailed() => const SubscriptionException(
        'Failed to restore purchases',
        code: 'restore_failed',
      );

  factory SubscriptionException.premiumRequired() =>
      const SubscriptionException(
        'Premium subscription required',
        code: 'premium_required',
      );
}

class GenerationException extends AppException {
  const GenerationException(
    super.message, {
    super.originalError,
    super.code,
  });

  factory GenerationException.questionsFailed([String? topic]) =>
      GenerationException(
        'Failed to generate questions${topic != null ? ' for $topic' : ''}',
        code: 'questions_failed',
      );

  factory GenerationException.solutionFailed() => const GenerationException(
        'Failed to generate solution',
        code: 'solution_failed',
      );

  factory GenerationException.invalidResponse() => const GenerationException(
        'Invalid response from AI service',
        code: 'invalid_response',
      );

  factory GenerationException.contentFiltered() => const GenerationException(
        'Content was filtered',
        code: 'content_filtered',
      );

  /// App-level filter (harmful topics), distinct from Gemini safety filter.
  factory GenerationException.contentBlocked() => const GenerationException(
        'Content not available',
        code: 'content_blocked',
      );
}
