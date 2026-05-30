import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';
import '../../utils/security_utils.dart';
import '../platform/logger_service.dart';

/// Persistent cache entry with timestamp for TTL expiration.
class CacheEntry {
  final String response;
  final DateTime timestamp;
  final String type; // 'study_session' or 'solution'

  CacheEntry({
    required this.response,
    required this.timestamp,
    required this.type,
  });

  bool isExpired(Duration ttl) => DateTime.now().difference(timestamp) > ttl;

  Map<String, dynamic> toJson() => {
        'response': response,
        'timestamp': timestamp.toIso8601String(),
        'type': type,
      };

  factory CacheEntry.fromJson(Map<String, dynamic> json) => CacheEntry(
        response: json['response'] as String? ?? '',
        timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ?? DateTime.now(),
        type: json['type'] as String? ?? 'study_session',
      );
}

/// Abstract interface for [GeminiCacheService].
abstract class IGeminiCacheService {
  Future<String?> getStudySession(String prompt);
  Future<void> setStudySession(String prompt, String response);
  Future<String?> getSolution(String question, String answer, String language);
  Future<void> setSolution(
      String question, String answer, String language, String response);
  Future<void> clearAll();
  Future<void> removeStudySession(String prompt);
  Future<Map<String, int>> getStats();

  // Lifecycle
  Future<void> init();
}

/// Persistent cache service for Gemini API responses.
/// Stores responses on disk to survive app restarts.
class GeminiCacheService implements IGeminiCacheService {
  static const String _cacheFileName = 'binge_study_gemini_cache.json';
  // Short TTL: exclusion lists change every batch so long TTLs only help
  // retry/reload scenarios while increasing stale content window.
  static const Duration _studySessionTTL = Duration(minutes: 30);
  static const Duration _solutionTTL = Duration(days: 30);
  static const int _maxStudySessionEntries =
      100; // Increased for semantic caching
  static const int _maxSolutionEntries = 500;

  GeminiCacheService();

  Map<String, CacheEntry> _cache = {};
  bool _initialized = false;
  Completer<void>? _saveLock;
  Completer<void>? _initCompleter;

  // Debounced save mechanism to prevent excessive disk writes during bursts
  // (e.g. offline preparation generating 15+ questions sequentially)
  Timer? _saveDebounceTimer;
  static const Duration _saveDebounceDelay = Duration(milliseconds: 500);

  /// Initialize the cache by loading from disk.
  @override
  Future<void> init() async {
    if (_initialized) return;

    final existing = _initCompleter;
    if (existing != null) {
      await existing.future;
      return;
    }
    final completer = Completer<void>();
    _initCompleter = completer;

    try {
      await _loadCache();
      _initialized = true;
      completer.complete();
      logger.info(
        'GeminiCacheService initialized with ${_cache.length} entries',
        tag: 'GeminiCache',
      );
    } catch (e, stackTrace) {
      logger.error(
        'Failed to initialize GeminiCacheService',
        tag: 'GeminiCache',
        error: e,
        stackTrace: stackTrace,
      );
      _cache = {};
      _initialized = true;
      completer.complete();
    }
  }

  Future<File> _getCacheFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_cacheFileName');
  }

  Future<void> _loadCache() async {
    final file = await _getCacheFile();
    if (!await file.exists()) {
      _cache = {};
      return;
    }

    try {
      final contents = await file.readAsString();
      final jsonMap = jsonDecode(contents) as Map<String, dynamic>;
      _cache = {};

      jsonMap.forEach((key, value) {
        try {
          final entry = CacheEntry.fromJson(value as Map<String, dynamic>);
          final ttl =
              entry.type == 'solution' ? _solutionTTL : _studySessionTTL;
          // Only load non-expired entries
          if (!entry.isExpired(ttl)) {
            _cache[key] = entry;
          }
        } catch (e) {
          logger.warning('Skipping invalid cache entry: $key',
              tag: 'GeminiCache');
        }
      });

      logger.debug('Loaded ${_cache.length} valid cache entries',
          tag: 'GeminiCache');
    } catch (e, stackTrace) {
      logger.warning(
        'Failed to load cache, starting fresh',
        tag: 'GeminiCache',
        error: e,
        stackTrace: stackTrace,
      );
      _cache = {};
    }
  }

  bool _pendingCacheSave = false;

  /// Schedule a debounced save. Multiple rapid calls are coalesced into one.
  void _scheduleSave() {
    _saveDebounceTimer?.cancel();
    _saveDebounceTimer = Timer(_saveDebounceDelay, _saveCache);
  }

  /// Flush pending writes and release resources.
  Future<void> dispose() async {
    _saveDebounceTimer?.cancel();
    _saveDebounceTimer = null;
    await _saveCache();
  }

  Future<void> _saveCache() async {
    // Coalesce concurrent saves: if a save is in progress, mark pending and wait
    final existingLock = _saveLock;
    if (existingLock != null && !existingLock.isCompleted) {
      _pendingCacheSave = true;
      await existingLock.future;
      if (_pendingCacheSave) {
        _pendingCacheSave = false;
        return _saveCache();
      }
      return;
    }

    // Acquire lock BEFORE any async operation
    final lock = Completer<void>();
    _saveLock = lock;
    _pendingCacheSave = false;

    try {
      final file = await _getCacheFile();
      final jsonMap = <String, dynamic>{};
      _cache.forEach((key, entry) {
        jsonMap[key] = entry.toJson();
      });
      await SecurityUtils.atomicWriteFile(file, jsonEncode(jsonMap));
    } catch (e, stackTrace) {
      logger.error(
        'Failed to save cache',
        tag: 'GeminiCache',
        error: e,
        stackTrace: stackTrace,
      );
    } finally {
      lock.complete();
      // Only clear if WE own the lock (another save might have started)
      if (_saveLock == lock) {
        _saveLock = null;
      }
    }
  }

  /// Strip the volatile TYPES line from prompts so that randomized type
  /// distribution jitter doesn't produce a different key every call.
  static final _typesLinePattern = RegExp(r'TYPES — exactly:.*?\.\n');

  /// Generate a cache key from prompt content.
  /// Strips the volatile TYPES distribution line before hashing so that
  /// the same topic/difficulty/language always maps to the same key
  /// regardless of per-call jitter in EngagementTypeSelector.
  String _generateKey(String content) {
    final stable = content.replaceAll(_typesLinePattern, '');
    return sha256.convert(utf8.encode(stable)).toString();
  }

  /// Get a cached study session response.
  @override
  Future<String?> getStudySession(String prompt) async {
    await init();
    final key = _generateKey(prompt);
    final entry = _cache[key];

    if (entry != null && entry.type == 'study_session') {
      if (!entry.isExpired(_studySessionTTL)) {
        logger.debug('Study session cache hit', tag: 'GeminiCache');
        return entry.response;
      } else {
        // Remove expired entry
        _cache.remove(key);
      }
    }

    return null;
  }

  /// Cache a study session response.
  @override
  Future<void> setStudySession(String prompt, String response) async {
    await init();
    final key = _generateKey(prompt);

    // Enforce max entries for study sessions
    _enforceMaxEntries('study_session', _maxStudySessionEntries);

    _cache[key] = CacheEntry(
      response: response,
      timestamp: DateTime.now(),
      type: 'study_session',
    );

    _scheduleSave();
  }

  /// Get a cached solution response.
  @override
  Future<String?> getSolution(String question, String answer, String language) async {
    await init();
    final key = _generateKey('solution:$question:$answer:$language');
    final entry = _cache[key];

    if (entry != null && entry.type == 'solution') {
      if (!entry.isExpired(_solutionTTL)) {
        logger.debug('Solution cache hit', tag: 'GeminiCache');
        return entry.response;
      } else {
        _cache.remove(key);
      }
    }

    return null;
  }

  /// Cache a solution response.
  @override
  Future<void> setSolution(
      String question, String answer, String language, String response) async {
    await init();
    final key = _generateKey('solution:$question:$answer:$language');

    // Enforce max entries for solutions
    _enforceMaxEntries('solution', _maxSolutionEntries);

    _cache[key] = CacheEntry(
      response: response,
      timestamp: DateTime.now(),
      type: 'solution',
    );

    _scheduleSave();
  }

  /// Enforce maximum entries by removing the single oldest entry via O(n) scan.
  void _enforceMaxEntries(String type, int maxEntries) {
    final typeCount = _cache.values.where((e) => e.type == type).length;
    if (typeCount < maxEntries) return;

    String? oldestKey;
    DateTime? oldestTime;
    for (final entry in _cache.entries) {
      if (entry.value.type != type) continue;
      if (oldestTime == null || entry.value.timestamp.isBefore(oldestTime)) {
        oldestKey = entry.key;
        oldestTime = entry.value.timestamp;
      }
    }
    if (oldestKey != null) _cache.remove(oldestKey);
  }

  /// Remove a specific study session cache entry (e.g. after parse failure).
  @override
  Future<void> removeStudySession(String prompt) async {
    await init();
    final key = _generateKey(prompt);
    if (_cache.remove(key) != null) {
      _scheduleSave();
      logger.info('Evicted bad study session cache entry', tag: 'GeminiCache');
    }
  }

  /// Clear all cached entries.
  @override
  Future<void> clearAll() async {
    _cache.clear();
    await _saveCache();
    logger.info('Cleared all Gemini cache entries', tag: 'GeminiCache');
  }

  /// Get cache statistics.
  @override
  Future<Map<String, int>> getStats() async {
    await init();
    int studySessions = 0;
    int solutions = 0;

    for (final entry in _cache.values) {
      if (entry.type == 'study_session') {
        studySessions++;
      } else if (entry.type == 'solution') {
        solutions++;
      }
    }

    return {
      'total': _cache.length,
      'study_sessions': studySessions,
      'solutions': solutions,
    };
  }
}
