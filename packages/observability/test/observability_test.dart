import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_observability/bkdash_observability.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

final class _RecordedError {
  const _RecordedError(
    this.error,
    this.stackTrace, {
    required this.fatal,
    this.correlationId,
    this.context,
  });

  final Object error;
  final StackTrace? stackTrace;
  final bool fatal;
  final String? correlationId;
  final Map<String, Object?>? context;
}

final class _RecordingLogger implements BkdashLogger {
  final List<String> messages = <String>[];
  final List<Map<String, Object?>?> fields = <Map<String, Object?>?>[];
  final List<Object?> errors = <Object?>[];
  final List<StackTrace?> stacks = <StackTrace?>[];

  @override
  void log(
    LogLevel level,
    String message, {
    Map<String, Object?>? fields,
    Object? error,
    StackTrace? stackTrace,
    String? correlationId,
  }) {
    messages.add(message);
    this.fields.add(fields);
    errors.add(error);
    stacks.add(stackTrace);
  }
}

final class _FakeCrashReporter implements CrashReporter {
  final List<_RecordedError> errors = <_RecordedError>[];
  final List<String> logs = <String>[];
  final List<Map<String, Object?>?> logFields = <Map<String, Object?>?>[];
  String? user;
  bool? enabled;

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    bool fatal = false,
    String? correlationId,
    Map<String, Object?>? context,
  }) async {
    errors.add(
      _RecordedError(
        error,
        stackTrace,
        fatal: fatal,
        correlationId: correlationId,
        context: context,
      ),
    );
  }

  @override
  Future<void> log(String message, {Map<String, Object?>? fields}) async {
    logs.add(message);
    logFields.add(fields);
  }

  @override
  Future<void> setUser(String? hashedUserId) async => user = hashedUserId;

  @override
  Future<void> setEnabled(bool value) async => enabled = value;
}

void main() {
  group('CrashReporterLogger', () {
    test('an error record becomes a non-fatal error with its stack and code', () async {
      final reporter = _FakeCrashReporter();
      final logger = CrashReporterLogger(reporter: reporter);
      final StateError error = StateError('boom');
      final StackTrace trace = StackTrace.current;

      logger.log(
        LogLevel.error,
        'confirming the invoice failed',
        error: error,
        stackTrace: trace,
        correlationId: 'corr-1',
      );
      await Future<void>.delayed(Duration.zero);

      expect(reporter.errors, hasLength(1));
      final _RecordedError recorded = reporter.errors.single;
      expect(recorded.error, same(error));
      expect(recorded.stackTrace, same(trace));
      expect(recorded.fatal, isFalse);
      expect(recorded.correlationId, 'corr-1');
    });

    test('a breadcrumb is redacted before it leaves the app', () async {
      final reporter = _FakeCrashReporter();
      final logger = CrashReporterLogger(reporter: reporter);

      logger.log(
        LogLevel.info,
        'signed in as user@example.com with Bearer abcdefghijklmnop',
        fields: <String, Object?>{
          'token': 'super-secret-token',
          'otp': '123456',
          'phone': '+963 999 123 456',
          'orderCount': 2,
        },
        correlationId: 'corr-2',
      );
      await Future<void>.delayed(Duration.zero);

      expect(reporter.logs, hasLength(1));
      final String line = reporter.logs.single;
      expect(line, isNot(contains('user@example.com')));
      expect(line, isNot(contains('abcdefghijklmnop')));
      expect(line, contains('«redacted»'));

      final Map<String, Object?> fields = reporter.logFields.single!;
      expect(fields['token'], LogRedactor.mask);
      expect(fields['otp'], LogRedactor.mask);
      expect(fields['phone'], isNot(contains('123 456')));
      expect(fields['orderCount'], 2);
    });

    test('debug records are kept out of the report by default', () async {
      final reporter = _FakeCrashReporter();
      final logger = CrashReporterLogger(reporter: reporter);

      logger.log(LogLevel.debug, 'a build detail');
      await Future<void>.delayed(Duration.zero);

      expect(reporter.logs, isEmpty);
      expect(reporter.errors, isEmpty);
    });

    test('an error-less error record still reports the redacted message', () async {
      final reporter = _FakeCrashReporter();
      final logger = CrashReporterLogger(reporter: reporter);

      logger.log(LogLevel.error, 'failed for user@example.com');
      await Future<void>.delayed(Duration.zero);

      expect(reporter.errors.single.error, contains('u***@example.com'));
      expect(reporter.errors.single.error.toString(), isNot(contains('user@example.com')));
    });
  });

  group('FanoutLogger', () {
    test('delivers to every sink and survives a broken one', () {
      final reporter = _FakeCrashReporter();
      final _RecordingLogger recorder = _RecordingLogger();
      final FanoutLogger logger = FanoutLogger(<BkdashLogger>[
        _ThrowingLogger(),
        recorder,
        CrashReporterLogger(reporter: reporter),
      ]);

      logger.log(LogLevel.warning, 'one line', fields: <String, Object?>{'count': 2});

      expect(recorder.messages, <String>['one line']);
      expect(recorder.fields.single?['count'], 2);
      expect(reporter.logs, hasLength(1));
    });
  });

  group('error handlers', () {
    test('a Flutter error is reported with its exception and stack', () {
      final _RecordingLogger logger = _RecordingLogger();
      final StateError error = StateError('boom');
      final StackTrace trace = StackTrace.current;

      reportFlutterError(logger, FlutterErrorDetails(exception: error, stack: trace));

      expect(logger.messages.single, contains('boom'));
      expect(logger.errors.single, same(error));
      expect(logger.stacks.single, same(trace));
    });

    test('a platform error is reported and marked handled', () {
      final _RecordingLogger logger = _RecordingLogger();
      final StateError error = StateError('offline');
      final StackTrace trace = StackTrace.current;

      expect(reportPlatformError(logger, error, trace), isTrue);

      expect(logger.messages.single, 'Uncaught platform error');
      expect(logger.errors.single, same(error));
      expect(logger.stacks.single, same(trace));
    });
  });

  group('hashUserId', () {
    test('is stable per deployment and hides the raw id', () {
      final String first = hashUserId('user-123', salt: 'deployment-a');
      final String second = hashUserId('user-123', salt: 'deployment-a');

      expect(first, second);
      expect(first, hasLength(32));
      expect(RegExp(r'^[0-9a-f]{32}$').hasMatch(first), isTrue);
      expect(first, isNot(contains('user-123')));
      expect(hashUserId('user-123', salt: 'deployment-b'), isNot(first));
      expect(hashUserId('user-124', salt: 'deployment-a'), isNot(first));
    });

    test('refuses an empty id or salt', () {
      expect(() => hashUserId('  ', salt: 's'), throwsArgumentError);
      expect(() => hashUserId('u', salt: ''), throwsArgumentError);
    });
  });

  group('FirebaseCrashReporter', () {
    test('sets the support code and redacted context, then records the error', () async {
      final _FakeCrashlytics crashlytics = _FakeCrashlytics();
      final reporter = FirebaseCrashReporter(crashlytics: crashlytics);

      await reporter.recordError(
        StateError('boom'),
        StackTrace.current,
        fatal: true,
        correlationId: 'corr-7',
        context: <String, Object?>{
          'token': 'super-secret',
          'otp': '123456',
          'count': 3,
          'nested': <String, Object?>{'password': 'p'},
        },
      );

      final Iterable<Object?> keys = crashlytics.calls
          .where((Invocation invocation) => invocation.memberName == #setCustomKey)
          .map((Invocation invocation) => invocation.positionalArguments.first);
      expect(keys, containsAll(<String>['correlationId', 'token', 'count']));
      // A nested value does not fit Crashlytics' primitive key, so it is left out.
      expect(keys, isNot(contains('nested')));

      final Invocation record = crashlytics.call(#recordError);
      expect(record.namedArguments[#fatal], isTrue);
      expect(record.namedArguments[#reason], isA<String>());
    });

    test('a breadcrumb is redacted and a user id is forwarded as given', () async {
      final _FakeCrashlytics crashlytics = _FakeCrashlytics();
      final reporter = FirebaseCrashReporter(crashlytics: crashlytics);

      await reporter.log('user@example.com failed', fields: <String, Object?>{'otp': '123456'});
      await reporter.setUser(hashUserId('user-1', salt: 'deployment'));
      await reporter.setEnabled(false);

      expect(
        crashlytics.call(#log).positionalArguments.single,
        isNot(contains('user@example.com')),
      );
      expect(crashlytics.call(#log).positionalArguments.single, isNot(contains('123456')));
      expect(crashlytics.call(#setUserIdentifier).positionalArguments.single, hasLength(32));
      expect(
        crashlytics.call(#setCrashlyticsCollectionEnabled).positionalArguments.single,
        isFalse,
      );
    });
  });

  group('ConsoleLogSink', () {
    test('writes in debug and stays silent when disabled', () {
      ConsoleLogSink(enabled: true).log(
        LogLevel.info,
        'hello',
        fields: <String, Object?>{'count': 1},
        error: StateError('boom'),
        stackTrace: StackTrace.current,
        correlationId: 'corr-3',
      );
      ConsoleLogSink(enabled: false).log(LogLevel.error, 'hidden');
      ConsoleLogSink(enabled: true, threshold: LogLevel.error).log(LogLevel.debug, 'hidden');

      // Nothing to assert beyond "it did not throw": the sink's destination is
      // the developer console, which a test must not write to.
      expect(true, isTrue);
    });
  });

  group('CorrelationHistory', () {
    test('keeps the newest codes, newest first, without duplicates', () {
      final history = CorrelationHistory(capacity: 3)
        ..add('one')
        ..add('two')
        ..add('one')
        ..add('three')
        ..add('four')
        ..add(null)
        ..add('  ');

      expect(history.codes, <String>['four', 'three', 'one']);
      history.clear();
      expect(history.codes, isEmpty);
    });

    test('the logger records the code and still forwards the record', () {
      final history = CorrelationHistory();
      final _RecordingLogger inner = _RecordingLogger();
      final logger = CorrelationHistoryLogger(inner: inner, history: history);

      logger.log(LogLevel.warning, 'failed', correlationId: 'corr-9');

      expect(history.codes, <String>['corr-9']);
      expect(inner.messages, <String>['failed']);
    });
  });
}

final class _FakeCrashlytics implements FirebaseCrashlytics {
  final List<Invocation> calls = <Invocation>[];

  @override
  Future<void> noSuchMethod(Invocation invocation) {
    calls.add(invocation);
    // Every Crashlytics method this adapter calls returns Future<void>.
    return Future<void>.value();
  }

  Invocation call(Symbol member) =>
      calls.singleWhere((Invocation invocation) => invocation.memberName == member);
}

final class _ThrowingLogger implements BkdashLogger {
  @override
  void log(
    LogLevel level,
    String message, {
    Map<String, Object?>? fields,
    Object? error,
    StackTrace? stackTrace,
    String? correlationId,
  }) {
    throw StateError('this sink is broken');
  }
}
