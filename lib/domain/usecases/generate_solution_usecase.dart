import '../repositories/study_session_repository.dart';

class GenerateSolutionUseCase {
  final StudySessionRepository repository;

  GenerateSolutionUseCase(this.repository);

  Future<String> call(String question, String answer, String language) {
    return repository.getSolution(question, answer, language);
  }
}
