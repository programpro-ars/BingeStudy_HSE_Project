import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_router.dart';
import '../../core/app_theme.dart';
import '../../core/providers/bridge_providers.dart';
import '../../core/providers/nav_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/utils/responsive_utils.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../domain/entities/exam.dart';
import '../../domain/entities/exam_attachment.dart';
import '../models/exam_card_data.dart';
import '../utils/safe_state_mixin.dart';
import '../widgets/cards/exam_card.dart';
import '../widgets/sheets/delete_confirmation_sheet.dart';

class ExamsPage extends ConsumerStatefulWidget {
  const ExamsPage({super.key});

  @override
  ConsumerState<ExamsPage> createState() => _ExamsPageState();
}

class _ExamsPageState extends ConsumerState<ExamsPage>
    with SafeStateMixin {
  SettingsStateNotifier get _sn => ref.read(settingsProvider.notifier);
  List<Exam> _exams = [];
  bool _isLoading = true;
  String? _expandedExamId;
  final Map<String, ExamCardData> _cardDataCache = {};

  @override
  void initState() {
    super.initState();
    _loadExams();
  }

  void _loadExams() {
    // Services already initialized in main.dart - just refresh the exam list
    _cardDataCache.clear();
    safeSetState(() {
      _exams = ref.read(examServiceProvider).getAllExams();
      _isLoading = false;
    });
  }

  ExamCardData _buildCardData(Exam exam) {
    final cached = _cardDataCache[exam.id];
    if (cached != null) return cached;

    final examService = ref.read(examServiceProvider);
    final srsService = ref.read(srsServiceProvider);

    var prep = examService.getExamPreparedness(exam.id);
    if (prep.isNaN) prep = 0.0;

    final subtopicPrep = <String, double>{};
    for (final topic in exam.subtopics) {
      subtopicPrep[topic] = examService.getSubtopicPreparedness(topic);
    }

    final data = ExamCardData(
      preparedness: prep,
      subtopicPreparedness: subtopicPrep,
      srsDueCount: srsService.getDueCount(examId: exam.id),
      srsOverdueCount: srsService.getOverdueCount(examId: exam.id),
      srsTotalCards: srsService.getCardsForExam(exam.id).length,
    );
    _cardDataCache[exam.id] = data;
    return data;
  }

  void _toggleExpand(String examId) {
    setState(() {
      _expandedExamId = _expandedExamId == examId ? null : examId;
    });
  }

  Future<void> _showExamForm({Exam? existingExam}) async {
    ref.read(navBarVisibleProvider.notifier).set(false);
    final result = await context.push<bool>(
      AppRoutes.examForm,
      extra: existingExam,
    );
    if (!mounted) return;
    ref.read(navBarVisibleProvider.notifier).set(true);
    if (result == true) {
      _loadExams();
    }
  }

  void _startStudy(Exam exam) {
    ref.read(navBarVisibleProvider.notifier).set(false);

    context.push(
      AppRoutes.study,
      extra: StudyRouteExtra(examContext: exam),
    ).then((_) {
      if (!mounted) return;
      ref.read(navBarVisibleProvider.notifier).set(true);
      _loadExams();
    });
  }

  Future<void> _deleteExam(Exam exam) async {
    final confirmed = await DeleteConfirmationSheet.show(
      context: context,
      title: _sn.t('delete_exam'),
      message: _sn.t('delete_exam_confirm'),
      cancelLabel: _sn.t('cancel'),
      confirmLabel: _sn.t('delete'),
    );

    if (!confirmed) return;

    try {
      await ref.read(examServiceProvider).deleteExam(exam.id);
      // Clean up attachment files from disk
      await ref.read(examAttachmentServiceProvider).removeAllAttachments(exam.id);
      safeSetState(() {
        if (_expandedExamId == exam.id) {
          _expandedExamId = null;
        }
      });
      _loadExams();
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showError(context, _sn.t('error_delete_exam'));
      }
    }
  }

  Future<void> _retryExtraction(Exam exam) async {
    try {
      final extractor = ref.read(attachmentContextExtractorProvider);
      final language = ref.read(settingsProvider).language;
      final enrichedExam =
          await extractor.retryFailedAttachments(exam, language);
      await ref.read(examServiceProvider).updateExam(enrichedExam);
      _loadExams();
      if (mounted) {
        SnackBarHelper.showSuccess(context, _sn.t('extraction_retry_success'));
      }
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showError(context, _sn.t('extraction_retry_failed'));
      }
    }
  }

  Future<void> _onReorder(int oldIndex, int newIndex) async {
    ref.read(hapticServiceProvider).buttonTap();
    await ref.read(examServiceProvider).reorderExam(oldIndex, newIndex);
    _loadExams();
  }

  void _startReview(Exam exam) {
    ref.read(navBarVisibleProvider.notifier).set(false);

    context.push(
      AppRoutes.review,
      extra: ReviewRouteExtra(examId: exam.id),
    ).then((_) {
      if (!mounted) return;
      ref.read(navBarVisibleProvider.notifier).set(true);
      _cardDataCache.clear(); // Due counts may have changed globally
      safeSetState(); // Refresh to update due counts
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(settingsProvider.select((s) => s.language)); // Rebuild on language change only
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                  color: AppTheme.textPrimary.withValues(alpha: 0.5)))
          : _exams.isEmpty
              ? SafeArea(
                  child: _ExamsEmptyState(
                  t: _sn.t,
                  onCreateExam: _showExamForm,
                ))
              : _buildExamList(),
    );
  }

  Widget _buildExamList() {
    final topPadding = MediaQuery.of(context).padding.top;
    return CustomScrollView(
      slivers: [
        // Safe area top spacing
        SliverToBoxAdapter(
          child: SizedBox(height: topPadding + 16),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildHeader(),
          ),
        ),
        // Exam list
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverReorderableList(
            itemCount: _exams.length,
            onReorder: _onReorder,
            itemBuilder: (context, index) {
              final exam = _exams[index];
              return ReorderableDelayedDragStartListener(
                key: Key(exam.id),
                index: index,
                child: ExamCard(
                  exam: exam,
                  data: _buildCardData(exam),
                  isExpanded: _expandedExamId == exam.id,
                  onTap: () => _toggleExpand(exam.id),
                  onStudy: () => _startStudy(exam),
                  onEdit: () => _showExamForm(existingExam: exam),
                  onDelete: () => _deleteExam(exam),
                  onReview: () => _startReview(exam),
                  onRetryExtraction: exam.hasAttachments &&
                          exam.attachments!.any((a) =>
                              a.extractionStatus ==
                              AttachmentExtractionStatus.failed)
                      ? () => _retryExtraction(exam)
                      : null,
                  t: _sn.t,
                ),
              );
            },
          ),
        ),
        // Add Exam button below last card
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GestureDetector(
              onTap: _showExamForm,
              child: Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      CupertinoIcons.add,
                      color: AppTheme.textDisabled,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _sn.t('add_exam'),
                      style: TextStyle(
                        color: AppTheme.textDisabled,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(
          child: SizedBox(height: 140),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_sn.t('nav_exams'), style: AppTheme.headingLarge),
          Text(
            '${_exams.length} ${_exams.length == 1 ? _sn.t('exam_singular') : _sn.t('exam_plural')}',
            style: AppTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _ExamsEmptyState extends StatelessWidget {
  final String Function(String) t;
  final VoidCallback onCreateExam;

  const _ExamsEmptyState({
    required this.t,
    required this.onCreateExam,
  });

  @override
  Widget build(BuildContext context) {
    final viewPadding = MediaQuery.of(context).viewPadding;
    final navHeight = ResponsiveUtils.navBarHeight(context);
    return SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: viewPadding.top + 32,
          bottom: viewPadding.bottom + navHeight + 32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/images/exams_empty.png',
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              decoration: BoxDecoration(
                color: AppTheme.overlay.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                border: Border.all(
                  color: AppTheme.overlay.withValues(alpha: 0.08),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    t('no_exams'),
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    t('no_exams_desc'),
                    style: TextStyle(
                      color: AppTheme.textDisabled,
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: onCreateExam,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 11),
                      decoration: BoxDecoration(
                        color:
                            AppTheme.primaryPurple.withValues(alpha: 0.12),
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusFull),
                        border: Border.all(
                          color: AppTheme.primaryPurple
                              .withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            CupertinoIcons.add,
                            color: AppTheme.primaryPurple,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            t('create_exam'),
                            style: TextStyle(
                              color: AppTheme.primaryPurple,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
    );
  }
}
