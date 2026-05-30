import 'dart:async';

import '../../../data/local/onboarding_repository.dart';

abstract class IOnboardingService {
  void Function()? get onDataChanged;
  set onDataChanged(void Function()? callback);

  bool get hasCompletedOnboarding;

  Future<void> completeOnboarding();
  Future<void> loadFromCloud(Map<String, dynamic> json);

  // Lifecycle
  Future<void> init();
}

/// Service to manage onboarding state persistence.
class OnboardingService implements IOnboardingService {
  final OnboardingRepository _repository;
  bool _hasCompletedOnboarding = false;
  bool _initialized = false;
  Completer<void>? _initCompleter;

  /// Callback for cloud sync — called after every local save.
  @override
  void Function()? onDataChanged;

  OnboardingService({OnboardingRepository? repository})
      : _repository = repository ?? OnboardingRepository();

  @override
  Future<void> init() async {
    if (_initialized) return;

    final existing = _initCompleter;
    if (existing != null) {
      await existing.future;
      return;
    }

    final completer = Completer<void>();
    _initCompleter = completer;

    try {
      _repository.onDataChanged = () => onDataChanged?.call();
      final data = await _repository.load();
      _hasCompletedOnboarding = data.completed;
      _initialized = true;
      completer.complete();
    } catch (e) {
      completer.completeError(e);
      _initCompleter = null;
      rethrow;
    }
  }

  @override
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;

  @override
  Future<void> completeOnboarding() async {
    _hasCompletedOnboarding = true;
    await _repository.save(const OnboardingData(completed: true));
  }

  /// Load onboarding state from cloud sync.
  @override
  Future<void> loadFromCloud(Map<String, dynamic> json) async {
    final completed = json['completed'] ?? false;
    if (completed && !_hasCompletedOnboarding) {
      await completeOnboarding();
    }
  }

}
