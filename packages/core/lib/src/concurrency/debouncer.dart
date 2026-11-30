import 'dart:async';

/// Runs an action once the caller has stopped calling for [delay].
///
/// Used by the search bar and by validation-on-type: every keystroke calls
/// [run], only the last one reaches the network.
///
/// The timer is injectable so a test asserts the behaviour without waiting on
/// real milliseconds, and so the widget can dispose the pending timer with the
/// screen.
final class Debouncer {
  Debouncer({
    this.delay = const Duration(milliseconds: 300),
    Timer Function(Duration delay, void Function() callback)? scheduler,
  }) : _scheduler = scheduler ?? Timer.new;

  /// How long the caller must stay quiet before the action runs.
  final Duration delay;

  final Timer Function(Duration delay, void Function() callback) _scheduler;

  Timer? _pending;
  bool _disposed = false;

  /// Whether an action is waiting for the delay to elapse.
  bool get isPending => _pending?.isActive ?? false;

  /// Whether [dispose] has been called; a disposed debouncer ignores [run].
  bool get isDisposed => _disposed;

  /// Replaces any pending action with [action].
  void run(void Function() action) {
    if (_disposed) return;
    _pending?.cancel();
    _pending = _scheduler(delay, () {
      _pending = null;
      if (!_disposed) action();
    });
  }

  /// Drops the pending action, if any.
  void cancel() {
    _pending?.cancel();
    _pending = null;
  }

  /// Cancels and refuses further work; call it from `dispose()`.
  void dispose() {
    cancel();
    _disposed = true;
  }
}
