import '../domain/entities/study_session_question.dart';

/// Parsing utility for creating [StudySessionQuestion] from AI-generated JSON.
///
/// Previously a subclass of [StudySessionQuestion]; now a static helper since
/// Freezed classes cannot be extended.
class StudySessionQuestionModel {
  StudySessionQuestionModel._();

  static StudySessionQuestion fromJson(Map<String, dynamic> json) {
    // Determine question type from JSON
    final typeStr = json['type']?.toString().toLowerCase() ?? 'multiple_choice';
    final questionType = questionTypeFromJson(typeStr);

    // Parse options - empty list for written/fill-in-blank questions
    List<String> options = [];
    if (json['options'] != null && json['options'] is List) {
      options =
          List<String>.from((json['options'] as List).map((e) => e.toString()));
    }

    // Parse correct indices for multiple answer and ordering questions
    List<int>? correctIndices;
    if (json['correctIndices'] != null && json['correctIndices'] is List) {
      final parsed = (json['correctIndices'] as List)
          .map((e) =>
              e is int ? e : (e != null ? int.tryParse(e.toString()) : null))
          .whereType<int>()
          .where((i) => i >= 0)
          .toList();
      if (parsed.isNotEmpty) {
        correctIndices = parsed;
      }
    }

    // Parse correct index — required for MC, TF, and FIB types
    int correctIndex = -1;
    if (questionType == QuestionType.multipleChoice ||
        questionType == QuestionType.trueFalse ||
        questionType == QuestionType.fillInTheBlank) {
      final rawIndex = json['correctIndex'];
      correctIndex = rawIndex is int
          ? rawIndex
          : (rawIndex != null ? int.tryParse(rawIndex.toString()) ?? -1 : -1);
      if (correctIndex < 0 || correctIndex >= options.length) {
        throw FormatException(
            'correctIndex $correctIndex out of bounds for ${options.length} options');
      }
    }

    // Parse acceptable keywords for written and fill-in-the-blank questions.
    // If missing, derive from correctAnswer to ensure auto-grading works.
    List<String>? keywords;
    if (json['acceptableKeywords'] != null &&
        json['acceptableKeywords'] is List) {
      final parsed = List<String>.from(
          (json['acceptableKeywords'] as List).map((e) => e.toString()));
      if (parsed.isNotEmpty) keywords = parsed;
    }
    if (keywords == null &&
        (questionType == QuestionType.written ||
            questionType == QuestionType.fillInTheBlank)) {
      final answer = json['correctAnswer']?.toString();
      if (answer != null && answer.isNotEmpty) {
        // Split answer into meaningful words, filtering common stop words
        const stopWords = {
          'a', 'an', 'the', 'is', 'are', 'was', 'were', 'be', 'been',
          'of', 'in', 'to', 'for', 'and', 'or', 'on', 'at', 'by', 'it',
        };
        keywords = answer
            .toLowerCase()
            .split(RegExp(r'\s+'))
            .where((w) => w.length > 1 && !stopWords.contains(w))
            .toList();
        if (keywords.isEmpty) keywords = [answer.toLowerCase().trim()];
      } else if (questionType == QuestionType.written) {
        throw const FormatException(
            'Written question missing both acceptableKeywords and correctAnswer');
      }
    }

    // Parse matchPairs for matching questions — accept common AI field name variants.
    // Supports both new array format [{"term":"X","definition":"Y"}, ...] and
    // legacy map format {"X":"Y"} for backward compatibility with cached data.
    // Also repairs malformed pairs where term+definition are concatenated.
    Map<String, String>? matchPairs;
    final rawPairs = json['matchPairs'] ?? json['match_pairs'] ?? json['pairs'];
    if (rawPairs != null) {
      if (rawPairs is List) {
        final parsed = <String, String>{};
        for (final item in rawPairs) {
          if (item is Map) {
            final term = item['term']?.toString();
            final definition = item['definition']?.toString();
            if (term != null &&
                definition != null &&
                term.isNotEmpty &&
                definition.isNotEmpty) {
              parsed[term] = definition;
            } else if (term != null && term.isNotEmpty && (definition == null || definition.isEmpty)) {
              // Repair: AI sometimes concatenates term+definition into one field.
              // Try splitting on common separators.
              final repaired = _tryRepairMatchPair(term);
              if (repaired != null) {
                parsed[repaired.$1] = repaired.$2;
              }
            }
          }
        }
        if (parsed.isNotEmpty) matchPairs = parsed;
      } else if (rawPairs is Map) {
        matchPairs = Map<String, String>.from(
            rawPairs.map((k, v) => MapEntry(k.toString(), v.toString())));
      }
    }

    // Matching questions require valid matchPairs
    if (questionType == QuestionType.matching) {
      // Fallback: if we have too few valid pairs but raw pairs had items with
      // only a 'term' field, try to reconstruct using options as definitions.
      if ((matchPairs == null || matchPairs.length < 3) &&
          rawPairs is List &&
          options.isNotEmpty) {
        final reconstructed = <String, String>{};
        if (matchPairs != null) reconstructed.addAll(matchPairs);
        final usedDefinitions = reconstructed.values.toSet();
        final availableDefinitions =
            options.where((o) => !usedDefinitions.contains(o)).toList();
        int defIdx = 0;
        for (final item in rawPairs) {
          if (item is Map) {
            final term = item['term']?.toString() ?? '';
            final definition = item['definition']?.toString() ?? '';
            if (term.isNotEmpty &&
                definition.isEmpty &&
                !reconstructed.containsKey(term) &&
                defIdx < availableDefinitions.length) {
              // Try repair first
              final repaired = _tryRepairMatchPair(term);
              if (repaired != null && !reconstructed.containsKey(repaired.$1)) {
                reconstructed[repaired.$1] = repaired.$2;
              } else {
                // Last resort: assign next available definition from options
                reconstructed[term] = availableDefinitions[defIdx];
                defIdx++;
              }
            }
          }
        }
        if (reconstructed.length >= 3) matchPairs = reconstructed;
      }

      if (matchPairs == null || matchPairs.isEmpty) {
        throw const FormatException(
            'Matching question missing required field: matchPairs');
      }
      final expectedDefs = matchPairs.values.toSet();
      final optionSet = options.toSet();
      if (options.isEmpty || !expectedDefs.every(optionSet.contains)) {
        options = matchPairs.values.toList()..shuffle();
      }
    }

    // Parse orderedItems for ordering questions — accept common AI field name variants.
    List<String>? orderedItems;
    final rawOrdered = json['orderedItems'] ?? json['ordered_items'] ?? json['items'];
    if (rawOrdered != null && rawOrdered is List) {
      orderedItems = List<String>.from(
          rawOrdered.map((e) => e.toString()));
    }

    // Ensure ordering questions have valid options and correctIndices
    if (questionType == QuestionType.ordering) {
      if (orderedItems == null || orderedItems.isEmpty) {
        throw const FormatException(
            'Ordering question missing required field: orderedItems');
      }
      if (options.isEmpty) {
        options = List<String>.from(orderedItems)..shuffle();
      }
      final needsRecompute = correctIndices == null ||
          correctIndices.length != orderedItems.length ||
          correctIndices.any((idx) => idx < 0 || idx >= options.length);
      if (needsRecompute) {
        final computed = <int>[];
        bool valid = true;
        for (final item in orderedItems) {
          var idx = options.indexOf(item);
          // Fuzzy fallback: try trimmed + case-insensitive match
          if (idx == -1) {
            final trimmed = item.trim().toLowerCase();
            idx = options.indexWhere(
                (o) => o.trim().toLowerCase() == trimmed);
          }
          if (idx == -1) {
            valid = false;
            break;
          }
          computed.add(idx);
        }
        if (valid && computed.length == orderedItems.length) {
          correctIndices = computed;
        }
      }
      if (correctIndices == null || correctIndices.isEmpty) {
        throw const FormatException(
            'Ordering question could not compute valid correctIndices');
      }
    }

    // Normalize true/false options to canonical ["True", "False"]
    // so the UI can always display translated labels.
    if (questionType == QuestionType.trueFalse) {
      options = ['True', 'False'];
    }

    // Validate question field
    final questionText = json['question']?.toString();
    if (questionText == null || questionText.isEmpty) {
      throw const FormatException('Missing required field: question');
    }

    return StudySessionQuestion(
      question: questionText,
      options: options,
      correctIndex: correctIndex,
      correctIndices: correctIndices,
      subtopic: json['subtopic']?.toString() ?? 'General',
      type: questionType,
      correctAnswer: json['correctAnswer']?.toString(),
      acceptableKeywords: keywords,
      matchPairs: matchPairs,
      orderedItems: orderedItems,
      cognitiveLevel: json['cognitiveLevel']?.toString(),
      misconceptionAddressed: json['misconceptionAddressed']?.toString(),
    );
  }

  /// Try to repair a malformed match pair where the AI concatenated
  /// term and definition into one string (e.g. "Term - Definition" or
  /// "Term: Definition"). Returns (term, definition) or null if repair fails.
  static (String, String)? _tryRepairMatchPair(String combined) {
    // Pattern 1: "Term (Definition text)" — parenthesized definition
    final parenMatch = RegExp(r'^(.+?)\s*\((.+)\)$').firstMatch(combined);
    if (parenMatch != null) {
      final term = parenMatch.group(1)!.trim();
      final definition = parenMatch.group(2)!.trim();
      if (term.isNotEmpty && definition.isNotEmpty && definition.length > 3) {
        return (term, definition);
      }
    }

    // Pattern 2: Common separators
    for (final separator in [' — ', ':- ', ' - (Definition: ', ' - ', ': ', ' / ']) {
      final idx = combined.indexOf(separator);
      if (idx > 0 && idx < combined.length - separator.length) {
        var term = combined.substring(0, idx).trim();
        var definition = combined.substring(idx + separator.length).trim();
        // Strip trailing parenthesis from "(Definition: ...)" pattern
        if (definition.endsWith(')')) {
          definition = definition.substring(0, definition.length - 1).trim();
        }
        if (term.isNotEmpty && definition.isNotEmpty) {
          return (term, definition);
        }
      }
    }
    return null;
  }
}
