import '../../../domain/entities/exam.dart';
import '../../../domain/entities/exam_attachment.dart';
import '../../../domain/entities/topic_concept.dart';
import '../../constants/constants.dart';
import '../../utils/text_utils.dart';
import '../platform/logger_service.dart';
import 'exam_attachment_service.dart';
import 'exam_file_service.dart';

/// Extracts content from exam attachments and merges into exam context fields.
///
/// Reuses [ExamFileService.extractTopicsFromFile] for the heavy lifting,
/// then merges results into the exam's existing context fields.
class AttachmentContextExtractor {
  final ExamFileService _examFileService;
  final IExamAttachmentService _attachmentService;

  AttachmentContextExtractor({
    required ExamFileService examFileService,
    required IExamAttachmentService attachmentService,
  })  : _examFileService = examFileService,
        _attachmentService = attachmentService;

  /// Process all pending attachments on [exam], extract content, merge into exam.
  ///
  /// Returns enriched exam with updated context fields and attachment statuses.
  Future<Exam> processNewAttachments(Exam exam, String language) async {
    if (!exam.hasAttachments) return exam;

    final attachments = List<ExamAttachment>.from(exam.attachments!);
    var enrichedExam = exam;

    for (var i = 0; i < attachments.length; i++) {
      final attachment = attachments[i];
      if (attachment.extractionStatus != AttachmentExtractionStatus.pending) {
        continue;
      }

      // Mark as extracting
      attachments[i] = attachment.copyWith(
        extractionStatus: AttachmentExtractionStatus.extracting,
      );

      try {
        final result = await extractFromAttachment(attachment, language);

        if (result != null && result.isValid) {
          enrichedExam = mergeIntoExam(enrichedExam, result);
          attachments[i] = attachment.copyWith(
            extractionStatus: AttachmentExtractionStatus.completed,
          );
          logger.info(
            'Extracted context from attachment: ${attachment.fileName}',
            tag: 'AttachmentContextExtractor',
          );
        } else {
          attachments[i] = attachment.copyWith(
            extractionStatus: AttachmentExtractionStatus.failed,
          );
          logger.warning(
            'Failed to extract from attachment: ${attachment.fileName}',
            tag: 'AttachmentContextExtractor',
          );
        }
      } catch (e, stackTrace) {
        attachments[i] = attachment.copyWith(
          extractionStatus: AttachmentExtractionStatus.failed,
        );
        logger.error(
          'Error extracting from attachment: ${attachment.fileName}',
          tag: 'AttachmentContextExtractor',
          error: e,
          stackTrace: stackTrace,
        );
      }
    }

    return enrichedExam.copyWith(attachments: attachments);
  }

  /// Reset all failed attachments to pending and re-process them.
  ///
  /// Returns enriched exam with updated context fields and attachment statuses.
  Future<Exam> retryFailedAttachments(Exam exam, String language) async {
    if (!exam.hasAttachments) return exam;

    final resetAttachments = exam.attachments!.map((a) {
      if (a.extractionStatus == AttachmentExtractionStatus.failed) {
        return a.copyWith(
            extractionStatus: AttachmentExtractionStatus.pending);
      }
      return a;
    }).toList();

    return processNewAttachments(
      exam.copyWith(attachments: resetAttachments),
      language,
    );
  }

  /// Extract content from a single attachment file.
  Future<ExamExtractionResult?> extractFromAttachment(
    ExamAttachment attachment,
    String language,
  ) async {
    final file = _attachmentService.getAttachmentFile(attachment.storagePath);
    if (!file.existsSync()) {
      logger.warning(
        'Attachment file not found: ${attachment.storagePath}',
        tag: 'AttachmentContextExtractor',
      );
      return null;
    }

    return _examFileService.extractTopicsFromFile(file, language);
  }

  /// Merge extraction result into existing exam context fields.
  ///
  /// - `documentContext`: concatenated with separator, capped at 2500 chars
  /// - `keyConcepts`: union, deduplicated by name|parentTopic
  /// - `topicTerminology`: merge maps, union values per topic
  /// - `difficultyIndicators`: average technicalDepth, union prerequisites
  Exam mergeIntoExam(Exam exam, ExamExtractionResult result) {
    // Merge documentContext
    String? mergedContext = exam.documentContext;
    if (result.studyContext != null && result.studyContext!.isNotEmpty) {
      if (mergedContext != null && mergedContext.isNotEmpty) {
        mergedContext = '$mergedContext\n---\n${result.studyContext}';
      } else {
        mergedContext = result.studyContext;
      }
      if (mergedContext!.length > 4000) {
        mergedContext = TextUtils.truncateAtSentence(mergedContext, 4000);
      }
    }

    // Merge keyConcepts (deduplicate by name|parentTopic)
    List<TopicConcept>? mergedConcepts = exam.keyConcepts;
    if (result.keyConcepts != null && result.keyConcepts!.isNotEmpty) {
      final existing = List<TopicConcept>.from(mergedConcepts ?? []);
      final seen = <String>{
        for (final c in existing)
          '${c.name.toLowerCase()}|${c.parentTopic.toLowerCase()}',
      };
      for (final concept in result.keyConcepts!) {
        final key =
            '${concept.name.toLowerCase()}|${concept.parentTopic.toLowerCase()}';
        if (seen.add(key)) {
          existing.add(concept);
        }
      }
      mergedConcepts = existing;
    }

    // Merge topicTerminology
    Map<String, List<String>>? mergedTerminology = exam.topicTerminology;
    if (result.topicTerminology != null &&
        result.topicTerminology!.isNotEmpty) {
      final merged =
          Map<String, List<String>>.from(mergedTerminology ?? {});
      for (final entry in result.topicTerminology!.entries) {
        final existing = List<String>.from(merged[entry.key] ?? []);
        final existingLower = existing.map((e) => e.toLowerCase()).toSet();
        for (final term in entry.value) {
          if (existingLower.add(term.toLowerCase())) {
            existing.add(term);
          }
        }
        merged[entry.key] = existing;
      }
      mergedTerminology = merged;
    }

    // Merge difficultyIndicators
    DifficultyIndicators? mergedDifficulty = exam.difficultyIndicators;
    if (result.difficultyIndicators != null) {
      if (mergedDifficulty != null) {
        final avgDepth =
            (mergedDifficulty.technicalDepth +
                    result.difficultyIndicators!.technicalDepth) ~/
                2;
        final prereqs = <String>{
          ...mergedDifficulty.prerequisiteKnowledge,
          ...result.difficultyIndicators!.prerequisiteKnowledge,
        };
        final markers = <String>{
          ...mergedDifficulty.complexityMarkers,
          ...result.difficultyIndicators!.complexityMarkers,
        };
        mergedDifficulty = DifficultyIndicators(
          technicalDepth: avgDepth,
          prerequisiteKnowledge: prereqs.toList(),
          complexityMarkers: markers.toList(),
        );
      } else {
        mergedDifficulty = result.difficultyIndicators;
      }
    }

    // Merge testableTopics (deduplicate case-insensitively, cap at 10)
    List<String>? mergedTestable = exam.testableTopics;
    if (result.testableTopics != null && result.testableTopics!.isNotEmpty) {
      final existing = List<String>.from(mergedTestable ?? []);
      final seenLower = existing.map((t) => t.toLowerCase()).toSet();
      for (final topic in result.testableTopics!) {
        final trimmed = topic.trim();
        if (trimmed.isNotEmpty &&
            seenLower.add(trimmed.toLowerCase()) &&
            existing.length < 10) {
          existing.add(trimmed);
        }
      }
      mergedTestable = existing;
    }

    // Merge extracted topics into subtopics (deduplicate, cap at max)
    List<String> mergedSubtopics = List<String>.from(exam.subtopics);
    if (result.topics.isNotEmpty) {
      final existingLower =
          mergedSubtopics.map((t) => t.toLowerCase()).toSet();
      for (final topic in result.topics) {
        final trimmed = topic.trim();
        if (trimmed.isNotEmpty &&
            existingLower.add(trimmed.toLowerCase()) &&
            mergedSubtopics.length < AppConstants.maxTopicsPerSession) {
          mergedSubtopics.add(trimmed);
        }
      }
    }

    return exam.copyWith(
      subtopics: mergedSubtopics,
      documentContext: mergedContext,
      keyConcepts: mergedConcepts,
      topicTerminology: mergedTerminology,
      difficultyIndicators: mergedDifficulty,
      testableTopics: mergedTestable,
    );
  }
}
