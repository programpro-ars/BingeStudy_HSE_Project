import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/exam/attachment_context_extractor.dart';
import '../../services/exam/exam_attachment_service.dart';
import '../../services/exam/exam_facade.dart';
import '../../services/exam/pdf_text_extractor_service.dart';
import '../../services/exam/question_history_service.dart';
import '../usecase_providers.dart';
import 'platform_providers.dart';

// ═══════════════════════════════════════════════════════════════════
// Exam — exam service, roadmaps, adaptive difficulty, facade
// ═══════════════════════════════════════════════════════════════════

final adaptiveDifficultyServiceProvider =
    Provider<IAdaptiveDifficultyService>((ref) => AdaptiveDifficultyService());

final roadmapServiceProvider =
    Provider<IRoadmapService>((ref) => RoadmapService());

final examServiceProvider =
    Provider<IExamService>((ref) => ExamService(
          adaptiveDifficultyService:
              ref.read(adaptiveDifficultyServiceProvider),
          notificationService: ref.read(notificationServiceProvider),
        ));

final roadmapProgressServiceProvider =
    Provider<IRoadmapProgressService>((ref) => RoadmapProgressService());

final pdfTextExtractorServiceProvider =
    Provider<IPdfTextExtractorService>((ref) => PdfTextExtractorService());

final examAttachmentServiceProvider =
    Provider<IExamAttachmentService>((ref) => ExamAttachmentService());

final examFileServiceProvider =
    Provider<ExamFileService>((ref) => ExamFileService(
          ref.read(geminiDataSourceProvider),
          examService: ref.read(examServiceProvider),
          pdfExtractor: ref.read(pdfTextExtractorServiceProvider),
        ));

final attachmentContextExtractorProvider =
    Provider<AttachmentContextExtractor>((ref) => AttachmentContextExtractor(
          examFileService: ref.read(examFileServiceProvider),
          attachmentService: ref.read(examAttachmentServiceProvider),
        ));

final questionHistoryServiceProvider =
    Provider<IQuestionHistoryService>((ref) => QuestionHistoryService());

final examFacadeProvider =
    Provider<IExamFacade>((ref) => ExamFacade(
          exams: ref.read(examServiceProvider),
          roadmaps: ref.read(roadmapServiceProvider),
          roadmapProgress: ref.read(roadmapProgressServiceProvider),
          adaptive: ref.read(adaptiveDifficultyServiceProvider),
          analytics: ref.read(analyticsServiceProvider),
        ));
