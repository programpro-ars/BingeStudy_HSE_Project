import 'dart:io';
import 'dart:typed_data';

abstract class IGeminiDataSource {
  Future<String> generateStudySession(String prompt, {bool useThinking = false});

  Future<String> generateHookQuestions(String prompt);

  Future<String> generateText(String prompt);

  Future<String> extractExamTopics(
      Uint8List fileBytes, String mimeType, String language);

  Future<String> extractExamTopicsFromText(
      String documentText, String language);

  Future<String> extractExamTopicsFromFile(File file, String language);

  Future<List<String>> generateTopicsForExam(
      String examName, String language);
}
