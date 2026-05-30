import 'package:audioplayers/audioplayers.dart';
import '../../constants/constants.dart';
import '../config/settings_service.dart';
import 'logger_service.dart';

/// Abstract interface for sound feedback.
abstract class ISoundService {
  bool get isEnabled;
  void setEnabled(bool enabled);
  Future<void> correctAnswer();
  Future<void> wrongAnswer();
  Future<void> correctAnswerWithStreak(int currentStreak);
  Future<void> sessionComplete();
  Future<void> levelUp();
  Future<void> achievementUnlocked(int tier);
  Future<void> streakMilestone();
  Future<void> startLoadingLoop();
  Future<void> stopLoadingLoop();
  Future<void> appStart();
  Future<void> welcome();
  Future<void> tap();
  Future<void> snap();
  Future<void> connect();
  Future<void> disconnect();

  // Lifecycle
  Future<void> init();
}

/// Minimalist sound service with psychology-driven audio feedback.
///
/// 9 carefully chosen sounds (down from 20) for addictive, non-fatiguing UX.
/// Principle: less is more — only sounds that truly enhance the experience.
class SoundService implements ISoundService {
  final ISettingsService _settingsService;

  SoundService({required ISettingsService settingsService})
      : _settingsService = settingsService;

  static const double _volume = AppConstants.defaultSoundVolume;

  bool _enabled = true;
  bool _initialized = false;
  bool _loadingLoopActive = false;

  // Separate players allow overlapping sounds (e.g. tap + reward).
  final _uiPlayer = AudioPlayer();
  final _rewardPlayer = AudioPlayer();
  final _feedbackPlayer = AudioPlayer();

  /// Initialize the sound service.
  @override
  Future<void> init() async {
    if (_initialized) return;

    try {
      // Read persisted preference. ConfigFacade.init() runs before
      // PlatformFacade.init() in app_init.dart, so settings are already loaded.
      _enabled = _settingsService.soundEnabled;

      await _uiPlayer.setPlayerMode(PlayerMode.lowLatency);
      await _rewardPlayer.setPlayerMode(PlayerMode.lowLatency);
      await _feedbackPlayer.setPlayerMode(PlayerMode.lowLatency);

      await _uiPlayer.setVolume(_volume);
      await _rewardPlayer.setVolume(_volume);
      await _feedbackPlayer.setVolume(_volume);

      await _preloadCriticalSounds();

      _initialized = true;
      logger.info('SoundService initialized', tag: 'SoundService');
    } catch (e, stackTrace) {
      logger.warning(
        'Failed to initialize SoundService',
        tag: 'SoundService',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  void setEnabled(bool enabled) => _enabled = enabled;
  @override
  bool get isEnabled => _enabled;

  Future<void> dispose() async {
    await _uiPlayer.dispose();
    await _rewardPlayer.dispose();
    await _feedbackPlayer.dispose();
  }

  // === INTERNAL HELPERS ===

  Future<void> _preloadCriticalSounds() async {
    // Each player can only hold one source at a time, so preload the most
    // commonly used sound for each player to minimize first-play latency.
    try {
      await _feedbackPlayer.setSource(AssetSource('sounds/correct.mp3'));
    } catch (e) {
      logger.warning('Failed to preload correct sound',
          tag: 'SoundService', error: e);
    }
    try {
      await _rewardPlayer.setSource(AssetSource('sounds/session_complete.mp3'));
    } catch (e) {
      logger.warning('Failed to preload session_complete sound',
          tag: 'SoundService', error: e);
    }
    try {
      await _uiPlayer.setSource(AssetSource('sounds/tap.mp3'));
    } catch (e) {
      logger.warning('Failed to preload tap sound',
          tag: 'SoundService', error: e);
    }
  }

  Future<void> _fadeOutAndStop(AudioPlayer player) async {
    if (player.state != PlayerState.playing) return;

    const int steps = 5;
    const Duration stepDuration = Duration(milliseconds: 20);
    const double volumeStep = _volume / steps;

    double currentVolume = _volume;
    for (int i = 0; i < steps; i++) {
      currentVolume -= volumeStep;
      if (currentVolume < 0) currentVolume = 0;
      await player.setVolume(currentVolume);
      await Future.delayed(stepDuration);
    }

    await player.stop();
    await player.setVolume(_volume);
  }

  Future<void> _playSound(
    AudioPlayer player,
    String soundName, {
    double volumeMultiplier = 1.0,
  }) async {
    if (!_enabled || !_initialized) return;

    try {
      if (player.state == PlayerState.playing) {
        await _fadeOutAndStop(player);
      }
      await player.setVolume(0);
      await player.play(AssetSource('sounds/$soundName.mp3'));
      // Apply volume multiplier for tier-based sounds
      final targetVolume = _volume * volumeMultiplier;
      const int steps = 4;
      const Duration stepDuration = Duration(milliseconds: 20);
      final double volumeStep = targetVolume / steps;

      double currentVolume = 0;
      for (int i = 0; i < steps; i++) {
        currentVolume += volumeStep;
        if (currentVolume > targetVolume) currentVolume = targetVolume;
        await player.setVolume(currentVolume);
        await Future.delayed(stepDuration);
      }
    } catch (e) {
      logger.warning(
        'Failed to play sound: $soundName',
        tag: 'SoundService',
        error: e,
      );
      await _recoverPlayer(player);
    }
  }

  Future<void> _recoverPlayer(AudioPlayer player) async {
    try {
      await player.stop();
      await player.setPlayerMode(PlayerMode.lowLatency);
      await player.setVolume(_volume);
      logger.info('Audio player recovered', tag: 'SoundService');
    } catch (e) {
      logger.warning(
        'Audio player recovery failed',
        tag: 'SoundService',
        error: e,
      );
    }
  }

  // === QUIZ FEEDBACK ===

  /// Correct answer — bright, clean chime.
  @override
  Future<void> correctAnswer() => _playSound(_feedbackPlayer, 'correct');

  /// Wrong answer — soft, gentle tone. Informs without punishing.
  @override
  Future<void> wrongAnswer() => _playSound(_feedbackPlayer, 'wrong');

  /// Streak-aware correct answer with escalating intensity.
  /// <5: standard chime, 5-9: combo sparkle, 10+: fire sparkle.
  @override
  Future<void> correctAnswerWithStreak(int currentStreak) async {
    if (!_enabled || !_initialized) return;

    if (currentStreak >= 10) {
      await _playSound(_feedbackPlayer, 'combo_fire');
    } else if (currentStreak >= 5) {
      await _playSound(_feedbackPlayer, 'combo');
    } else {
      await correctAnswer();
    }
  }

  // === CELEBRATIONS ===

  /// Study session completed — warm completion jingle.
  @override
  Future<void> sessionComplete() =>
      _playSound(_rewardPlayer, 'session_complete');

  /// Level up — the grandest celebration sound.
  @override
  Future<void> levelUp() => _playSound(_rewardPlayer, 'level_up');

  /// Achievement unlocked — single sound, volume scales with tier.
  /// Tier 1: quiet, Tier 5: full volume. Elegant escalation.
  @override
  Future<void> achievementUnlocked(int tier) async {
    if (!_enabled || !_initialized) return;

    // Volume scales: tier 1 = 0.5x, tier 5 = 1.0x
    final volumeMultiplier = 0.5 + (tier.clamp(1, 5) - 1) * 0.125;
    await _playSound(
      _rewardPlayer,
      'achievement',
      volumeMultiplier: volumeMultiplier,
    );
  }

  /// Streak milestone (7, 30, 100, 365 days) — celebratory chimes.
  @override
  Future<void> streakMilestone() =>
      _playSound(_rewardPlayer, 'streak_milestone');

  // === AMBIENT ===

  /// Soft ambient shimmer for loading states. Loops until stopped.
  @override
  Future<void> startLoadingLoop() async {
    if (!_enabled || !_initialized) return;

    _loadingLoopActive = true;

    try {
      await _uiPlayer.setReleaseMode(ReleaseMode.loop);
      await _playSound(_uiPlayer, 'loading_loop', volumeMultiplier: 0.5);

      // If stopLoadingLoop() was called while we were starting, stop now.
      if (!_loadingLoopActive) {
        await _uiPlayer.stop();
        await _uiPlayer.setReleaseMode(ReleaseMode.release);
      }
    } catch (e) {
      logger.warning(
        'Failed to start loading loop',
        tag: 'SoundService',
        error: e,
      );
    }
  }

  /// Stop the loading loop with a smooth fade-out.
  @override
  Future<void> stopLoadingLoop() async {
    _loadingLoopActive = false;

    try {
      await _fadeOutAndStop(_uiPlayer);
      await _uiPlayer.setReleaseMode(ReleaseMode.release);
    } catch (e) {
      logger.warning(
        'Failed to stop loading loop',
        tag: 'SoundService',
        error: e,
      );
    }
  }

  // === APP START ===

  /// Brief chime when the app launches (plays during splash screen).
  @override
  Future<void> appStart() => _playSound(_uiPlayer, 'app_start', volumeMultiplier: 0.5);

  // === WELCOME ===

  /// Warm ascending chime for the welcome animation after onboarding.
  @override
  Future<void> welcome() => _playSound(_rewardPlayer, 'welcome');

  // === UI ===

  /// Subtle tap for important button presses.
  @override
  Future<void> tap() => _playSound(_uiPlayer, 'tap');

  /// Soft snap for reorder/placement feedback.
  @override
  Future<void> snap() => _playSound(_uiPlayer, 'snap', volumeMultiplier: 0.35);

  /// Soft ascending tone for matching pair connection.
  @override
  Future<void> connect() => _playSound(_uiPlayer, 'connect');

  /// Soft tone for matching pair disconnection.
  @override
  Future<void> disconnect() => _playSound(_uiPlayer, 'disconnect');
}
