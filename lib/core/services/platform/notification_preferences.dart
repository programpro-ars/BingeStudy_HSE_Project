/// User preferences for notifications
class NotificationPreferences {
  bool examReminders;
  bool streakReminders;
  bool dailyChallengeReminders;
  bool reviewReminders;
  int streakReminderHour; // 0-23, default 19 (7 PM)
  int dailyChallengeHour; // 0-23, default 10 (10 AM)
  int reviewReminderHour; // 0-23, default 18 (6 PM)
  String language; // Language code for notification text

  NotificationPreferences({
    this.examReminders = true,
    this.streakReminders = true,
    this.dailyChallengeReminders = true,
    this.reviewReminders = true,
    this.streakReminderHour = 19,
    this.dailyChallengeHour = 10,
    this.reviewReminderHour = 18,
    this.language = 'en',
  });

  Map<String, dynamic> toJson() => {
        'examReminders': examReminders,
        'streakReminders': streakReminders,
        'dailyChallengeReminders': dailyChallengeReminders,
        'reviewReminders': reviewReminders,
        'streakReminderHour': streakReminderHour,
        'dailyChallengeHour': dailyChallengeHour,
        'reviewReminderHour': reviewReminderHour,
        'language': language,
      };

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) =>
      NotificationPreferences(
        examReminders: json['examReminders'] ?? true,
        streakReminders: json['streakReminders'] ?? true,
        dailyChallengeReminders: json['dailyChallengeReminders'] ?? true,
        reviewReminders: json['reviewReminders'] ?? true,
        streakReminderHour: (json['streakReminderHour'] as num?)?.toInt() ?? 19,
        dailyChallengeHour: (json['dailyChallengeHour'] as num?)?.toInt() ?? 10,
        reviewReminderHour: (json['reviewReminderHour'] as num?)?.toInt() ?? 18,
        language: json['language'] ?? 'en',
      );
}
