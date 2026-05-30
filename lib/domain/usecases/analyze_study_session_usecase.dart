import '../entities/study_session_question.dart';
import '../repositories/study_session_repository.dart';

class AnalyzeStudySessionUseCase {
  final StudySessionRepository repository;

  AnalyzeStudySessionUseCase(this.repository);

  Future<List<Map<String, dynamic>>> call(String topic,
      List<StudySessionQuestion> questions, List<int> userAnswers) {
    return repository.analyzeStudySession(topic, questions, userAnswers);
  }
}
