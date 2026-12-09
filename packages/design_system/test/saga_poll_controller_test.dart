import 'dart:async';

import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

/// A timer the test fires by hand; no wall-clock wait is involved.
final class _FakeTimer implements Timer {
  _FakeTimer(this.delay, this._callback);

  final Duration delay;
  final void Function() _callback;
  bool _active = true;
  int _ticks = 0;

  void fire() {
    if (!_active) return;
    _active = false;
    _ticks++;
    _callback();
  }

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => _ticks;
}

final class _Timers {
  final List<_FakeTimer> scheduled = <_FakeTimer>[];

  Timer call(Duration delay, void Function() callback) {
    final timer = _FakeTimer(delay, callback);
    scheduled.add(timer);
    return timer;
  }

  _FakeTimer get last => scheduled.last;
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  test('first delay is 1.5 s, then 2.25 s, 3.375 s and 5 s', () async {
    final timers = _Timers();
    var now = DateTime.utc(2026);
    final controller = SagaPollController(
      check: () async => false,
      clock: () => now,
      timerFactory: timers.call,
    );
    addTearDown(controller.dispose);

    controller.start();
    expect(timers.last.delay, const Duration(milliseconds: 1500));
    expect(controller.phase, SagaPollPhase.waiting);

    final delays = <Duration>[];
    for (var i = 0; i < 3; i++) {
      now = now.add(const Duration(seconds: 5));
      timers.last.fire();
      await _flush();
      delays.add(timers.last.delay);
    }

    expect(delays, <Duration>[
      const Duration(milliseconds: 2250),
      const Duration(milliseconds: 3375),
      const Duration(milliseconds: 5000),
    ]);
    expect(controller.capped, isFalse);
  });

  test('after the 60 s cap the banner says so and polling stays at 5 s', () async {
    final timers = _Timers();
    var now = DateTime.utc(2026);
    final controller = SagaPollController(
      check: () async => false,
      clock: () => now,
      timerFactory: timers.call,
    );
    addTearDown(controller.dispose);

    controller.start();
    now = now.add(const Duration(seconds: 61));
    timers.last.fire();
    await _flush();

    expect(controller.capped, isTrue);
    expect(timers.last.delay, const Duration(seconds: 5));

    now = now.add(const Duration(seconds: 5));
    timers.last.fire();
    await _flush();
    expect(controller.capped, isTrue);
    expect(timers.last.delay, const Duration(seconds: 5));
  });

  test('a terminal status stops the timer', () async {
    final timers = _Timers();
    var terminal = false;
    final controller = SagaPollController(check: () async => terminal, timerFactory: timers.call);
    addTearDown(controller.dispose);

    controller.start();
    terminal = true;
    timers.last.fire();
    await _flush();

    expect(controller.phase, SagaPollPhase.done);
    expect(controller.isProcessing, isFalse);
    expect(timers.scheduled.where((timer) => timer.isActive), isEmpty);
  });

  test('a failed read parks until a manual refresh, then resumes', () async {
    final timers = _Timers();
    var fail = true;
    final controller = SagaPollController(
      check: () async {
        if (fail) throw StateError('offline');
        return false;
      },
      timerFactory: timers.call,
    );
    addTearDown(controller.dispose);

    controller.start();
    timers.last.fire();
    await _flush();

    expect(controller.phase, SagaPollPhase.failed);
    expect(controller.lastError, isA<StateError>());
    expect(controller.isProcessing, isFalse);

    fail = false;
    await controller.refreshNow();
    expect(controller.phase, SagaPollPhase.waiting);
    expect(controller.checks, 2);
  });

  test('manual refresh cancels the scheduled read and checks immediately', () async {
    final timers = _Timers();
    var calls = 0;
    final controller = SagaPollController(
      check: () async {
        calls++;
        return false;
      },
      timerFactory: timers.call,
    );
    addTearDown(controller.dispose);

    controller.start();
    final waiting = timers.last;
    expect(waiting.isActive, isTrue);

    await controller.refreshNow();
    expect(calls, 1);
    expect(waiting.isActive, isFalse);
  });

  test('a second start does not restart the clock', () async {
    final timers = _Timers();
    final controller = SagaPollController(check: () async => false, timerFactory: timers.call);
    addTearDown(controller.dispose);

    controller.start();
    controller.start();
    expect(timers.scheduled, hasLength(1));
  });
}
