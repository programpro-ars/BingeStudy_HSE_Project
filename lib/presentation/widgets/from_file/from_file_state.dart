import '../../../domain/entities/exam.dart';

/// Result returned from the FromFileDialog.
class FromFileResult {
  final List<String> topics;
  final Exam? createdExam;
  final bool startStudySession;

  const FromFileResult({
    required this.topics,
    this.createdExam,
    this.startStudySession = false,
  });
}

/// State of the from-file dialog flow.
enum FromFileDialogState {
  initial,
  picking,
  extracting,
  results,
  error,
}
