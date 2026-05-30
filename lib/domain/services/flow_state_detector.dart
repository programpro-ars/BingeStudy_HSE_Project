import '../../core/constants/constants.dart';

/// Detected flow state of the user during a study session.
enum FlowState {
  /// User is warming up (not enough data yet).
  warmup,

  /// User is in the zone: 70-95% accuracy with good pace.
  flow,

  /// User is bored: >95% accuracy sustained — needs harder content.
  bored,

  /// User is struggling: <50% accuracy — needs easier content.
  struggling,

  /// Default state when no clear pattern detected.
  neutral,
}

/// Snapshot of a single answer for flow detection.
class _AnswerSnapshot {
  final bool isCorrect;
  final int responseTimeMs;

  const _AnswerSnapshot({
    required this.isCorrect,
    required this.responseTimeMs,
  });
}

/// Detects user flow state from a rolling window of recent answers.
///
/// Flow state is used to:
/// - Protect flow by reducing review interruptions
/// - Force difficulty increases when bored
/// - Reduce difficulty when struggling
class FlowStateDetector {
  final List<_AnswerSnapshot> _window = [];

  /// Current detected flow state based on rolling window.
  FlowState get currentState {
    if (_window.length < AppConstants.flowWindowSize) return FlowState.warmup;

    final recent = _window.length > AppConstants.flowWindowSize
        ? _window.sublist(_window.length - AppConstants.flowWindowSize)
        : _window;

    final correctCount = recent.where((s) => s.isCorrect).length;
    final accuracy = correctCount / recent.length;

    // Check for bored (sustained high accuracy)
    if (accuracy >= AppConstants.boredAccuracyThreshold) {
      return FlowState.bored;
    }

    // Check for struggling (sustained low accuracy)
    if (accuracy < AppConstants.strugglingAccuracyThreshold) {
      return FlowState.struggling;
    }

    // Check for flow: good accuracy range + getting faster
    if (accuracy >= AppConstants.flowAccuracyMin &&
        accuracy <= AppConstants.flowAccuracyMax &&
        _isGettingFaster(recent)) {
      return FlowState.flow;
    }

    return FlowState.neutral;
  }

  /// Record a new answer into the rolling window.
  void recordAnswer({
    required bool isCorrect,
    required int responseTimeMs,
  }) {
    _window.add(_AnswerSnapshot(
      isCorrect: isCorrect,
      responseTimeMs: responseTimeMs,
    ));
    // Keep window bounded at 2x to allow trend analysis
    if (_window.length > AppConstants.flowWindowSize * 2) {
      _window.removeAt(0);
    }
  }

  /// Reset state (e.g., on new session).
  void reset() => _window.clear();

  /// Check if response times are trending downward (user getting faster).
  bool _isGettingFaster(List<_AnswerSnapshot> recent) {
    if (recent.length < 4) return false;

    final mid = recent.length ~/ 2;
    final firstHalf = recent.sublist(0, mid);
    final secondHalf = recent.sublist(mid);

    final firstAvg = firstHalf.fold<int>(0, (s, a) => s + a.responseTimeMs) /
        firstHalf.length;
    final secondAvg = secondHalf.fold<int>(0, (s, a) => s + a.responseTimeMs) /
        secondHalf.length;

    // Getting faster = second half is quicker (or at most 10% slower)
    return secondAvg <= firstAvg * 1.1;
  }
}
