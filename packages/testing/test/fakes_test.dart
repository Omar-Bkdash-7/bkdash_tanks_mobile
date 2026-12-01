import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FakeClock', () {
    test('starts at the kit default and moves only when told', () {
      final clock = FakeClock();

      expect(clock.now(), FakeClock.defaultInstant);
      expect(clock.now(), DateTime.utc(2026, 1, 1));
      expect(clock.now(), clock.now());
    });

    test('advances, jumps and normalises to UTC', () {
      final clock = FakeClock(DateTime(2026, 3, 4, 5));

      expect(clock.now(), DateTime(2026, 3, 4, 5).toUtc());
      clock.advance(const Duration(hours: 26));
      expect(clock.now(), DateTime(2026, 3, 4, 5).toUtc().add(const Duration(hours: 26)));
      clock.setTo(DateTime.utc(2027, 1, 1));
      expect(clock.now(), DateTime.utc(2027, 1, 1));
      expect(clock.now().isUtc, isTrue);
    });

    test('offers the instants a screen test needs around "now"', () {
      final clock = FakeClock(DateTime.utc(2026, 12, 1, 12));

      expect(clock.before(const Duration(minutes: 5)), DateTime.utc(2026, 12, 1, 11, 55));
      expect(clock.after(const Duration(days: 1)), DateTime.utc(2026, 12, 2, 12));
      expect(clock.now(), DateTime.utc(2026, 12, 1, 12), reason: 'helpers do not move it');
    });
  });

  group('ids', () {
    test('are canonical UUIDs that never change between runs', () {
      final ids = fixedIds(count: 2);

      expect(ids.newId(), '00000000-0000-4000-8000-000000000001');
      expect(ids.newId(), '00000000-0000-4000-8000-000000000002');
      expect(ids.newId, throwsStateError);
      expect(
        fixedIds(count: 1).newId(),
        matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')),
      );
    });

    test('sequential ids are readable', () {
      final ids = sequentialIds(3, prefix: 'line');

      expect(ids.newId(), 'line-1');
      expect(ids.newId(), 'line-2');
      expect(ids.newId(), 'line-3');
      expect(sequentialIds(1).newId(), 'id-1');
    });
  });

  group('RecordingLogger', () {
    test('keeps every field of a record', () {
      final logger = RecordingLogger();
      final trace = StackTrace.current;

      logger.log(
        LogLevel.error,
        'save failed',
        fields: {'orderNo': 'O-1'},
        error: StateError('boom'),
        stackTrace: trace,
        correlationId: 'c-9',
      );

      final record = logger.single;
      expect(record.level, LogLevel.error);
      expect(record.message, 'save failed');
      expect(record.fields, {'orderNo': 'O-1'});
      expect(record.error, isA<StateError>());
      expect(record.stackTrace, trace);
      expect(record.correlationId, 'c-9');
      expect(record.toString(), contains('error: save failed'));
    });

    test('filters by level and can be cleared', () {
      final logger = RecordingLogger()
        ..log(LogLevel.debug, 'a')
        ..log(LogLevel.warning, 'b')
        ..log(LogLevel.warning, 'c');

      expect(logger.messages, ['a', 'b', 'c']);
      expect(logger.at(LogLevel.warning).map((e) => e.message), ['b', 'c']);
      expect(logger.has(LogLevel.error), isFalse);
      expect(logger.has(LogLevel.debug), isTrue);

      logger.clear();
      expect(logger.records, isEmpty);
    });

    test('behind RedactingLogger it never sees a secret', () {
      final sink = RecordingLogger();
      final logger = RedactingLogger(inner: sink);

      logger.log(LogLevel.info, 'otp sent to omar@bkdash.local', fields: {'otp': '123456'});

      expect(sink.single.message, 'otp sent to o***@bkdash.local');
      expect(sink.single.fields, {'otp': LogRedactor.mask});
    });

    test('single fails loudly when the count is not one', () {
      final logger = RecordingLogger();

      expect(() => logger.single, throwsStateError);
      logger.log(LogLevel.info, 'one');
      expect(logger.single.message, 'one');
      logger.log(LogLevel.info, 'two');
      expect(() => logger.single, throwsStateError);
    });
  });
}
