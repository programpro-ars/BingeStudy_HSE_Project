import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../../../domain/entities/review_card.dart';
import '../../utils/security_utils.dart';
import '../platform/logger_service.dart';

/// Top-level function for isolate JSON parsing (must be top-level for compute()).
/// Returns parsed cards and a list of error descriptions for failed entries.
(Map<String, ReviewCard>, List<String>) parseCardsJson(
    Map<String, dynamic> cardsJson) {
  final cards = <String, ReviewCard>{};
  final errors = <String>[];
  for (final entry in cardsJson.entries) {
    try {
      cards[entry.key] =
          ReviewCard.fromJson(entry.value as Map<String, dynamic>);
    } catch (e) {
      errors.add('Card ${entry.key}: $e');
    }
  }
  return (cards, errors);
}

/// Top-level function for isolate JSON encoding (must be top-level for compute())
String encodeCardsJson(Map<String, dynamic> data) {
  return jsonEncode(data);
}

/// Handles file-based persistence for SRS review cards.
///
/// Manages debounced saves, isolate-based parsing for large datasets,
/// and atomic file writes.
class SRSPersistence {
  final String _fileName;
  final VoidCallback? onSaved;

  Timer? _saveDebounceTimer;
  Future<void>? _pendingSave;
  bool isDirty = false;
  static const Duration _saveDebounceDelay = Duration(milliseconds: 500);

  SRSPersistence({
    required String fileName,
    this.onSaved,
  }) : _fileName = fileName;

  Future<File> _getDataFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');
  }

  /// Load cards from disk. Returns the parsed card map and rebuilds
  /// the provided index maps.
  Future<Map<String, ReviewCard>> loadCards({
    required Map<String, String> hashToIdIndex,
    required Map<String, Set<String>> examIdIndex,
  }) async {
    final cards = <String, ReviewCard>{};
    try {
      final file = await _getDataFile();
      if (await file.exists()) {
        final contents = await file.readAsString();
        final json = jsonDecode(contents) as Map<String, dynamic>;
        final cardsJson = json['cards'] as Map<String, dynamic>? ?? {};

        if (cardsJson.length > 100) {
          final (parsedCards, parseErrors) =
              await compute(parseCardsJson, cardsJson);
          for (final error in parseErrors) {
            logger.warning('Failed to parse card: $error',
                tag: 'SRSPersistence');
          }
          cards.addAll(parsedCards);
          for (final entry in parsedCards.entries) {
            hashToIdIndex[entry.value.questionHash] = entry.key;
          }
        } else {
          for (final entry in cardsJson.entries) {
            try {
              final card = ReviewCard.fromJson(
                entry.value as Map<String, dynamic>,
              );
              cards[entry.key] = card;
              hashToIdIndex[card.questionHash] = entry.key;
            } catch (e) {
              logger.warning(
                'Failed to parse card ${entry.key}',
                tag: 'SRSPersistence',
                error: e,
              );
            }
          }
        }
        // Rebuild exam ID index
        for (final entry in cards.entries) {
          final examId = entry.value.examId;
          if (examId != null) {
            examIdIndex.putIfAbsent(examId, () => {}).add(entry.key);
          }
        }
      }
    } catch (e, stackTrace) {
      logger.warning(
        'Failed to load SRS data, starting fresh',
        tag: 'SRSPersistence',
        error: e,
        stackTrace: stackTrace,
      );
    }
    return cards;
  }

  /// Schedule a debounced save. Multiple rapid calls coalesce into one save.
  /// Automatically marks data as dirty — callers don't need to set [isDirty].
  void scheduleSave(Map<String, ReviewCard> cards) {
    isDirty = true;
    _saveDebounceTimer?.cancel();
    _saveDebounceTimer = Timer(_saveDebounceDelay, () {
      _pendingSave = _saveImmediate(cards);
      _pendingSave!.catchError((e, stackTrace) {
        logger.error(
          'Debounced save failed',
          tag: 'SRSPersistence',
          error: e,
          stackTrace: stackTrace,
        );
      });
    });
  }

  /// Flush any pending saves immediately.
  Future<void> flush(Map<String, ReviewCard> cards) async {
    _saveDebounceTimer?.cancel();
    await _pendingSave;
    if (isDirty) {
      await _saveImmediate(cards);
    }
  }

  /// Immediately save data to disk.
  Future<void> _saveImmediate(Map<String, ReviewCard> cards) async {
    if (!isDirty) return;

    try {
      final file = await _getDataFile();
      final jsonData = {
        'version': 1,
        'cards': cards.map(
          (key, value) => MapEntry(key, value.toJson()),
        ),
        'metadata': {
          'totalCards': cards.length,
          'lastUpdated': DateTime.now().toIso8601String(),
        },
      };

      final String encoded;
      if (cards.length > 100) {
        encoded = await compute(encodeCardsJson, jsonData);
      } else {
        encoded = jsonEncode(jsonData);
      }

      await SecurityUtils.atomicWriteFile(file, encoded);
      isDirty = false;
      onSaved?.call();
    } catch (e, stackTrace) {
      logger.error(
        'Failed to save SRS data',
        tag: 'SRSPersistence',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Cancel timers and flush pending saves.
  Future<void> dispose(Map<String, ReviewCard> cards) async {
    _saveDebounceTimer?.cancel();
    _saveDebounceTimer = null;
    await _pendingSave;
    if (isDirty) {
      await _saveImmediate(cards);
    }
  }
}
