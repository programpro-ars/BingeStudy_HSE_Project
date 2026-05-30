import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/gemini/gemini_data_source.dart';
import '../../data/study_session_repository_impl.dart';
import '../../domain/repositories/gemini_repository.dart';
import '../../domain/usecases/analyze_study_session_usecase.dart';
import '../../domain/usecases/generate_solution_usecase.dart';
import '../../domain/usecases/generate_study_session_usecase.dart';
import 'bridge_providers.dart';

/// Data layer providers
final geminiDataSourceProvider = Provider<IGeminiDataSource>((ref) {
  return GeminiDataSource(
    geminiCache: ref.read(geminiCacheServiceProvider),
    connectivity: ref.read(connectivityServiceProvider),
  );
});

final studySessionRepositoryProvider = Provider<StudySessionRepositoryImpl>((ref) {
  return StudySessionRepositoryImpl(
    ref.read(geminiDataSourceProvider),
    ref.read(geminiCacheServiceProvider),
  );
});

/// Use case providers — replaces manual _AppDependencies wiring in main.dart
final generateStudySessionProvider = Provider<GenerateStudySessionUseCase>((ref) {
  return GenerateStudySessionUseCase(ref.read(studySessionRepositoryProvider));
});

final generateSolutionProvider = Provider<GenerateSolutionUseCase>((ref) {
  return GenerateSolutionUseCase(ref.read(studySessionRepositoryProvider));
});

final analyzeStudySessionProvider = Provider<AnalyzeStudySessionUseCase>((ref) {
  return AnalyzeStudySessionUseCase(ref.read(studySessionRepositoryProvider));
});
