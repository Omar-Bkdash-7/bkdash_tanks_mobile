import 'dart:async';

/// A one-shot timer chain that re-reads a screen's data while it is visible.
///
/// design/02: an order that is not terminal refreshes every 30 s. The refresh
/// stops when the order becomes terminal or the screen is not visible, and it
/// never overlaps its own request: the next tick is scheduled only after the
/// previous decision. A one-shot chain (rather than [Timer.periodic]) also
/// leaves no timer behind for a widget test to wait on.
final class AutoRefresh {
  AutoRefresh({
    required this.interval,
    required this.shouldContinue,
    required this.isVisible,
    required this.onTick,
  });

  final Duration interval;

  /// False once nothing on screen can change; the chain then stops for good.
  final bool Function() shouldContinue;

  /// False while the screen is hidden (another route covers it, or it is
  /// disposed); a tick then does nothing and does not re-arm.
  final bool Function() isVisible;

  final void Function() onTick;

  Timer? _timer;
  bool _ticking = false;

  bool get running => _timer != null;

  /// Starts the chain if it is not already running.
  ///
  /// A listener that fires during [onTick] (for example a provider state
  /// change that re-arms the screen) must not add a second timer while the
  /// tick still owns the chain; otherwise timers multiply on every tick.
  void start() {
    if (_timer != null || _ticking) return;
    if (!shouldContinue() || !isVisible()) return;
    _schedule();
  }

  /// Stops the chain; the screen calls this on dispose.
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _schedule() {
    _timer = Timer(interval, _tick);
  }

  void _tick() {
    _timer = null;
    if (!shouldContinue() || !isVisible()) return;
    _ticking = true;
    try {
      onTick();
    } finally {
      _ticking = false;
    }
    if (shouldContinue() && isVisible()) _schedule();
  }
}
