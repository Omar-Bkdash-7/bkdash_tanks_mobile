import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// One status read of a document that is running a saga.
///
/// The callback returns `true` once the document reached a terminal status
/// (`COMPLETED`, `CANCELLED`, `REJECTED`, …). A `false` keeps the poller
/// running; throwing means the read failed and the poller waits for a manual
/// refresh instead of retrying forever in the background.
typedef SagaStatusCheck = Future<bool> Function();

/// How a timer is created; a test injects a factory it can drive by hand.
typedef SagaTimerFactory = Timer Function(Duration delay, void Function() callback);

/// The polling state of design/08's saga banner.
enum SagaPollPhase {
  /// Nothing has been scheduled yet.
  idle,

  /// A status read is in flight.
  checking,

  /// A read finished and the next one is scheduled.
  waiting,

  /// A read failed; only a manual refresh starts the next one.
  failed,

  /// The document reached a terminal status.
  done,
}

/// The one polling policy for document sagas.
///
/// design/08 fixes the numbers: the first check is 1.5 s after the terminal
/// submit, each following interval grows by 1.5× up to 5 s, and after 60 s the
/// banner says the check is still running while polling continues at 5 s for
/// as long as the screen is open. A manual [refreshNow] is always available
/// outside an in-flight read; a failed read does not hot-loop — it parks in
/// [SagaPollPhase.failed] until the user asks again.
final class SagaPollController extends ChangeNotifier {
  SagaPollController({
    required SagaStatusCheck check,
    DateTime Function()? clock,
    SagaTimerFactory? timerFactory,
    this.initialDelay = const Duration(milliseconds: 1500),
    this.maxDelay = const Duration(seconds: 5),
    this.cap = const Duration(seconds: 60),
    this.backoffFactor = 1.5,
  }) : assert(initialDelay > Duration.zero, 'a poll needs a positive first delay'),
       assert(maxDelay >= initialDelay, 'the cap cannot be shorter than the first delay'),
       assert(cap > Duration.zero, 'the cap must be positive'),
       assert(backoffFactor > 1, 'the backoff must grow'),
       statusCheck = check,
       _clock = clock ?? DateTime.now,
       _timerFactory = timerFactory ?? _defaultTimerFactory;

  static Timer _defaultTimerFactory(Duration delay, void Function() callback) {
    return Timer(delay, callback);
  }

  final SagaStatusCheck statusCheck;
  final DateTime Function() _clock;
  final SagaTimerFactory _timerFactory;

  /// The delay before the first status read.
  final Duration initialDelay;

  /// The longest interval between reads; repeated after the cap.
  final Duration maxDelay;

  /// When the banner stops promising quick progress and says the check is
  /// continuing in the background.
  final Duration cap;

  /// The multiplier applied to the interval after every still-processing read.
  final double backoffFactor;

  SagaPollPhase _phase = SagaPollPhase.idle;
  bool _capped = false;
  bool _running = false;
  bool _disposed = false;
  int _checks = 0;
  int _nextIntervalMilliseconds = 0;
  DateTime? _startedAt;
  Object? _lastError;
  Timer? _timer;

  SagaPollPhase get phase => _phase;

  /// Whether the cap has elapsed; polling continues at [maxDelay].
  bool get capped => _capped;

  /// How many reads completed (successful or not).
  int get checks => _checks;

  /// The delay of the next scheduled read, or zero before the first schedule.
  Duration get nextDelay => Duration(milliseconds: _nextIntervalMilliseconds);

  /// When [start] or the first [refreshNow] began.
  DateTime? get startedAt => _startedAt;

  /// The error of the last failed read, if any.
  Object? get lastError => _lastError;

  /// True while a submit/transition must stay disabled: a read is in flight or
  /// another one is scheduled and the document has not reached a terminal
  /// status. A failed read is not processing — the screen may offer a retry.
  bool get isProcessing => _phase == SagaPollPhase.checking || _phase == SagaPollPhase.waiting;

  /// Starts the policy with the first read after [initialDelay].
  ///
  /// A second call after a start is a no-op, so a rebuild cannot restart the
  /// clock.
  void start() {
    if (_disposed || _startedAt != null) return;
    _startedAt = _clock();
    _schedule(initialDelay);
  }

  /// Reads the status immediately and resumes the policy from the answer.
  ///
  /// This is the banner's "check now" and the only way out of
  /// [SagaPollPhase.failed]. It is ignored while a read is in flight or after
  /// the document reached a terminal status.
  Future<void> refreshNow() async {
    if (_disposed || _running || _phase == SagaPollPhase.done) return;
    _startedAt ??= _clock();
    _timer?.cancel();
    _timer = null;
    await _run();
  }

  /// Stops polling; the terminal status arrived from another surface.
  void stop() {
    _timer?.cancel();
    _timer = null;
    if (_phase == SagaPollPhase.done) return;
    _phase = SagaPollPhase.done;
    _notify();
  }

  void _schedule(Duration delay) {
    _nextIntervalMilliseconds = delay.inMilliseconds;
    _phase = SagaPollPhase.waiting;
    _notify();
    _timer = _timerFactory(delay, () {
      _timer = null;
      unawaited(_run());
    });
  }

  Future<void> _run() async {
    if (_disposed || _running) return;
    _running = true;
    _phase = SagaPollPhase.checking;
    _notify();

    try {
      final terminal = await statusCheck();
      if (_disposed) return;
      _checks++;
      _lastError = null;
      if (terminal) {
        _phase = SagaPollPhase.done;
        _notify();
        return;
      }
      final elapsed = _clock().difference(_startedAt ?? _clock());
      _capped = elapsed >= cap;
      _schedule(_nextInterval());
    } on Object catch (error) {
      if (_disposed) return;
      _checks++;
      _lastError = error;
      _phase = SagaPollPhase.failed;
      _notify();
    } finally {
      _running = false;
    }
  }

  /// The next interval: 1.5 s, 2.25 s, 3.375 s, then 5 s.
  ///
  /// After the cap the interval is pinned to [maxDelay] — the background check
  /// keeps running, it just stops accelerating.
  Duration _nextInterval() {
    if (_capped) return maxDelay;
    final growth = math.pow(backoffFactor, _checks).toDouble();
    final milliseconds = (initialDelay.inMilliseconds * growth).round();
    return Duration(milliseconds: math.min(milliseconds, maxDelay.inMilliseconds));
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}
