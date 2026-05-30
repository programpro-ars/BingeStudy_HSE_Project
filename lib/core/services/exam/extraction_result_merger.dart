import '../../../domain/entities/topic_concept.dart';
import '../../utils/text_utils.dart';
import 'exam_file_service.dart';

/// Merges multiple [ExamExtractionResult]s from chunked processing.
class ExtractionResultMerger {
  /// Merge results from multiple document chunks into a single result.
  ///
  /// - Topics: union, deduplicated case-insensitively
  /// - keyConcepts: union, deduplicated by name + parentTopic
  /// - topicTerminology: merge maps, union values per key
  /// - difficultyIndicators: average technicalDepth, union lists
  /// - testableTopics: union, capped at 10
  /// - studyContext: concatenate (truncated to 3000 chars)
  /// - examName/summary: first valid value
  static ExamExtractionResult merge(List<ExamExtractionResult> results) {
    if (results.isEmpty) {
      return ExamExtractionResult.error('No extraction results to merge');
    }

    // Filter to valid results only
    final valid = results.where((r) => r.isValid && r.topics.isNotEmpty).toList();
    if (valid.isEmpty) {
      // Return the first error, or a generic one
      return results.firstWhere(
        (r) => r.errorMessage != null,
        orElse: () => ExamExtractionResult.error('No valid content extracted'),
      );
    }

    if (valid.length == 1) return valid.first;

    // Merge topics (deduplicate case-insensitively)
    final seenTopics = <String>{};
    final mergedTopics = <String>[];
    for (final r in valid) {
      for (final topic in r.topics) {
        final key = topic.toLowerCase().trim();
        if (seenTopics.add(key)) {
          mergedTopics.add(topic);
        }
      }
    }

    // Merge keyConcepts
    final seenConcepts = <String>{};
    final mergedConcepts = <TopicConcept>[];
    for (final r in valid) {
      for (final concept in r.keyConcepts ?? <TopicConcept>[]) {
        final key =
            '${concept.name.toLowerCase()}|${concept.parentTopic.toLowerCase()}';
        if (seenConcepts.add(key)) {
          mergedConcepts.add(concept);
        }
      }
    }

    // Merge topicTerminology
    final mergedTerminology = <String, List<String>>{};
    for (final r in valid) {
      for (final entry in (r.topicTerminology ?? <String, List<String>>{}).entries) {
        final existing = mergedTerminology[entry.key] ?? [];
        final existingLower = existing.map((e) => e.toLowerCase()).toSet();
        for (final term in entry.value) {
          if (existingLower.add(term.toLowerCase())) {
            existing.add(term);
          }
        }
        mergedTerminology[entry.key] = existing;
      }
    }

    // Merge difficultyIndicators (average technicalDepth, union lists)
    DifficultyIndicators? mergedDifficulty;
    final diffs = valid
        .map((r) => r.difficultyIndicators)
        .whereType<DifficultyIndicators>()
        .toList();
    if (diffs.isNotEmpty) {
      final avgDepth =
          diffs.map((d) => d.technicalDepth).reduce((a, b) => a + b) ~/
              diffs.length;
      final prereqs = <String>{};
      final markers = <String>{};
      for (final d in diffs) {
        prereqs.addAll(d.prerequisiteKnowledge);
        markers.addAll(d.complexityMarkers);
      }
      mergedDifficulty = DifficultyIndicators(
        technicalDepth: avgDepth,
        prerequisiteKnowledge: prereqs.toList(),
        complexityMarkers: markers.toList(),
      );
    }

    // Merge testableTopics (union, capped at 10)
    final seenTestable = <String>{};
    final mergedTestable = <String>[];
    for (final r in valid) {
      for (final t in r.testableTopics ?? <String>[]) {
        if (seenTestable.add(t.toLowerCase().trim())) {
          mergedTestable.add(t);
          if (mergedTestable.length >= 10) break;
        }
      }
      if (mergedTestable.length >= 10) break;
    }

    // Merge studyContext (concatenate, truncate)
    final contexts = valid
        .map((r) => r.studyContext)
        .whereType<String>()
        .where((s) => s.isNotEmpty)
        .toList();
    var mergedContext = contexts.join(' ');
    if (mergedContext.length > 5000) {
      mergedContext = TextUtils.truncateAtSentence(mergedContext, 5000);
    }

    return ExamExtractionResult(
      isValid: true,
      examName: valid.map((r) => r.examName).whereType<String>().firstOrNull,
      topics: mergedTopics,
      summary: valid.map((r) => r.summary).whereType<String>().firstOrNull,
      keyConcepts: mergedConcepts.isEmpty ? null : mergedConcepts,
      topicTerminology: mergedTerminology.isEmpty ? null : mergedTerminology,
      difficultyIndicators: mergedDifficulty,
      testableTopics: mergedTestable.isEmpty ? null : mergedTestable,
      studyContext: mergedContext.isEmpty ? null : mergedContext,
    );
  }
}
