import 'package:bkdash_observability/bkdash_observability.dart';
import 'package:flutter_test/flutter_test.dart';

final class _RecordingReporter implements CrashReporter {
  final List<String> calls = <String>[];

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    bool fatal = false,
    String? correlationId,
    Map<String, Object?>? context,
  }) async {
    calls.add('record:$error:fatal=$fatal');
  }

  @override
  Future<void> log(String message, {Map<String, Object?>? fields}) async {
    calls.add('log:$message');
  }

  @override
  Future<void> setUser(String? hashedUserId) async {
    calls.add('user:$hashedUserId');
  }

  @override
  Future<void> setEnabled(bool enabled) async {
    calls.add('enabled:$enabled');
  }
}

void main() {
  test('calls are held until a reporter attaches, then forwarded in order', () async {
    final deferred = DeferredCrashReporter();
    final inner = _RecordingReporter();

    await deferred.log('before');
    await deferred.recordError(StateError('boom'), StackTrace.current, fatal: true);
    expect(inner.calls, isEmpty);

    deferred.attach(inner);
    await Future<void>.delayed(Duration.zero);

    expect(inner.calls, <String>['log:before', 'record:Bad state: boom:fatal=true']);
  });

  test('a discarded reporter keeps nothing and drops later calls', () async {
    final deferred = DeferredCrashReporter();
    final inner = _RecordingReporter();

    await deferred.log('dropped');
    deferred.discard();
    deferred.attach(inner);
    await deferred.log('after');

    expect(inner.calls, isEmpty);
    expect(deferred.isAttached, isFalse);
  });

  test('attaching twice keeps the first reporter', () async {
    final deferred = DeferredCrashReporter();
    final first = _RecordingReporter();
    final second = _RecordingReporter();

    deferred.attach(first);
    deferred.attach(second);
    await deferred.log('once');

    expect(first.calls, <String>['log:once']);
    expect(second.calls, isEmpty);
  });
}
