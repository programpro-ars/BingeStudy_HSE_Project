import 'dart:async';

import '../../core/constants/constants.dart';
import '../../core/constants/prompts.dart';
import '../../core/localization/translations.dart';
import '../../core/services/exam/content_filter_service.dart';
import '../../core/services/platform/logger_service.dart';
import '../../core/utils/app_exceptions.dart';
import '../../core/utils/security_utils.dart';
import '../entities/study_session_question.dart';
import '../entities/topic_concept.dart';
import '../repositories/study_session_repository.dart';
import '../services/engagement_type_selector.dart';

class GenerateStudySessionUseCase {
  final StudySessionRepository repository;

  GenerateStudySessionUseCase(this.repository);

  /// Fast path for the onboarding hook: shorter prompt, lower temperature,
  /// smaller token cap, always 5 questions.
  Future<List<StudySessionQuestion>> callHook(
    String topic, {
    required String language,
  }) async {
    final sanitizedTopic = SecurityUtils.sanitizeForPrompt(topic);
    final topicRejection = ContentFilterService.validateTopic(sanitizedTopic);
    if (topicRejection != null) {
      throw GenerationException.contentBlocked();
    }

    final languageName = AppLanguage.fromCode(language).englishName;
    final prompt = Prompts.hookQuestionGeneration(
      topicLabel: sanitizedTopic,
      languageName: languageName,
    );

    return repository.generateHookQuestions(prompt);
  }

  Future<List<StudySessionQuestion>> call(
    String topic, {
    int count = 10,
    String difficulty = 'Beginner',
    String language = 'en',
    List<String> excludedQuestions = const [],
    List<String>? fixedSubtopics,
    List<String> additionalTopics = const [],
    List<String>? keyConcepts,
    String? subtopicDescription,
    String? sectionName,
    Map<String, List<String>>? topicTerminology,
    List<String>? testableTopics,
    DifficultyIndicators? difficultyIndicators,
    List<String> coveredSubtopics = const [],
    List<QuestionType> weakQuestionTypes = const [],
    List<String> overusedPatterns = const [],
    Map<String, Map<String, int>>? cognitiveCoverage,
    List<QuestionType>? selectedTypes,
    String? typeDistributionOverride,
  }) async {
    final sanitizedTopic = SecurityUtils.sanitizeForPrompt(topic);
    final sanitizedAdditionalTopics =
        SecurityUtils.sanitizeTopics(additionalTopics);

    final topicRejection = ContentFilterService.validateTopic(sanitizedTopic);
    if (topicRejection != null) {
      throw GenerationException.contentBlocked();
    }
    final additionalRejection =
        ContentFilterService.validateTopics(sanitizedAdditionalTopics);
    if (additionalRejection != null) {
      throw GenerationException.contentBlocked();
    }

    final allTopics = [sanitizedTopic, ...sanitizedAdditionalTopics]
        .where((t) => t.trim().isNotEmpty)
        .take(5)
        .toList();
    final topicLabel = allTopics.join(', ');

    String exclusionText = "";
    if (excludedQuestions.isNotEmpty) {
      final recent = excludedQuestions.length > AppConstants.maxExcludedQuestions
          ? excludedQuestions.sublist(
              excludedQuestions.length - AppConstants.maxExcludedQuestions)
          : excludedQuestions;
      final sanitizedRecent =
          recent.map(SecurityUtils.sanitizeForPrompt).toList();
      // 60-char prefix is enough for duplicate recognition.
      final truncatedRecent = sanitizedRecent
          .map((q) => q.length > 60 ? q.substring(0, 60) : q)
          .toList();
      exclusionText =
          "\nAvoid these: ${truncatedRecent.map((q) => '"$q"').join(', ')}.";
    }

    if (coveredSubtopics.isNotEmpty) {
      final counts = <String, int>{};
      for (final s in coveredSubtopics) {
        counts[s] = (counts[s] ?? 0) + 1;
      }
      final coverageEntries = counts.entries
          .take(20)
          .map((e) =>
              '"${SecurityUtils.sanitizeForPrompt(e.key)}" (${e.value})')
          .join(', ');
      exclusionText +=
          '\nConcepts already tested (with counts): $coverageEntries. '
          'Prioritize untested or under-tested concepts.';
    }

    if (overusedPatterns.isNotEmpty) {
      final sanitized = overusedPatterns
          .take(5)
          .map(SecurityUtils.sanitizeForPrompt)
          .map((p) => '"$p"')
          .join(', ');
      exclusionText +=
          '\nAvoid these overused question patterns: $sanitized.';
    }

    if (cognitiveCoverage != null && cognitiveCoverage.isNotEmpty) {
      final allLevels = {'remember', 'understand', 'apply', 'analyze', 'evaluate', 'create'};
      final coveredLevels = <String>{};
      final parts = <String>[];
      for (final entry in cognitiveCoverage.entries.take(10)) {
        final levelCounts = entry.value.entries
            .map((e) => '${e.key}(${e.value})')
            .join(', ');
        parts.add('${SecurityUtils.sanitizeForPrompt(entry.key)}: $levelCounts');
        coveredLevels.addAll(entry.value.keys);
      }
      final uncovered = allLevels.difference(coveredLevels);
      if (parts.isNotEmpty) {
        exclusionText +=
            '\nCognitive levels tested: ${parts.join('; ')}.'
            '${uncovered.isNotEmpty ? ' Prioritize uncovered levels: ${uncovered.join(', ')}.' : ''}';
      }
    }

    final targetSubtopics = fixedSubtopics != null
        ? SecurityUtils.sanitizeTopics(fixedSubtopics)
        : allTopics;

    final sanitizedKeyConcepts =
        keyConcepts != null ? SecurityUtils.sanitizeTopics(keyConcepts) : null;
    final sanitizedDescription = subtopicDescription != null
        ? SecurityUtils.sanitizeForPrompt(subtopicDescription)
        : null;
    final sanitizedSectionName = sectionName != null
        ? SecurityUtils.sanitizeForPrompt(sectionName)
        : null;

    final typeSelection = (selectedTypes != null && typeDistributionOverride != null)
        ? (types: selectedTypes, distributionString: typeDistributionOverride)
        : EngagementTypeSelector.selectTypes(
            count: count,
            difficulty: difficulty,
            weakQuestionTypes: weakQuestionTypes,
          );

    final languageName = AppLanguage.fromCode(language).englishName;

    String difficultyDesc;
    String distractorInstruction;
    switch (difficulty) {
      case 'Warmup':
        difficultyDesc =
            "First exposure to the topic — definitions and term recognition ONLY. "
            "Ask 'What is [term]?', 'Which of these is [definition]?', or simple true/false. "
            "The correct answer should be obvious from the question wording alone. "
            "No reasoning, no application, no multi-part concepts. "
            "Target: 95%+ correct rate. Answerable in under 5 seconds. "
            "Bloom's Remember level ONLY: define, list, identify, name.";
        distractorInstruction =
            "Distractors must be from DIFFERENT categories than the correct answer — "
            "obviously wrong to anyone with common sense. "
            "Example: if the answer is a country, distractors should include a river, "
            "a mountain, and a person — not other countries.";
        break;
      case 'Beginner':
        difficultyDesc =
            "Introductory — test comprehension of core fundamentals only. "
            "Focus on the most important 20% of the topic (key definitions, "
            "main concepts, basic relationships). No multi-step reasoning, "
            "no edge cases, no exceptions to rules, no trick questions. "
            "Target: 80%+ correct rate for a student who read the material once. "
            "Bloom's Understand level: explain, describe, classify, compare basics.";
        distractorInstruction =
            "Include one plausible distractor based on a common misconception. "
            "The other two distractors should be clearly different concepts "
            "that a student with basic knowledge would eliminate quickly.";
        break;
      case 'Intermediate':
        difficultyDesc =
            "Intermediate — apply and analyze: solve problems, use formulas in "
            "scenarios, multi-step reasoning, interpret data. Bloom's Apply/Analyze level.";
        distractorInstruction =
            "All distractors must be plausible. Include results from common "
            "calculation errors or reasoning shortcuts. "
            "At least one question must present a real-world scenario.";
        break;
      case 'Advanced':
        difficultyDesc =
            "Advanced — evaluate and synthesize: critique arguments, justify "
            "decisions, assess edge cases, connect across topics. Bloom's Evaluate level.";
        distractorInstruction =
            "All distractors highly plausible — represent realistic reasoning errors. "
            "Each wrong option should teach something when reviewed. "
            "Include at least one 'why' or 'when would' question.";
        break;
      case 'Expert':
        difficultyDesc =
            "Expert/Graduate — create and deeply evaluate: derive proofs, design "
            "solutions, synthesize novel approaches, subtle edge cases. Bloom's Create level.";
        distractorInstruction =
            "Every distractor requires deep knowledge to eliminate. "
            "Include distractors correct in general but wrong for this specific case. "
            "Wrong answers should illuminate edge cases.";
        break;
      default:
        difficultyDesc = difficulty;
        distractorInstruction =
            "All distractors must be plausible. Test understanding, not trivia.";
    }

    final contextSection = StringBuffer();
    if (sanitizedSectionName != null && sanitizedSectionName.isNotEmpty) {
      contextSection.writeln('SECTION: $sanitizedSectionName');
    }
    if (sanitizedDescription != null && sanitizedDescription.isNotEmpty) {
      contextSection.writeln('CONTEXT: $sanitizedDescription');
    }
    if (sanitizedKeyConcepts != null && sanitizedKeyConcepts.isNotEmpty) {
      contextSection.writeln(
          'KEY CONCEPTS (test these directly): ${sanitizedKeyConcepts.join(", ")}');
      contextSection.writeln(
          'Each question MUST test one of these concepts. '
          'Distribute questions evenly across concepts.');
    }

    final sanitizedTerminology = topicTerminology != null
        ? Map.fromEntries(topicTerminology.entries
            .take(10)
            .map((e) => MapEntry(
                  SecurityUtils.sanitizeForPrompt(e.key),
                  e.value
                      .take(5)
                      .map(SecurityUtils.sanitizeForPrompt)
                      .toList(),
                )))
        : null;
    if (sanitizedTerminology != null && sanitizedTerminology.isNotEmpty) {
      final termsStr = sanitizedTerminology.entries
          .map((e) => '${e.key}: ${e.value.join(", ")}')
          .join('; ');
      contextSection.writeln('TERMINOLOGY: $termsStr');
    }

    if (testableTopics != null && testableTopics.isNotEmpty) {
      final sanitizedTestable = SecurityUtils.sanitizeTopics(testableTopics);
      if (sanitizedTestable.isNotEmpty) {
        contextSection.writeln(
            'TESTABLE CONCEPTS (prioritize these): ${sanitizedTestable.join(", ")}');
      }
    }

    if (difficultyIndicators != null &&
        difficultyIndicators.prerequisiteKnowledge.isNotEmpty) {
      final sanitizedPrereqs =
          SecurityUtils.sanitizeTopics(difficultyIndicators.prerequisiteKnowledge);
      if (sanitizedPrereqs.isNotEmpty) {
        contextSection.writeln(
            'PREREQUISITES (assume this knowledge): ${sanitizedPrereqs.join(", ")}');
      }
    }

    // Build type-specific instructions when types are pre-selected
    final typeInstructions = selectedTypes != null
        ? Prompts.typeSpecificInstructions(typeSelection.types)
        : null;

    // Few-shot examples for the types in this batch
    final fewShotBlock = Prompts.fewShotExamples(typeSelection.types);

    final prompt = Prompts.questionGeneration(
      count: count,
      topicLabel: topicLabel,
      languageName: languageName,
      difficultyLevel: difficulty,
      difficultyDescription: difficultyDesc,
      distractorInstruction: distractorInstruction,
      typeDistribution: typeSelection.distributionString,
      subtopics: targetSubtopics.join(', '),
      contextSection: contextSection.toString().trim(),
      exclusionText: exclusionText,
      typeInstructions: typeInstructions,
      fewShotBlock: fewShotBlock,
    );

    // Direct Firebase AI SDK call — no proxy overhead
    final questions = await repository.generateStudySession(prompt);

    // Enforce strict subtopic matching — drop off-topic questions caused by
    // AI hallucination or poisoned cache (see: история→IELTS bug).
    final validSubtopics = Set<String>.from(targetSubtopics);
    final validSubtopicsLower = Set<String>.from(
      targetSubtopics.map((s) => s.toLowerCase()),
    );

    // Filter and remap: drop wrong subtopics, case-normalize matches.
    // Applies uniformly to single-topic AND multi-topic sessions.
    final result = <StudySessionQuestion>[];
    int droppedCount = 0;
    for (final q in questions) {
      if (validSubtopics.contains(q.subtopic)) {
        result.add(q);
      } else if (validSubtopicsLower.contains(q.subtopic.toLowerCase())) {
        // Case-insensitive remap only
        final matchedSubtopic = targetSubtopics.firstWhere(
          (s) => s.toLowerCase() == q.subtopic.toLowerCase(),
        );
        result.add(StudySessionQuestion(
          question: q.question,
          options: q.options,
          correctIndex: q.correctIndex,
          correctIndices: q.correctIndices,
          subtopic: matchedSubtopic,
          type: q.type,
          correctAnswer: q.correctAnswer,
          acceptableKeywords: q.acceptableKeywords,
          matchPairs: q.matchPairs,
          orderedItems: q.orderedItems,
          cognitiveLevel: q.cognitiveLevel,
          misconceptionAddressed: q.misconceptionAddressed,
        ));
      } else {
        droppedCount++;
        logger.warning(
          'Dropping question with wrong subtopic: "${q.subtopic}" '
          '(expected one of $targetSubtopics)',
          tag: 'GenerateStudySession',
        );
      }
    }

    // Evict poisoned cache entry so subsequent requests hit the API fresh
    if (droppedCount > 0) {
      logger.warning(
        'Subtopic mismatch: dropped $droppedCount/${questions.length} questions. '
        'topic=$topicLabel, expected=$targetSubtopics',
        tag: 'GenerateStudySession',
      );
      unawaited(repository.invalidateSession(prompt));
    }

    // Reorder questions to match the engagement wave ordering from the selector.
    // The selector provides an ordered list of types; we match generated
    // questions to those slots by type.
    final typeOrder = typeSelection.types;
    final byType = <QuestionType, List<StudySessionQuestion>>{};
    for (final q in result) {
      (byType[q.type] ??= []).add(q);
    }
    final ordered = <StudySessionQuestion>[];
    for (final targetType in typeOrder) {
      if (byType[targetType] != null && byType[targetType]!.isNotEmpty) {
        ordered.add(byType[targetType]!.removeAt(0));
      }
    }
    // Append any remaining questions (AI may return different counts)
    for (final remaining in byType.values) {
      ordered.addAll(remaining);
    }
    return ordered;
  }
}
