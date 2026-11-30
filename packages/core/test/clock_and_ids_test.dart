import 'package:bkdash_core/bkdash_core.dart';
import 'package:test/test.dart';

void main() {
  group('Clock', () {
    test('the system clock answers in UTC', () {
      final now = const SystemClock().now();

      expect(now.isUtc, isTrue);
      expect(now.difference(DateTime.now().toUtc()).inSeconds.abs(), lessThan(5));
    });

    test('a fixed clock stands still until it is moved', () {
      final clock = FixedClock(DateTime.utc(2026, 11, 30, 12));
      final start = clock.now();

      expect(start, DateTime.utc(2026, 11, 30, 12));
      expect(clock.now(), start);

      clock.advance(const Duration(minutes: 90));
      expect(clock.now(), DateTime.utc(2026, 11, 30, 13, 30));

      clock.set(DateTime.utc(2027, 1, 1));
      expect(clock.now(), DateTime.utc(2027, 1, 1));
    });

    test('a fixed clock converts a local instant to UTC once', () {
      final local = DateTime(2026, 11, 30, 12);
      final clock = FixedClock(local);

      expect(clock.now(), local.toUtc());
      expect(clock.now().isUtc, isTrue);
    });
  });

  group('IdGenerator', () {
    final uuid = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

    test('generates canonical version-4 UUIDs', () {
      final generator = UuidV4Generator();

      for (var i = 0; i < 200; i++) {
        expect(generator.newId(), matches(uuid));
      }
    });

    test('does not repeat itself in a thousand draws', () {
      final generator = UuidV4Generator();
      final ids = {for (var i = 0; i < 1000; i++) generator.newId()};

      expect(ids, hasLength(1000));
    });

    test('a fixed generator returns the ids it was given, then fails', () {
      final generator = FixedIdGenerator(['a', 'b']);

      expect(generator.newId(), 'a');
      expect(generator.newId(), 'b');
      expect(generator.newId, throwsStateError);
    });
  });

  group('KeyGenerator', () {
    test('makes 32 hex characters and never repeats in a thousand draws', () {
      final generator = RandomKeyGenerator();
      final keys = {for (var i = 0; i < 1000; i++) generator.newKey()};

      expect(keys, hasLength(1000));
      for (final key in keys.take(50)) {
        expect(key, matches(RegExp(r'^[0-9a-f]{32}$')));
      }
    });
  });
}
