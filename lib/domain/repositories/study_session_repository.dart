import '../entities/study_session_question.dart';

abstract class StudySessionRepository {
  Future<List<StudySessionQuestion>> generateStudySession(String prompt, {bool useThinking = false});
  Future<List<StudySessionQuestion>> generateHookQuestions(String prompt);
  Future<String> getSolution(String question, String answer, String language);

  Future<List<Map<String, dynamic>>> analyzeStudySession(String topic,
      List<StudySessionQuestion> questions, List<int> userAnswers);

  /// Evict a cached study session response (e.g. after detecting off-topic questions).
  Future<void> invalidateSession(String prompt);
}
