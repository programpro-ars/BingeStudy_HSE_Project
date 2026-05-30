import 'dart:async';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'logger_service.dart';

/// Abstract interface for connectivity checking.
abstract class IConnectivityService {
  Stream<bool> get connectivityStream;
  bool? get lastKnownState;
  void startMonitoring();
  void stopMonitoring();
  Future<bool> hasInternetConnection();
  void dispose();
}

/// Service for checking network connectivity.
/// Provides methods to verify network availability before making API calls.
/// Also provides a stream of connectivity changes for reactive updates.
///
/// Implements WidgetsBindingObserver to pause monitoring when app is backgrounded.
///
/// This is an app-lifetime singleton. The [dispose] method is provided for
/// testing purposes but is not called during normal app operation - Flutter
/// apps terminate their process entirely, which automatically releases all
/// resources including StreamControllers and Timers.
class ConnectivityService with WidgetsBindingObserver implements IConnectivityService {
  ConnectivityService();

  bool _isObserving = false;
  bool _isDisposed = false;

  // Stream controller for connectivity changes (lazy initialized)
  StreamController<bool>? _connectivityController;

  // Static cached closed controller for post-disposal safety
  static final StreamController<bool> _closedController = () {
    final c = StreamController<bool>.broadcast();
    c.close();
    return c;
  }();

  StreamController<bool> get _controller {
    if (_isDisposed) return _closedController;
    if (_connectivityController == null || _connectivityController!.isClosed) {
      _connectivityController = StreamController<bool>.broadcast();
    }
    return _connectivityController!;
  }

  // Timer for periodic connectivity checks
  Timer? _checkTimer;

  // Last known connectivity state
  bool? _lastKnownState;

  // Check interval (how often to poll for connectivity changes)
  static const Duration _checkInterval = Duration(seconds: 30);

  /// Stream of connectivity status changes.
  /// Emits true when connected, false when disconnected.
  /// Returns an empty stream if the service has been disposed.
  @override
  Stream<bool> get connectivityStream {
    if (_isDisposed) {
      return const Stream.empty();
    }
    return _controller.stream;
  }

  /// Get the last known connectivity state without making a network call.
  /// Returns null if no check has been performed yet.
  @override
  bool? get lastKnownState => _lastKnownState;

  /// Start monitoring connectivity changes.
  /// Call this at app startup to enable reactive connectivity updates.
  @override
  void startMonitoring() {
    if (_isDisposed) return;
    if (_checkTimer != null) return; // Already monitoring

    // Register as lifecycle observer
    if (!_isObserving) {
      WidgetsBinding.instance.addObserver(this);
      _isObserving = true;
    }

    // Do an initial check
    _performCheck();

    // Start periodic checks
    _checkTimer = Timer.periodic(_checkInterval, (_) => _performCheck());
    logger.debug('Started connectivity monitoring', tag: 'ConnectivityService');
  }

  /// Stop monitoring connectivity changes.
  @override
  void stopMonitoring() {
    _checkTimer?.cancel();
    _checkTimer = null;
    logger.debug('Stopped connectivity monitoring', tag: 'ConnectivityService');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        // Stop polling when app is not visible
        stopMonitoring();
        break;
      case AppLifecycleState.resumed:
        // Resume polling when app comes back to foreground
        if (!_isDisposed && _checkTimer == null) {
          startMonitoring();
        }
        break;
    }
  }

  /// Perform a connectivity check and emit result if changed.
  Future<void> _performCheck() async {
    if (_isDisposed) return;

    final isConnected = await hasInternetConnection();

    if (_isDisposed) return;

    // Only emit if state changed
    if (_lastKnownState != isConnected) {
      _lastKnownState = isConnected;
      // Safe emit: check disposed state and controller state
      _safeEmit(isConnected);

      logger.debug(
        'Connectivity changed: ${isConnected ? "online" : "offline"}',
        tag: 'ConnectivityService',
      );
    }
  }

  /// Safely emit a value to the stream, handling disposal gracefully.
  void _safeEmit(bool value) {
    if (_isDisposed) return;
    final controller = _connectivityController;
    if (controller != null && !controller.isClosed) {
      controller.add(value);
    }
  }

  /// Check if the device has internet connectivity.
  /// Returns true if connected, false otherwise.
  @override
  Future<bool> hasInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && (result[0].rawAddress.isNotEmpty);
    } on SocketException catch (_) {
      logger.debug('No internet connection detected',
          tag: 'ConnectivityService');
      return false;
    } on TimeoutException catch (_) {
      logger.debug('Connection check timed out', tag: 'ConnectivityService');
      return false;
    } catch (e) {
      logger.warning(
        'Unexpected error checking connectivity',
        tag: 'ConnectivityService',
        error: e,
      );
      return false;
    }
  }

  /// Dispose of resources.
  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;

    stopMonitoring();

    if (_isObserving) {
      WidgetsBinding.instance.removeObserver(this);
      _isObserving = false;
    }

    _connectivityController?.close();
    _connectivityController = null;
  }
}
