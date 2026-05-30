import 'package:freezed_annotation/freezed_annotation.dart';

part 'study_session_question.freezed.dart';
part 'study_session_question.g.dart';

/// Enum representing different question types
enum QuestionType {
  multipleChoice, // Traditional 4-option multiple choice (single answer)
  multipleAnswer, // Multiple correct answers (select all that apply)
  written, // Free-form written answer
  trueFalse, // Binary true/false statement
  ordering, // Arrange items in correct sequence
  matching, // Connect term-definition pairs
  fillInTheBlank, // Complete sentence with missing word/phrase
}

/// Immutable study session question with type-safe answer validation.
///
/// Uses pattern matching for type-specific operations.
@Freezed(equal: false)
abstract class StudySessionQuestion with _$StudySessionQuestion {
  const StudySessionQuestion._();

  const factory StudySessionQuestion({
    required String question,
    required List<String> options,
    required int correctIndex,
    List<int>? correctIndices,
    required String subtopic,
    @Default(QuestionType.multipleChoice) QuestionType type,
    String? correctAnswer,
    List<String>? acceptableKeywords,

    // New question type fields
    Map<String, String>? matchPairs, // matching: term → definition
    List<String>? orderedItems, // ordering: items in correct sequence

    // AI-generated metadata for learning analytics
    String? cognitiveLevel, // Bloom's taxonomy level (remember/understand/apply/analyze/evaluate/create)
    String? misconceptionAddressed, // Common misconception the distractors reveal

    @JsonKey(includeFromJson: false, includeToJson: false) String? reviewCardId,
  }) = _StudySessionQuestion;

  factory StudySessionQuestion.fromJson(Map<String, dynamic> json) =>
      _$StudySessionQuestionFromJson(json);

  /// Validate answer based on question type using pattern matching
  bool validateAnswer({
    int? selectedIndex,
    List<int>? selectedIndices,
    String? writtenAnswer,
    List<int>? orderedIndices,
    Map<String, String>? userMatchPairs,
  }) =>
      switch (type) {
        QuestionType.multipleChoice => _validateMultipleChoice(selectedIndex),
        QuestionType.multipleAnswer => _validateMultipleAnswer(selectedIndices),
        QuestionType.written => _validateWrittenAnswer(writtenAnswer),
        QuestionType.trueFalse => _validateMultipleChoice(selectedIndex),
        QuestionType.ordering => _validateOrdering(orderedIndices),
        QuestionType.matching => _validateMatching(userMatchPairs),
        QuestionType.fillInTheBlank => _validateWrittenAnswer(writtenAnswer),
      };

  bool _validateMultipleChoice(int? selectedIndex) =>
      selectedIndex != null &&
      correctIndex >= 0 &&
      correctIndex < options.length &&
      selectedIndex == correctIndex;

  bool _validateMultipleAnswer(List<int>? selectedIndices) {
    final correct = correctIndices;
    if (selectedIndices == null || correct == null) return false;

    // Exact match required for full credit (binary: correct or incorrect)
    // This is intentional - partial credit is calculated separately via getPartialCredit()
    if (selectedIndices.length != correct.length) return false;

    final sortedSelected = [...selectedIndices]..sort();
    final sortedCorrect = [...correct]..sort();

    for (int i = 0; i < sortedSelected.length; i++) {
      if (sortedSelected[i] != sortedCorrect[i]) return false;
    }
    return true;
  }

  bool _validateOrdering(List<int>? orderedIndices) {
    final correct = correctIndices;
    if (orderedIndices == null || correct == null) return false;
    if (orderedIndices.length != correct.length) return false;
    for (int i = 0; i < orderedIndices.length; i++) {
      if (orderedIndices[i] != correct[i]) return false;
    }
    return true;
  }

  bool _validateMatching(Map<String, String>? userPairs) {
    final correct = matchPairs;
    if (userPairs == null || correct == null) return false;
    if (userPairs.length != correct.length) return false;
    for (final entry in correct.entries) {
      if (userPairs[entry.key] != entry.value) return false;
    }
    return true;
  }

  /// Calculate partial credit score for multiple answer questions.
  /// Returns a value between 0.0 and 1.0.
  /// - 1.0 = all correct answers selected with no incorrect ones
  /// - 0.0 = no correct answers or more wrong than right
  double getPartialCredit(List<int>? selectedIndices) {
    final correct = correctIndices;
    if (selectedIndices == null || correct == null || correct.isEmpty) {
      return 0.0;
    }
    if (selectedIndices.isEmpty) return 0.0;

    final correctSet = Set<int>.from(correct);
    final selectedSet = Set<int>.from(selectedIndices);

    final correctSelections = selectedSet.intersection(correctSet).length;
    final incorrectSelections = selectedSet.difference(correctSet).length;

    // Penalize incorrect selections
    final score = (correctSelections - incorrectSelections) / correct.length;
    return score.clamp(0.0, 1.0);
  }

  bool _validateWrittenAnswer(String? userAnswer) {
    if (userAnswer == null) return false;
    final keywords = acceptableKeywords;
    if (keywords == null || keywords.isEmpty) return false;

    // Normalize answer: lowercase, trim, collapse whitespace
    final lowerAnswer =
        userAnswer.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
    if (lowerAnswer.isEmpty) return false;

    final matchedKeywords = keywords
        .where(
            (keyword) => _containsKeyword(lowerAnswer, keyword.toLowerCase()))
        .length;

    // Require at least 50% of keywords to be present
    return matchedKeywords >= (keywords.length / 2).ceil();
  }

  /// Check if answer contains keyword using word boundary matching.
  /// This prevents false positives like "and" matching in "grand".
  /// For non-Latin scripts (CJK, Cyrillic, etc.), uses direct contains()
  /// since \b word boundaries don't work with these character sets.
  bool _containsKeyword(String answer, String keyword) {
    // Non-Latin scripts (CJK, Cyrillic, etc.): word boundaries don't apply
    if (RegExp(r'[^\x00-\x7F]').hasMatch(keyword)) {
      return answer.contains(keyword);
    }

    // For very short keywords (1-2 chars), require exact word match
    // For longer keywords, allow substring match as they're more specific
    if (keyword.length <= 2) {
      // Use word boundary regex for short keywords
      final pattern = RegExp(r'\b' + RegExp.escape(keyword) + r'\b');
      return pattern.hasMatch(answer);
    }

    // For longer keywords (3+ chars), first try word boundary match
    final wordBoundaryPattern = RegExp(r'\b' + RegExp.escape(keyword) + r'\b');
    if (wordBoundaryPattern.hasMatch(answer)) return true;

    // Fall back to contains for compound words or technical terms
    // that might not have clear word boundaries
    return answer.contains(keyword);
  }

  /// Calculate partial credit for ordering questions using normalized displacement.
  /// Returns 0.0 (completely wrong) to 1.0 (perfect order).
  double getOrderingPartialCredit(List<int>? userOrder) {
    final correct = correctIndices;
    if (userOrder == null || correct == null || correct.isEmpty) return 0.0;
    if (userOrder.length != correct.length) return 0.0;

    // Count items in correct position
    int correctPositions = 0;
    for (int i = 0; i < correct.length; i++) {
      if (userOrder[i] == correct[i]) correctPositions++;
    }
    return correctPositions / correct.length;
  }

  /// Calculate partial credit for matching questions.
  /// Returns fraction of correctly matched pairs (0.0 to 1.0).
  double getMatchingPartialCredit(Map<String, String>? userPairs) {
    final correct = matchPairs;
    if (userPairs == null || correct == null || correct.isEmpty) return 0.0;

    int correctCount = 0;
    for (final entry in correct.entries) {
      if (userPairs[entry.key] == entry.value) correctCount++;
    }
    return correctCount / correct.length;
  }

  /// Calculate partial credit for written/fill-in-blank answers.
  /// Returns fraction of keywords matched (0.0 to 1.0).
  double getWrittenPartialCredit(String? userAnswer) {
    if (userAnswer == null) return 0.0;
    final keywords = acceptableKeywords;
    if (keywords == null || keywords.isEmpty) return 0.0;

    final lowerAnswer =
        userAnswer.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
    if (lowerAnswer.isEmpty) return 0.0;

    final matchedKeywords = keywords
        .where(
            (keyword) => _containsKeyword(lowerAnswer, keyword.toLowerCase()))
        .length;

    return matchedKeywords / keywords.length;
  }

  /// Get the correct answer text using pattern matching
  String getCorrectAnswerText() => switch (type) {
        QuestionType.written || QuestionType.fillInTheBlank =>
          correctAnswer ?? '',
        QuestionType.multipleAnswer => correctIndices
                ?.where((i) => i >= 0 && i < options.length)
                .map((i) => options[i])
                .join(', ') ??
            '',
        QuestionType.trueFalse
            when correctIndex >= 0 && correctIndex < options.length =>
          options[correctIndex],
        QuestionType.multipleChoice
            when correctIndex >= 0 && correctIndex < options.length =>
          options[correctIndex],
        QuestionType.ordering => orderedItems?.join(' → ') ?? '',
        QuestionType.matching =>
          matchPairs?.entries.map((e) => '${e.key} → ${e.value}').join(', ') ??
              '',
        _ => '',
      };

  // Custom equality: same question + subtopic + type + correct answer
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StudySessionQuestion &&
          runtimeType == other.runtimeType &&
          question == other.question &&
          subtopic == other.subtopic &&
          type == other.type &&
          correctIndex == other.correctIndex &&
          correctAnswer == other.correctAnswer;

  @override
  int get hashCode =>
      Object.hash(question, subtopic, type, correctIndex, correctAnswer);
}

/// Parse [QuestionType] from JSON, handling case-insensitive values.
QuestionType questionTypeFromJson(dynamic value) {
  final str = value?.toString().toLowerCase() ?? 'multiplechoice';
  if (str == 'written') return QuestionType.written;
  if (str == 'multipleanswer' || str == 'multiple_answer') return QuestionType.multipleAnswer;
  if (str == 'truefalse' || str == 'true_false') return QuestionType.trueFalse;
  if (str == 'ordering') return QuestionType.ordering;
  if (str == 'matching') return QuestionType.matching;
  if (str == 'fillintheblank' || str == 'fill_in_blank' || str == 'fill_in_the_blank') {
    return QuestionType.fillInTheBlank;
  }
  return QuestionType.multipleChoice;
}

/// Serialize [QuestionType] to JSON.
String questionTypeToJson(QuestionType type) => type.name;
