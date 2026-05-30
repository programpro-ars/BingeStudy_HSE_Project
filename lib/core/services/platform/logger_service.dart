import 'dart:developer' as developer;

/// Log levels for categorizing log messages.
enum LogLevel {
  debug,
  info,
  warning,
  error,
}

/// Abstract interface for [LoggerService].
abstract class ILoggerService {
  void setMinLogLevel(LogLevel level);
  void debug(String message,
      {String? tag, Object? error, StackTrace? stackTrace});
  void info(String message,
      {String? tag, Object? error, StackTrace? stackTrace});
  void warning(String message,
      {String? tag, Object? error, StackTrace? stackTrace});
  void error(String message,
      {String? tag, Object? error, StackTrace? stackTrace});
}

/// Centralized logging service for production-ready code.
/// Provides consistent logging across the application with proper formatting.
class LoggerService implements ILoggerService {
  static LoggerService? _instance;

  LoggerService();

  /// Non-deprecated internal accessor for the global [logger] getter and
  /// other cross-cutting code that can't use Riverpod providers.
  static LoggerService get shared {
    _instance ??= LoggerService();
    return _instance!;
  }

  /// Minimum log level to display (can be adjusted for production)
  LogLevel _minLogLevel = LogLevel.debug;

  /// Set the minimum log level
  @override
  void setMinLogLevel(LogLevel level) {
    _minLogLevel = level;
  }

  /// Log a debug message
  @override
  void debug(String message,
      {String? tag, Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.debug, message,
        tag: tag, error: error, stackTrace: stackTrace);
  }

  /// Log an info message
  @override
  void info(String message,
      {String? tag, Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.info, message,
        tag: tag, error: error, stackTrace: stackTrace);
  }

  /// Log a warning message
  @override
  void warning(String message,
      {String? tag, Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.warning, message,
        tag: tag, error: error, stackTrace: stackTrace);
  }

  /// Log an error message
  @override
  void error(String message,
      {String? tag, Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.error, message,
        tag: tag, error: error, stackTrace: stackTrace);
  }

  void _log(
    LogLevel level,
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (level.index < _minLogLevel.index) return;

    final levelPrefix = _getLevelPrefix(level);
    final tagPrefix = tag != null ? '[$tag] ' : '';
    final fullMessage = '$levelPrefix $tagPrefix$message';

    // Use developer.log for structured logging
    developer.log(
      fullMessage,
      name: tag ?? 'BingeStudy',
      error: error,
      stackTrace: stackTrace,
      level: _getDeveloperLogLevel(level),
    );
  }

  String _getLevelPrefix(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return '[DEBUG]';
      case LogLevel.info:
        return '[INFO]';
      case LogLevel.warning:
        return '[WARN]';
      case LogLevel.error:
        return '[ERROR]';
    }
  }

  int _getDeveloperLogLevel(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return 500;
      case LogLevel.info:
        return 800;
      case LogLevel.warning:
        return 900;
      case LogLevel.error:
        return 1000;
    }
  }
}

/// Global logger instance for convenient access.
///
/// Uses [LoggerService.shared] rather than the deprecated `.instance` getter.
/// Services that receive dependencies via constructor injection should prefer
/// the [loggerServiceProvider] Riverpod provider instead.
LoggerService get logger => LoggerService.shared;
