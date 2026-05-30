import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../core/services/platform/logger_service.dart';
import '../../core/utils/security_utils.dart';

/// Generic persistent JSON storage with optional HMAC integrity wrapping,
/// atomic writes, and save coalescing.
///
/// Subclasses override [fromJson] and [toJson] to define their data shape.
/// The storage handles all file I/O, error recovery, and concurrency control.
abstract class LocalJsonStorage<T> {
  final String fileName;
  final bool useIntegrity;

  /// Called after every successful save — used for cloud sync triggers.
  void Function()? onDataChanged;

  LocalJsonStorage({
    required this.fileName,
    this.useIntegrity = false,
  });

  /// Deserialize from decoded JSON map. Return `null` to use defaults.
  T? fromJson(Map<String, dynamic> json);

  /// Serialize to JSON map.
  Map<String, dynamic> toJson(T data);

  /// Default value when file is missing, empty, or corrupt.
  T get defaultValue;

  // ── File operations ───────────────────────────────────────────

  Future<File> _getFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$fileName');
  }

  /// Load data from disk. Returns [defaultValue] on any failure.
  Future<T> load() async {
    try {
      final file = await _getFile();
      final String? contents;

      // Always use safeReadFile to benefit from .bak backup fallback
      // on corruption (e.g., crash during atomic write).
      contents = await SecurityUtils.safeReadFile(file);

      if (contents == null || contents.isEmpty) return defaultValue;

      final rawDecoded = jsonDecode(contents);
      if (rawDecoded is! Map<String, dynamic>) return defaultValue;
      final decoded = rawDecoded;

      if (useIntegrity) {
        final verified = SecurityUtils.unwrapAndVerify(decoded);
        if (verified == null) {
          logger.warning(
            'Integrity check failed for $fileName — using defaults',
            tag: 'LocalJsonStorage',
          );
          return defaultValue;
        }
        return fromJson(verified) ?? defaultValue;
      }

      return fromJson(decoded) ?? defaultValue;
    } catch (e, stackTrace) {
      logger.warning(
        'Failed to load $fileName',
        tag: 'LocalJsonStorage',
        error: e,
        stackTrace: stackTrace,
      );
      return defaultValue;
    }
  }

  // ── Save with coalescing mutex ────────────────────────────────

  Completer<void>? _saveCompleter;
  T? _nextData;
  bool _hasNextData = false;

  /// Save data to disk with coalescing mutex.
  ///
  /// When multiple saves overlap, only the latest data is persisted.
  /// The first waiter to resume after the in-progress save completes
  /// takes ownership of the retry; subsequent waiters return immediately.
  Future<void> save(T data) async {
    if (_saveCompleter != null && !_saveCompleter!.isCompleted) {
      // A save is in progress — queue this data (overwrites any previous)
      _nextData = data;
      _hasNextData = true;
      try {
        await _saveCompleter!.future;
      } catch (_) {
        // Previous save failed — we'll retry below with queued data
      }
      // First waiter to resume takes ownership of the retry
      if (_hasNextData) {
        final toSave = _nextData as T;
        _nextData = null;
        _hasNextData = false;
        return save(toSave);
      }
      return; // Another waiter already took ownership
    }

    _saveCompleter = Completer<void>();
    _nextData = null;
    _hasNextData = false;

    try {
      final file = await _getFile();
      final map = toJson(data);
      final jsonData = useIntegrity
          ? jsonEncode(SecurityUtils.wrapWithIntegrity(map))
          : jsonEncode(map);
      await SecurityUtils.atomicWriteFile(file, jsonData);
      _saveCompleter!.complete();
      onDataChanged?.call();
    } catch (e, stackTrace) {
      logger.error(
        'Failed to save $fileName',
        tag: 'LocalJsonStorage',
        error: e,
        stackTrace: stackTrace,
      );
      // Complete normally so queued waiters can retry with their data
      _saveCompleter!.complete();
    } finally {
      _saveCompleter = null;
    }
  }

  /// Delete the storage file.
  ///
  /// Waits for any in-progress save to complete before deleting,
  /// preventing races between concurrent save and delete operations.
  Future<void> delete() async {
    // Wait for any in-progress save to finish
    if (_saveCompleter != null && !_saveCompleter!.isCompleted) {
      try {
        await _saveCompleter!.future;
      } catch (_) {
        // Save failed — proceed with delete anyway
      }
    }

    try {
      final file = await _getFile();
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      logger.warning(
        'Failed to delete $fileName',
        tag: 'LocalJsonStorage',
        error: e,
      );
    }
  }
}
