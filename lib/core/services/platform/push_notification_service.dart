/// Abstract interface for push notification management (FCM).
abstract class IPushNotificationService {
  Future<void> init();
  void dispose();
  Future<void> subscribeToTopics(String languageCode);
  Future<void> updateLanguageTopic(String oldLanguage, String newLanguage);
  void setOnMessageOpenedHandler(void Function(String payload)? handler);
  String? consumePendingPayload();
}

/// Local MVP stub — FCM has been removed. All methods are no-ops.
class PushNotificationService implements IPushNotificationService {
  PushNotificationService();

  @override
  Future<void> init() async {}

  @override
  void dispose() {}

  @override
  Future<void> subscribeToTopics(String languageCode) async {}

  @override
  Future<void> updateLanguageTopic(
      String oldLanguage, String newLanguage) async {}

  @override
  void setOnMessageOpenedHandler(void Function(String payload)? handler) {}

  @override
  String? consumePendingPayload() => null;
}
