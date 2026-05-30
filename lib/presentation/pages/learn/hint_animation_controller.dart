import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';

import '../../../core/constants/constants.dart';
import '../../../core/localization/translations.dart';

/// Manages the typewriter hint animation in the topic input field.
///
/// Cycles through localized subject names, typing them forward and backward
/// to create a typing indicator effect. Automatically pauses when a study
/// session is active.
///
/// Uses a generation counter to prevent concurrent async cycles from
/// interfering with each other.
class HintAnimationController {
  final ValueNotifier<String> hintNotifier = ValueNotifier('');
  final ValueNotifier<int> tipIndexNotifier = ValueNotifier(0);

  final Random _random = Random();
  Timer? _hintAnimationTimer;
  Timer? _tipRotationTimer;
  bool _isActive = false;
  bool _disposed = false;

  /// Incremented every time a new cycle is started, stopped, or disposed.
  /// Running cycles check this to detect invalidation.
  int _cycleGeneration = 0;

  /// Whether a study session is currently active (suppresses hint animation).
  bool Function() hasActiveQuestions;

  /// Current input topics (changes hint prefix).
  List<String> Function() getInputTopics;

  /// Current language code for localized subjects.
  String Function() getLanguage;

  HintAnimationController({
    required this.hasActiveQuestions,
    required this.getInputTopics,
    required this.getLanguage,
  });

  /// Start the hint typewriter animation cycle.
  void startHintAnimation() {
    if (_isActive || _disposed) return;
    _isActive = true;
    _hintAnimationTimer?.cancel();
    _cycleGeneration++;
    unawaited(_runCycle(_cycleGeneration));
  }

  /// Start rotating loading tips.
  void startTipRotation() {
    _tipRotationTimer?.cancel();
    _tipRotationTimer = Timer.periodic(AppConstants.tipRotationInterval, (timer) {
      if (_disposed) {
        timer.cancel();
        return;
      }
      tipIndexNotifier.value =
          (tipIndexNotifier.value + 1) % AppConstants.studyTipKeys.length;
    });
  }

  /// Clean up all resources.
  void dispose() {
    _disposed = true;
    _isActive = false;
    _cycleGeneration++;
    _hintAnimationTimer?.cancel();
    _hintAnimationTimer = null;
    _tipRotationTimer?.cancel();
    _tipRotationTimer = null;
    hintNotifier.dispose();
    tipIndexNotifier.dispose();
  }

  /// Returns true if this cycle has been invalidated.
  bool _isStale(int gen) => _disposed || _cycleGeneration != gen;

  Future<void> _runCycle(int gen) async {
    _hintAnimationTimer?.cancel();
    _hintAnimationTimer = null;

    if (_isStale(gen)) return;

    if (hasActiveQuestions()) {
      if (!_isStale(gen)) {
        _hintAnimationTimer = Timer(
          AppConstants.hintBetweenDelay,
          () => _runCycle(gen),
        );
      }
      return;
    }

    final language = getLanguage();
    final subjects = Translations.localizedSubjects[language] ??
        Translations.localizedSubjects['en'] ??
        const ['Math', 'Science', 'History'];
    final baseSubject = subjects[_random.nextInt(subjects.length)];
    final String textToType = "$baseSubject...";

    // Type forward
    for (int i = 0; i <= textToType.length; i++) {
      if (_isStale(gen) || hasActiveQuestions()) return;
      if (!_disposed) hintNotifier.value = textToType.substring(0, i);
      await Future.delayed(AppConstants.hintTypingDelay);
    }
    if (_isStale(gen) || hasActiveQuestions()) return;

    await Future.delayed(AppConstants.hintPauseDelay);

    // Type backward
    for (int i = textToType.length; i >= 0; i--) {
      if (_isStale(gen) || hasActiveQuestions()) return;
      if (!_disposed) hintNotifier.value = textToType.substring(0, i);
      await Future.delayed(AppConstants.hintEraseDelay);
    }

    if (_isStale(gen)) return;
    _hintAnimationTimer = Timer(
      AppConstants.hintBetweenDelay,
      () => _runCycle(gen),
    );
  }
}
