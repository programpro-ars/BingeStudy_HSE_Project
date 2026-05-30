part of 'settings_page.dart';

mixin _SettingsPreferencesMixin on ConsumerState<SettingsPage> {
  // These are defined on _SettingsPageState and accessed via cast.
  _SettingsPageState get _self => this as _SettingsPageState;

  // ── Toggle handlers ──

  void handleSoundToggle() {
    _self.sn.setSoundEnabled(!_self.sn.soundEnabled);
  }

  void handleHapticsToggle() {
    _self.sn.setHapticsEnabled(!_self.sn.hapticsEnabled);
  }

  Future<void> checkNotificationPermission() async {
    final hasPermission =
        await ref.read(notificationServiceProvider).hasPermissions();
    if (mounted) {
      setState(() => _self.hasSystemPermission = hasPermission);
    }
  }

  Future<void> handleNotificationsToggle() async {
    final notifications = ref.read(notificationServiceProvider);
    setState(() => _self.notificationsEnabled = !_self.notificationsEnabled);
    await notifications.setExamRemindersEnabled(_self.notificationsEnabled);
    await notifications.setStreakRemindersEnabled(_self.notificationsEnabled);
    await notifications
        .setDailyChallengeRemindersEnabled(_self.notificationsEnabled);
    await notifications.setReviewRemindersEnabled(_self.notificationsEnabled);
    if (_self.notificationsEnabled) {
      await notifications.rescheduleAllExamReminders(
          ref.read(examServiceProvider).getAllExams());
    }
    checkNotificationPermission();
  }

  Future<void> handleReminderTimeChange() async {
    final hour = await _showHourPicker(_self.reminderHour);
    if (hour == null) return;
    setState(() => _self.reminderHour = hour);
    final notifications = ref.read(notificationServiceProvider);
    await notifications.setStreakReminderHour(hour);
    await notifications.setDailyChallengeHour(hour);
    await notifications.setReviewReminderHour(hour);
  }

  Future<int?> _showHourPicker(int currentHour) async {
    ref.read(hapticServiceProvider).buttonTap();
    return showAppBottomSheet<int>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (ctx) => HourPickerSheet(
        currentHour: currentHour,
        formatHour: formatHour,
        t: _self.t,
      ),
    );
  }

  String formatHour(int hour) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '$displayHour:00 $period';
  }

  Future<void> handleTextScaleChanged(double scale) async {
    await _self.sn.setTextScale(scale);
  }

  void handleLanguageSelected(String lang) {
    _self.sn.setLanguage(lang);
  }

  Future<void> showGoalPicker() async {
    ref.read(hapticServiceProvider).buttonTap();
    final result = await showAppBottomSheet<int>(
      context: context,
      builder: (ctx) => GoalPickerSheet(
        currentGoal: _self.sn.dailyQuestionsGoal,
        t: _self.sn.t,
      ),
    );
    if (result != null && mounted) {
      await _self.sn.setDailyQuestionsGoal(result);
    }
  }

  Future<void> showThemePicker() async {
    ref.read(hapticServiceProvider).buttonTap();
    final result = await showAppBottomSheet<String>(
      context: context,
      builder: (ctx) => ThemePickerSheet(
        currentMode: _self.sn.themeMode,
        t: _self.sn.t,
      ),
    );
    if (result != null && mounted) {
      await _self.sn.setThemeMode(result);
    }
  }

  // ── Section builders ──

  Widget buildGeneralSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsSectionLabel(_self.t('settings')),
        SettingsSectionCard(
          children: [
            LanguagePicker(
              currentLanguage: _self.sn.language,
              onLanguageSelected: handleLanguageSelected,
            ),
            const SettingsDivider(),
            SettingsTapItem(
              icon: Icons.flag_rounded,
              label: _self.t('daily_goal'),
              trailing: Text(
                _self
                    .t('goal_questions_per_day')
                    .replaceAll('{n}', _self.sn.dailyQuestionsGoal.toString()),
                style: TextStyle(color: AppTheme.textDisabled, fontSize: 13),
              ),
              onTap: showGoalPicker,
            ),
          ],
        ),
      ],
    );
  }

  Widget buildAppSection(SettingsState settings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsSectionLabel(_self.t('app_section')),
        SettingsSectionCard(
          children: [
            SettingsTapItem(
              icon: Icons.dark_mode_rounded,
              label: _self.t('theme_mode'),
              trailing: Text(
                _self.t('theme_${_self.sn.themeMode}'),
                style: TextStyle(color: AppTheme.textDisabled, fontSize: 13),
              ),
              onTap: showThemePicker,
            ),
            const SettingsDivider(),
            SettingsToggleItem(
              icon: Icons.volume_up_rounded,
              label: _self.t('sound'),
              isEnabled: settings.soundEnabled,
              onToggle: handleSoundToggle,
            ),
            const SettingsDivider(),
            SettingsToggleItem(
              icon: Icons.vibration_rounded,
              label: _self.t('haptics'),
              isEnabled: settings.hapticsEnabled,
              onToggle: handleHapticsToggle,
            ),
            const SettingsDivider(),
            SettingsSliderItem(
              icon: Icons.text_fields_rounded,
              label: _self.t('text_scale'),
              value: _self.sn.textScale,
              onChanged: handleTextScaleChanged,
            ),
          ],
        ),
      ],
    );
  }

  Widget buildNotificationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsSectionLabel(_self.t('reminders')),
        SettingsSectionCard(
          children: [
            if (_self.hasSystemPermission == false) buildPermissionWarning(),
            SettingsToggleItem(
              icon: Icons.notifications_rounded,
              label: _self.t('notifications'),
              isEnabled: _self.notificationsEnabled,
              onToggle: handleNotificationsToggle,
            ),
            const SettingsDivider(),
            SettingsTapItem(
              icon: Icons.access_time_rounded,
              label: _self.t('notification_time'),
              trailing: Text(
                formatHour(_self.reminderHour),
                style: TextStyle(color: AppTheme.textDisabled, fontSize: 13),
              ),
              onTap: handleReminderTimeChange,
            ),
          ],
        ),
      ],
    );
  }

  Widget buildPermissionWarning() {
    return GestureDetector(
      onTap: () async {
        await ref.read(notificationServiceProvider).requestPermissions();
        checkNotificationPermission();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        margin: const EdgeInsets.only(bottom: 4),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded,
                color: Colors.orange.shade300, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _self.t('notifications_off_system'),
                style: TextStyle(
                  color: Colors.orange.shade300,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
