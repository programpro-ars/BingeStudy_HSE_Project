import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart';

import '../../../domain/entities/roadmap.dart';
import '../platform/logger_service.dart';

/// Parse a single roadmap JSON string in a background isolate.
/// Must be a top-level function for compute() to work.
Roadmap _parseRoadmapInIsolate(Map<String, dynamic> args) {
  final jsonStr = args['jsonStr'] as String;
  final language = args['language'] as String;
  final json = jsonDecode(jsonStr) as Map<String, dynamic>;
  return Roadmap.fromJson(json, language);
}

/// Pre-computed searchable data to avoid repeated toLowerCase() calls
class _SearchableRoadmap {
  final Roadmap roadmap;
  final String lowerName;
  final String lowerDescription;
  final String lowerCategory;
  final List<String> lowerTags;

  _SearchableRoadmap(this.roadmap)
      : lowerName = roadmap.name.toLowerCase(),
        lowerDescription = roadmap.description.toLowerCase(),
        lowerCategory = roadmap.category.toLowerCase(),
        lowerTags = roadmap.tags.map((t) => t.toLowerCase()).toList();

  bool matches(String lowerQuery) {
    return lowerName.contains(lowerQuery) ||
        lowerDescription.contains(lowerQuery) ||
        lowerCategory.contains(lowerQuery) ||
        lowerTags.any((t) => t.contains(lowerQuery));
  }
}

abstract class IRoadmapService {
  bool get isInitialized;
  Future<void> get ready;
  String get currentLanguage;
  Future<void> setLanguage(String languageCode);
  List<Roadmap> getAllRoadmaps();
  Roadmap? getRoadmapById(String id);
  List<Roadmap> search(String query);
  List<Roadmap> filter({String? category, String? query});
  Future<Roadmap?> loadRoadmap(String id);
  Future<void> reload();

  // Lifecycle
  Future<void> init({String language = 'en'});
}

/// Unified service for loading and managing roadmaps with embedded translations.
///
/// Init loads only the lightweight manifest (metadata for cards).
/// Full roadmap JSON (sections, subtopics, keyConcepts) is loaded lazily
/// on demand via [loadRoadmap], keeping startup fast.
class RoadmapService implements IRoadmapService {
  static const String _manifestPath = 'assets/roadmaps/manifest.json';
  static const String _roadmapsBasePath = 'assets/roadmaps/roadmaps';

  RoadmapService();

  bool _initialized = false;
  String _currentLanguage = 'en';
  int _languageVersion = 0;

  // Lightweight roadmaps from manifest (no sections loaded)
  List<Roadmap> _roadmaps = [];
  final Map<String, Roadmap> _roadmapIndex = {};

  // Category index for filtering
  final Map<String, List<Roadmap>> _categoryIndex = {};

  // Search index
  final Map<String, _SearchableRoadmap> _searchIndex = {};

  // Raw manifest entries for re-parsing on language change
  List<Map<String, dynamic>> _manifestEntriesJson = [];

  // In-flight loadRoadmap futures — deduplicates concurrent compute() calls
  final Map<String, Future<Roadmap?>> _loadingFutures = {};

  final Completer<void> _readyCompleter = Completer<void>();

  @override
  bool get isInitialized => _initialized;
  @override
  Future<void> get ready => _readyCompleter.future;
  @override
  String get currentLanguage => _currentLanguage;
  /// Initialize the service by loading only the manifest (fast).
  /// Full roadmap data is loaded lazily via [loadRoadmap].
  @override
  Future<void> init({String language = 'en'}) async {
    if (_initialized) return;

    _currentLanguage = language;
    try {
      await _loadManifest();
    } catch (e, stackTrace) {
      if (!_readyCompleter.isCompleted) {
        _readyCompleter.completeError(e, stackTrace);
      }
      rethrow;
    }
    _initialized = true;
    if (!_readyCompleter.isCompleted) _readyCompleter.complete();

    logger.info(
      'RoadmapService initialized with ${_roadmaps.length} roadmaps (manifest only)',
      tag: 'RoadmapService',
    );
  }

  /// Change the current language and re-parse manifest with new translations.
  /// Clears any cached full roadmaps (they'll be reloaded with new language on demand).
  @override
  Future<void> setLanguage(String languageCode) async {
    if (_currentLanguage == languageCode) return;
    _currentLanguage = languageCode;
    _languageVersion++;
    _loadingFutures.clear();
    _rebuildFromManifest();
  }

  /// Load only the manifest and build lightweight Roadmap objects.
  Future<void> _loadManifest() async {
    try {
      final jsonStr = await rootBundle.loadString(_manifestPath);
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      final roadmapsJson = json['roadmaps'] as List? ?? [];

      _manifestEntriesJson = roadmapsJson
          .whereType<Map<String, dynamic>>()
          .toList();

      _rebuildFromManifest();
    } catch (e, stackTrace) {
      logger.error(
        'Failed to load manifest',
        tag: 'RoadmapService',
        error: e,
        stackTrace: stackTrace,
      );
      _roadmaps = [];
    }
  }

  /// Rebuild all indices from cached manifest JSON with current language.
  void _rebuildFromManifest() {
    final roadmaps = <Roadmap>[];
    for (final entry in _manifestEntriesJson) {
      try {
        roadmaps.add(Roadmap.fromManifestJson(entry, _currentLanguage));
      } catch (e) {
        logger.warning(
          'Failed to parse manifest entry: ${entry['id']}',
          tag: 'RoadmapService',
          error: e,
        );
      }
    }

    _roadmaps = roadmaps;
    _roadmapIndex.clear();
    _categoryIndex.clear();
    _searchIndex.clear();

    for (final roadmap in roadmaps) {
      _roadmapIndex[roadmap.id] = roadmap;
      _categoryIndex.putIfAbsent(roadmap.category, () => []).add(roadmap);
      _searchIndex[roadmap.id] = _SearchableRoadmap(roadmap);
    }
  }

  /// Get all roadmaps (lightweight — metadata only, no sections).
  @override
  List<Roadmap> getAllRoadmaps() {
    return List.unmodifiable(_roadmaps);
  }

  /// Get a roadmap by ID (may be lightweight or fully loaded).
  @override
  Roadmap? getRoadmapById(String id) {
    return _roadmapIndex[id];
  }

  /// Search roadmaps by query
  @override
  List<Roadmap> search(String query) {
    if (query.isEmpty) return getAllRoadmaps();

    final lowerQuery = query.toLowerCase();
    return _searchIndex.values
        .where((s) => s.matches(lowerQuery))
        .map((s) => s.roadmap)
        .toList();
  }

  /// Filter roadmaps by category and/or search query
  @override
  List<Roadmap> filter({String? category, String? query}) {
    List<Roadmap> results;

    if (category != null && category.isNotEmpty && category != 'All') {
      results = _categoryIndex[category] ?? [];
    } else {
      results = _roadmaps;
    }

    if (query != null && query.isNotEmpty) {
      final lowerQuery = query.toLowerCase();
      final resultIds = results.map((r) => r.id).toSet();
      results = _searchIndex.values
          .where(
              (s) => resultIds.contains(s.roadmap.id) && s.matches(lowerQuery))
          .map((s) => s.roadmap)
          .toList();
    }

    return List.unmodifiable(results);
  }

  /// Load a full roadmap by ID (with sections, subtopics, keyConcepts).
  /// Returns cached version if already fully loaded.
  /// Parses in a background isolate to avoid blocking animations.
  /// Deduplicates concurrent calls for the same ID to avoid spawning
  /// redundant isolates (which cause debugger "Thread N is not paused" noise).
  @override
  Future<Roadmap?> loadRoadmap(String id) {
    // Return cached full version if available
    final existing = _roadmapIndex[id];
    if (existing != null && existing.isFullyLoaded) {
      return Future.value(existing);
    }

    // Deduplicate: if already loading this ID, return the in-flight future
    return _loadingFutures[id] ??= _doLoadRoadmap(id);
  }

  Future<Roadmap?> _doLoadRoadmap(String id) async {
    final existing = _roadmapIndex[id];
    final versionAtStart = _languageVersion;
    try {
      final jsonStr =
          await rootBundle.loadString('$_roadmapsBasePath/$id.json');

      final roadmap = await compute(_parseRoadmapInIsolate, {
        'jsonStr': jsonStr,
        'language': _currentLanguage,
      });

      // Language changed while isolate was running — discard stale result
      if (_languageVersion != versionAtStart) return existing;

      // Replace the lightweight version in all indices
      _roadmapIndex[roadmap.id] = roadmap;

      final listIndex = _roadmaps.indexWhere((r) => r.id == roadmap.id);
      if (listIndex >= 0) _roadmaps[listIndex] = roadmap;

      final categoryList = _categoryIndex[roadmap.category];
      if (categoryList != null) {
        final catIndex = categoryList.indexWhere((r) => r.id == roadmap.id);
        if (catIndex >= 0) categoryList[catIndex] = roadmap;
      }

      _searchIndex[roadmap.id] = _SearchableRoadmap(roadmap);

      return roadmap;
    } catch (e) {
      logger.warning(
        'Failed to load full roadmap: $id',
        tag: 'RoadmapService',
        error: e,
      );
      return existing;
    } finally {
      _loadingFutures.remove(id);
    }
  }

  /// Clear cache and reload
  @override
  Future<void> reload() async {
    _initialized = false;
    await init(language: _currentLanguage);
  }
}
