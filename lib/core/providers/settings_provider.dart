import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../localization/translations.dart';
import '../services/config/settings_service.dart';
import '../services/exam/exam_facade.dart';
import '../services/platform/logger_service.dart';
import '../services/platform/platform_facade.dart';
import 'bridge_providers.dart';

part 'settings_provider.freezed.dart';

/// Riverpod-managed settings state.
///
/// Replaces the legacy [SettingsNotifier] singleton. Pages use
/// `ref.watch(settingsProvider)` for reactive rebuilds instead of
/// manual stream subscriptions.
final settingsProvider =
    NotifierProvider<SettingsStateNotifier, SettingsState>(
  SettingsStateNotifier.new,
);

/// Immutable settings state exposed by [settingsProvider].
@freezed
abstract class SettingsState with _$SettingsState {
  const factory SettingsState({
    required String language,
    required bool soundEnabled,
    required bool hapticsEnabled,
    required double textScale,
    required int dailyQuestionsGoal,
    required String themeMode,
  }) = _SettingsState;
}

class SettingsStateNotifier extends Notifier<SettingsState> {
  late final ISettingsService _settings;
  late final ISoundService _sound;
  late final IHapticService _haptics;
  late final IRoadmapService _roadmaps;

  // Serializes setter calls to prevent stale `prev` captures when
  // two setters interleave across await boundaries.
  Completer<void>? _mutationCompleter;

  Future<void Function()> _acquireLock() async {
    while (_mutationCompleter != null && !_mutationCompleter!.isCompleted) {
      await _mutationCompleter!.future;
    }
    final completer = Completer<void>();
    _mutationCompleter = completer;
    return completer.complete;
  }

  @override
  SettingsState build() {
    _settings = ref.watch(settingsServiceProvider);
    // Read (not watch) infrastructure singletons — they don't change,
    // and watching them caused unnecessary rebuilds of all settings consumers.
    _sound = ref.read(soundServiceProvider);
    _haptics = ref.read(hapticServiceProvider);
    _roadmaps = ref.read(roadmapServiceProvider);
    return SettingsState(
      language: _settings.language,
      soundEnabled: _settings.soundEnabled,
      hapticsEnabled: _settings.hapticsEnabled,
      textScale: _settings.textScale,
      dailyQuestionsGoal: _settings.dailyQuestionsGoal,
      themeMode: _settings.themeMode,
    );
  }

  /// Translate a key using the current language.
  String t(String key) => Translations.get(key, state.language);

  // ── Convenience accessors ──

  String get language => state.language;
  bool get soundEnabled => state.soundEnabled;
  bool get hapticsEnabled => state.hapticsEnabled;
  double get textScale => state.textScale;
  int get dailyQuestionsGoal => state.dailyQuestionsGoal;
  String get themeMode => state.themeMode;

  // ── Mutators (persist + notify) ──

  Future<void> setLanguage(String language) async {
    final release = await _acquireLock();
    try {
      final prev = state;
      state = state.copyWith(language: language);
      try {
        await _settings.setLanguage(language);
        try {
          await _roadmaps.setLanguage(language);
        } catch (e) {
          await _settings.setLanguage(prev.language);
          rethrow;
        }
      } catch (e) {
        state = prev;
        rethrow;
      }
    } finally {
      release();
    }
  }

  Future<void> setSoundEnabled(bool enabled) async {
    final release = await _acquireLock();
    try {
      final prev = state;
      state = state.copyWith(soundEnabled: enabled);
      _sound.setEnabled(enabled);
      try {
        await _settings.setSoundEnabled(enabled);
      } catch (e) {
        state = prev;
        _sound.setEnabled(prev.soundEnabled);
        rethrow;
      }
    } finally {
      release();
    }
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    final release = await _acquireLock();
    try {
      final prev = state;
      state = state.copyWith(hapticsEnabled: enabled);
      _haptics.setEnabled(enabled);
      try {
        await _settings.setHapticsEnabled(enabled);
      } catch (e) {
        state = prev;
        _haptics.setEnabled(prev.hapticsEnabled);
        rethrow;
      }
    } finally {
      release();
    }
  }

  Future<void> setTextScale(double scale) async {
    final release = await _acquireLock();
    try {
      final prev = state;
      state = state.copyWith(textScale: scale);
      try {
        await _settings.setTextScale(scale);
      } catch (e) {
        state = prev;
        rethrow;
      }
    } finally {
      release();
    }
  }

  Future<void> setDailyQuestionsGoal(int goal) async {
    final release = await _acquireLock();
    try {
      final prev = state;
      state = state.copyWith(dailyQuestionsGoal: goal);
      try {
        await _settings.setDailyQuestionsGoal(goal);
      } catch (e) {
        state = prev;
        rethrow;
      }
    } finally {
      release();
    }
  }

  Future<void> setThemeMode(String mode) async {
    final release = await _acquireLock();
    try {
      final prev = state;
      state = state.copyWith(themeMode: mode);
      try {
        await _settings.setThemeMode(mode);
      } catch (e) {
        state = prev;
        rethrow;
      }
    } finally {
      release();
    }
  }

  /// Refresh state from [ISettingsService] after external changes
  /// (e.g. cloud sync) that bypass the notifier's mutators.
  Future<void> refreshFromService() async {
    final release = await _acquireLock();
    try {
      final oldLanguage = state.language;
      state = SettingsState(
        language: _settings.language,
        soundEnabled: _settings.soundEnabled,
        hapticsEnabled: _settings.hapticsEnabled,
        textScale: _settings.textScale,
        dailyQuestionsGoal: _settings.dailyQuestionsGoal,
        themeMode: _settings.themeMode,
      );
      // Propagate language change to RoadmapService (e.g. after cloud sync)
      if (_settings.language != oldLanguage && _roadmaps.isInitialized) {
        _roadmaps.setLanguage(_settings.language).catchError((e) {
          logger.warning('Failed to update roadmap language after sync',
              tag: 'Settings', error: e);
        });
      }
    } finally {
      release();
    }
  }
}
