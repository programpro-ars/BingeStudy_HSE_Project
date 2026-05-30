import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/app_router.dart';
import '../../../core/app_theme.dart';
import '../../../core/providers/bridge_providers.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/services/platform/haptic_service.dart';
import '../../../core/utils/snackbar_helper.dart';
import '../../utils/safe_state_mixin.dart';
import '../../widgets/settings/goal_picker_sheet.dart';
import '../../widgets/settings/hour_picker_sheet.dart';
import '../../widgets/settings/language_picker.dart';
import '../../widgets/settings/settings_widgets.dart';
import '../../widgets/settings/theme_picker_sheet.dart';
import '../../widgets/shared/app_bottom_sheet.dart';
import '../../widgets/sheets/delete_confirmation_sheet.dart';

part 'settings_account_actions.dart';
part 'settings_preferences.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  static void show(BuildContext context, {IHapticService? haptics}) {
    haptics?.buttonTap();
    context.push(AppRoutes.settings);
  }

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage>
    with SafeStateMixin, _SettingsPreferencesMixin, _SettingsAccountActionsMixin {
  SettingsStateNotifier get sn => ref.read(settingsProvider.notifier);

  // Notification preferences
  late bool notificationsEnabled;
  late int reminderHour;
  bool? hasSystemPermission;

  // Cache management
  int? cachedCount;
  bool clearingCache = false;

  @override
  void initState() {
    super.initState();

    final notifications = ref.read(notificationServiceProvider);
    final notifPrefs = notifications.preferences;
    notificationsEnabled = notifPrefs.examReminders ||
        notifPrefs.streakReminders ||
        notifPrefs.dailyChallengeReminders ||
        notifPrefs.reviewReminders;
    reminderHour = notifPrefs.streakReminderHour;
    checkNotificationPermission();

    loadCacheStats();
  }

  String t(String key) => sn.t(key);

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 8,
                  bottom: bottomPadding + 32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildGeneralSection(),
                    const SizedBox(height: 24),
                    buildAppSection(settings),
                    const SizedBox(height: 24),
                    buildNotificationSection(),
                    const SizedBox(height: 24),
                    buildDangerSection(),
                    const SizedBox(height: 32),
                    _buildVersionLabel(),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              ref.read(hapticServiceProvider).buttonTap();
              Navigator.of(context).pop();
            },
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.withOpacity(AppTheme.textPrimary, 0.06),
                borderRadius: AppTheme.borderRadiusMedium,
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: AppTheme.textTertiary,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            t('settings'),
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVersionLabel() {
    return Center(
      child: Text(
        'Binge Study',
        style: TextStyle(
          color: AppTheme.textDisabled.withValues(alpha: 0.5),
          fontSize: 12,
        ),
      ),
    );
  }
}
