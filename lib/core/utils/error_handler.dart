import '../services/platform/logger_service.dart';

/// Type alias for async operations.
typedef AsyncAction<T> = Future<T> Function();

/// Standardized error handling utilities.
///
/// Use these methods to ensure consistent error handling patterns across
/// the codebase. All errors are logged with proper context and stack traces.
class ErrorHandler {
  /// Execute an async action with standard error handling.
  ///
  /// Returns the result on success, or [fallback] on error.
  /// All errors are logged with the provided [tag].
  ///
  /// Example:
  /// ```dart
  /// final result = await ErrorHandler.tryAsync(
  ///   () => api.fetchData(),
  ///   tag: 'MyService',
  ///   operation: 'Fetching user data',
  ///   fallback: [],
  /// );
  /// ```
  static Future<T?> tryAsync<T>(
    AsyncAction<T> action, {
    required String tag,
    String? operation,
    T? fallback,
    bool logStackTrace = true,
  }) async {
    try {
      return await action();
    } catch (e, stackTrace) {
      logger.error(
        operation ?? 'Operation failed',
        tag: tag,
        error: e,
        stackTrace: logStackTrace ? stackTrace : null,
      );
      return fallback;
    }
  }

  /// Execute an async action with retry on failure.
  ///
  /// Retries up to [maxRetries] times with exponential backoff.
  /// Returns null if all retries fail.
  ///
  /// Example:
  /// ```dart
  /// final result = await ErrorHandler.tryWithRetry(
  ///   () => api.fetchWithRetry(),
  ///   tag: 'MyService',
  ///   maxRetries: 3,
  /// );
  /// ```
  static Future<T?> tryWithRetry<T>(
    AsyncAction<T> action, {
    required String tag,
    String? operation,
    int maxRetries = 2,
    Duration initialDelay = const Duration(milliseconds: 500),
  }) async {
    for (int attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        return await action();
      } catch (e, stackTrace) {
        if (attempt == maxRetries) {
          logger.error(
            '${operation ?? 'Operation'} failed after ${maxRetries + 1} attempts',
            tag: tag,
            error: e,
            stackTrace: stackTrace,
          );
          return null;
        }
        logger.warning(
          '${operation ?? 'Operation'} failed (attempt ${attempt + 1}/${maxRetries + 1}), retrying...',
          tag: tag,
          error: e,
        );
        // Exponential backoff
        await Future.delayed(initialDelay * (attempt + 1));
      }
    }
    return null;
  }

  /// Execute a sync action with standard error handling.
  ///
  /// Returns the result on success, or [fallback] on error.
  ///
  /// Example:
  /// ```dart
  /// final result = ErrorHandler.trySync(
  ///   () => parseJson(data),
  ///   tag: 'Parser',
  ///   fallback: {},
  /// );
  /// ```
  static T? trySync<T>(
    T Function() action, {
    required String tag,
    String? operation,
    T? fallback,
    bool logStackTrace = true,
  }) {
    try {
      return action();
    } catch (e, stackTrace) {
      logger.error(
        operation ?? 'Operation failed',
        tag: tag,
        error: e,
        stackTrace: logStackTrace ? stackTrace : null,
      );
      return fallback;
    }
  }

  /// Execute an action and log any warnings (non-fatal errors).
  ///
  /// Always returns the result of [action], or [fallback] on error.
  /// Errors are logged as warnings rather than errors.
  static Future<T?> tryWithWarning<T>(
    AsyncAction<T> action, {
    required String tag,
    String? operation,
    T? fallback,
  }) async {
    try {
      return await action();
    } catch (e, stackTrace) {
      logger.warning(
        operation ?? 'Operation had issues',
        tag: tag,
        error: e,
        stackTrace: stackTrace,
      );
      return fallback;
    }
  }
}
