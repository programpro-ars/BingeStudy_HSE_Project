/// Abstract interface for analytics tracking.
abstract class IAnalyticsService {
  void track(String eventName, [Map<String, dynamic>? properties]);
  void flush();
  void identify(String distinctId);
  void reset();
  void trackStudySessionCompleted({
    required String topic,
    required String difficulty,
    required int totalQuestions,
    required int correctAnswers,
    required double accuracy,
  });
  void trackOnboardingCompleted({String? language});
  void trackExamCreated({
    required String examName,
    required int topicCount,
  });
  void trackDocumentUploaded({
    required String fileType,
  });
  void trackSignedIn({required String provider});
  void trackSignedUp({required String provider});

  // Lifecycle
  Future<void> init();
}

/// No-op analytics service. All methods are intentionally empty.
class AnalyticsService implements IAnalyticsService {
  @override
  Future<void> init() async {}
  @override
  void track(String eventName, [Map<String, dynamic>? properties]) {}
  @override
  void flush() {}
  @override
  void identify(String distinctId) {}
  @override
  void reset() {}
  @override
  void trackStudySessionCompleted({
    required String topic,
    required String difficulty,
    required int totalQuestions,
    required int correctAnswers,
    required double accuracy,
  }) {}
  @override
  void trackOnboardingCompleted({String? language}) {}
  @override
  void trackExamCreated({
    required String examName,
    required int topicCount,
  }) {}
  @override
  void trackDocumentUploaded({
    required String fileType,
  }) {}
  @override
  void trackSignedIn({required String provider}) {}
  @override
  void trackSignedUp({required String provider}) {}
}
