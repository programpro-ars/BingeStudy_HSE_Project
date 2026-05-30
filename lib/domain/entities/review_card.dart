import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/constants/constants.dart';
import 'study_session_question.dart';

part 'review_card.freezed.dart';

/// Serialization is hand-rolled because it requires clamping (easeFactor,
/// interval) and backward-compatible parsing of legacy field formats.
@Freezed(equal: false, toJson: false, fromJson: false)
abstract class ReviewCard with _$ReviewCard {
  const ReviewCard._();

  static const double defaultEaseFactor = AppConstants.sm2DefaultEaseFactor;
  static const double minimumEaseFactor = AppConstants.sm2MinimumEaseFactor;

  const factory ReviewCard({
    required String id,
    required String questionHash,
    String? examId,
    required String subtopic,
    @Default(AppConstants.sm2DefaultEaseFactor) double easeFactor,
    @Default(0) int interval,
    @Default(0) int repetitions,
    required DateTime nextReviewDate,
    DateTime? lastReviewDate,
    @Default(0) int totalReviews,
    @Default(0) int correctReviews,
    required String questionText,
    required List<String> options,
    required int correctIndex,
    List<int>? correctIndices,
    required QuestionType type,
    String? correctAnswer,
    List<String>? acceptableKeywords,
    Map<String, String>? matchPairs,
    List<String>? orderedItems,
    String? cognitiveLevel,
    String? misconceptionAddressed,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(false) bool suspended,
  }) = _ReviewCard;

  /// Date-only comparison avoids truncation bugs with [Duration.inDays].
  bool get isOverdue {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(nextReviewDate.year, nextReviewDate.month, nextReviewDate.day);
    return today.isAfter(dueDay);
  }

  double get retentionRate {
    if (totalReviews == 0) return 0.0;
    return correctReviews / totalReviews;
  }

  int get daysOverdue {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(nextReviewDate.year, nextReviewDate.month, nextReviewDate.day);
    return today.difference(dueDay).inDays;
  }

  StudySessionQuestion toStudySessionQuestion() {
    // Legacy ReviewCards may have empty options for matching questions.
    var opts = options;
    if (type == QuestionType.matching &&
        matchPairs != null &&
        matchPairs!.isNotEmpty) {
      final expectedDefs = matchPairs!.values.toSet();
      if (opts.isEmpty || !expectedDefs.every(opts.toSet().contains)) {
        opts = matchPairs!.values.toList()..shuffle();
      }
    }
    return StudySessionQuestion(
      question: questionText,
      options: opts,
      correctIndex: correctIndex,
      correctIndices: correctIndices,
      subtopic: subtopic,
      type: type,
      correctAnswer: correctAnswer,
      acceptableKeywords: acceptableKeywords,
      matchPairs: matchPairs,
      orderedItems: orderedItems,
      cognitiveLevel: cognitiveLevel,
      misconceptionAddressed: misconceptionAddressed,
      reviewCardId: id,
    );
  }

  factory ReviewCard.fromStudySessionQuestion({
    required String id,
    required String questionHash,
    required StudySessionQuestion question,
    String? examId,
  }) {
    final now = DateTime.now();
    return ReviewCard(
      id: id,
      questionHash: questionHash,
      examId: examId,
      subtopic: question.subtopic,
      questionText: question.question,
      options: question.options,
      correctIndex: question.correctIndex,
      correctIndices: question.correctIndices,
      type: question.type,
      correctAnswer: question.correctAnswer,
      acceptableKeywords: question.acceptableKeywords,
      matchPairs: question.matchPairs,
      orderedItems: question.orderedItems,
      cognitiveLevel: question.cognitiveLevel,
      misconceptionAddressed: question.misconceptionAddressed,
      nextReviewDate: now,
      createdAt: now,
      updatedAt: now,
    );
  }

  static String generateQuestionHash(String questionText, String subtopic) {
    final combined = '$questionText|$subtopic';
    final bytes = utf8.encode(combined);
    final digest = sha256.convert(bytes);
    return digest.toString().substring(0, 16);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'questionHash': questionHash,
        'examId': examId,
        'subtopic': subtopic,
        'easeFactor': easeFactor,
        'interval': interval,
        'repetitions': repetitions,
        'nextReviewDate': nextReviewDate.toIso8601String(),
        'lastReviewDate': lastReviewDate?.toIso8601String(),
        'totalReviews': totalReviews,
        'correctReviews': correctReviews,
        'questionText': questionText,
        'options': options,
        'correctIndex': correctIndex,
        'correctIndices': correctIndices,
        'type': type.name,
        'correctAnswer': correctAnswer,
        'acceptableKeywords': acceptableKeywords,
        'matchPairs': matchPairs,
        'orderedItems': orderedItems,
        'cognitiveLevel': cognitiveLevel,
        'misconceptionAddressed': misconceptionAddressed,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'suspended': suspended,
      };

  factory ReviewCard.fromJson(Map<String, dynamic> json) {
    final typeStr = json['type']?.toString().toLowerCase() ?? 'multiplechoice';
    final questionType = questionTypeFromJson(typeStr);

    final id = json['id'];
    final questionHash = json['questionHash'];
    final nextReviewDate = json['nextReviewDate'];
    final createdAt = json['createdAt'];

    if (id == null ||
        questionHash == null ||
        nextReviewDate == null ||
        createdAt == null) {
      throw FormatException('ReviewCard.fromJson missing required fields: '
          '${id == null ? "id " : ""}'
          '${questionHash == null ? "questionHash " : ""}'
          '${nextReviewDate == null ? "nextReviewDate " : ""}'
          '${createdAt == null ? "createdAt " : ""}');
    }

    final questionText = json['questionText'] as String?;
    if (questionText == null || questionText.isEmpty) {
      throw const FormatException(
          'ReviewCard.fromJson missing required field: questionText');
    }

    var options = json['options'] != null
        ? List<String>.from(json['options'] as List)
        : <String>[];

    const choiceTypes = {
      QuestionType.multipleChoice,
      QuestionType.multipleAnswer,
      QuestionType.trueFalse,
      QuestionType.ordering,
    };
    if (choiceTypes.contains(questionType) && options.isEmpty) {
      throw const FormatException(
          'ReviewCard.fromJson missing required field: options (required for choice-based questions)');
    }

    final matchPairs = _parseMatchPairs(json['matchPairs']);

    if (questionType == QuestionType.matching &&
        matchPairs != null &&
        matchPairs.isNotEmpty) {
      final expectedDefs = matchPairs.values.toSet();
      if (options.isEmpty || !expectedDefs.every(options.toSet().contains)) {
        options = matchPairs.values.toList()..shuffle();
      }
    }

    return ReviewCard(
      id: id as String,
      questionHash: questionHash as String,
      examId: json['examId'] as String?,
      subtopic: json['subtopic'] as String? ?? 'General',
      easeFactor: ((json['easeFactor'] as num?)?.toDouble() ?? 2.5)
          .clamp(AppConstants.sm2MinimumEaseFactor, 5.0),
      interval: ((json['interval'] as num?)?.toInt() ?? 0).clamp(0, 36500),
      repetitions: ((json['repetitions'] as num?)?.toInt() ?? 0).clamp(0, 10000),
      nextReviewDate: DateTime.tryParse(nextReviewDate as String) ?? DateTime.now(),
      lastReviewDate: json['lastReviewDate'] != null
          ? DateTime.tryParse(json['lastReviewDate'].toString())
          : null,
      totalReviews: ((json['totalReviews'] as num?)?.toInt() ?? 0).clamp(0, 100000),
      correctReviews: ((json['correctReviews'] as num?)?.toInt() ?? 0).clamp(0, 100000),
      questionText: questionText,
      options: options,
      correctIndex: ((json['correctIndex'] as num?)?.toInt() ?? -1)
          .clamp(-1, options.isEmpty ? -1 : options.length - 1),
      correctIndices: json['correctIndices'] != null
          ? (json['correctIndices'] as List)
              .whereType<num>()
              .map((e) => e.toInt())
              .where((i) => i >= 0 && i < options.length)
              .toList()
          : null,
      type: questionType,
      correctAnswer: json['correctAnswer'] as String?,
      acceptableKeywords: json['acceptableKeywords'] != null
          ? List<String>.from(json['acceptableKeywords'] as List)
          : null,
      matchPairs: matchPairs,
      orderedItems: json['orderedItems'] != null
          ? List<String>.from(json['orderedItems'] as List)
          : null,
      cognitiveLevel: json['cognitiveLevel'] as String?,
      misconceptionAddressed: json['misconceptionAddressed'] as String?,
      createdAt: DateTime.tryParse(createdAt as String) ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.tryParse(json['lastReviewDate']?.toString() ?? '') ??
          DateTime.tryParse(createdAt.toString()) ??
          DateTime.now(),
      suspended: json['suspended'] as bool? ?? false,
    );
  }

  /// Handles both array format `[{"term":"X","definition":"Y"}]` and legacy
  /// map format `{"X":"Y"}`.
  static Map<String, String>? _parseMatchPairs(dynamic raw) {
    if (raw == null) return null;
    if (raw is List) {
      final parsed = <String, String>{};
      for (final item in raw) {
        if (item is Map) {
          final term = item['term']?.toString();
          final definition = item['definition']?.toString();
          if (term != null &&
              definition != null &&
              term.isNotEmpty &&
              definition.isNotEmpty) {
            parsed[term] = definition;
          }
        }
      }
      return parsed.isNotEmpty ? parsed : null;
    }
    if (raw is Map) {
      return Map<String, String>.from(
          raw.map((k, v) => MapEntry(k.toString(), v.toString())));
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReviewCard && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
