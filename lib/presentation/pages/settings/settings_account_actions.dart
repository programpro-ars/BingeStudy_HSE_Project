part of 'settings_page.dart';

mixin _SettingsAccountActionsMixin on ConsumerState<SettingsPage> {
  _SettingsPageState get _self => this as _SettingsPageState;

  void showToast(String message, {required bool isSuccess}) {
    if (isSuccess) {
      SnackBarHelper.showSuccess(context, message);
    } else {
      SnackBarHelper.showInfo(context, message);
    }
  }

  Future<void> handleClearCache() async {
    if (_self.clearingCache) return;
    ref.read(hapticServiceProvider).buttonTap();

    final confirmed = await DeleteConfirmationSheet.show(
      context: context,
      title: _self.t('clear_cache'),
      message: _self.t('clear_cache_confirm'),
      cancelLabel: _self.t('cancel'),
      confirmLabel: _self.t('clear'),
    );
    if (!confirmed || !mounted) return;

    setState(() => _self.clearingCache = true);
    await ref.read(geminiCacheServiceProvider).clearAll();
    if (mounted) {
      setState(() {
        _self.cachedCount = 0;
        _self.clearingCache = false;
      });
      showToast(_self.t('cache_cleared'), isSuccess: true);
    }
  }

  Future<void> loadCacheStats() async {
    final stats = await ref.read(geminiCacheServiceProvider).getStats();
    if (mounted) {
      setState(() => _self.cachedCount = stats['total'] ?? 0);
    }
  }

  Widget buildDangerSection() {
    final countText = _self.cachedCount != null
        ? _self
            .t('cached_questions_count')
            .replaceAll('{n}', _self.cachedCount.toString())
        : '...';

    return SettingsSectionCard(
      children: [
        SettingsTapItem(
          icon: Icons.cached_rounded,
          label: _self.t('clear_cache'),
          trailing: _self.clearingCache
              ? const SettingsSpinner()
              : Text(
                  countText,
                  style:
                      TextStyle(color: AppTheme.textDisabled, fontSize: 13),
                ),
          onTap: _self.clearingCache || _self.cachedCount == 0
              ? null
              : handleClearCache,
        ),
      ],
    );
  }
}
