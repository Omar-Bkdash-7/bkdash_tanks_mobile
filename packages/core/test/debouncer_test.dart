import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:test/test.dart';

/// A [Timer] the test fires by hand, so the debouncer is exercised without
/// waiting on real milliseconds.
final class _FakeTimer implements Timer {
  _FakeTimer(this.delay, this._callback);

  final Duration delay;
  final void Function() _callback;
  bool _cancelled = false;
  bool _fired = false;
  int _tick = 0;

  @override
  bool get isActive => !_cancelled && !_fired;

  @override
  int get tick => _tick;

  @override
  void cancel() => _cancelled = true;

  void fire() {
    if (!isActive) return;
    _fired = true;
    _tick++;
    _callback();
  }
}

final class _Scheduler {
  final List<_FakeTimer> timers = [];

  Timer call(Duration delay, void Function() callback) {
    final timer = _FakeTimer(delay, callback);
    timers.add(timer);
    return timer;
  }

  _FakeTimer get last => timers.last;
}

void main() {
  test('runs the action once the caller stops calling', () {
    final scheduler = _Scheduler();
    final debouncer = Debouncer(scheduler: scheduler.call);
    var runs = 0;

    debouncer.run(() => runs++);

    expect(debouncer.isPending, isTrue);
    expect(runs, 0);
    expect(scheduler.last.delay, const Duration(milliseconds: 300));

    scheduler.last.fire();

    expect(runs, 1);
    expect(debouncer.isPending, isFalse);
  });

  test('replaces the pending action, so only the last keystroke reaches the API', () {
    final scheduler = _Scheduler();
    final debouncer = Debouncer(
      delay: const Duration(milliseconds: 100),
      scheduler: scheduler.call,
    );
    final ran = <String>[];

    debouncer.run(() => ran.add('first'));
    debouncer.run(() => ran.add('second'));
    debouncer.run(() => ran.add('third'));

    expect(scheduler.timers, hasLength(3));
    expect(scheduler.timers.take(2).every((timer) => !timer.isActive), isTrue);

    scheduler.last.fire();
    scheduler.timers.first.fire(); // a cancelled timer never runs its action

    expect(ran, ['third']);
  });

  test('cancel drops the pending action', () {
    final scheduler = _Scheduler();
    final debouncer = Debouncer(scheduler: scheduler.call);
    var runs = 0;

    debouncer.run(() => runs++);
    debouncer.cancel();
    scheduler.last.fire();

    expect(runs, 0);
    expect(debouncer.isPending, isFalse);
  });

  test('a disposed debouncer ignores new work and never fires the old one', () {
    final scheduler = _Scheduler();
    final debouncer = Debouncer(scheduler: scheduler.call);
    var runs = 0;

    debouncer.run(() => runs++);
    final pending = scheduler.last;
    debouncer.dispose();

    expect(debouncer.isDisposed, isTrue);
    expect(debouncer.isPending, isFalse);

    debouncer.run(() => runs++);
    pending.fire();

    expect(scheduler.timers, hasLength(1));
    expect(runs, 0);
  });

  test('dispose is safe to call twice', () {
    final debouncer = Debouncer(scheduler: _Scheduler().call);

    debouncer
      ..dispose()
      ..dispose()
      ..cancel();

    expect(debouncer.isDisposed, isTrue);
  });
}
