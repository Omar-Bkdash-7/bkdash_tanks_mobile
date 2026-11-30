import 'package:bkdash_core/bkdash_core.dart';
import 'package:test/test.dart';

void main() {
  group('construction', () {
    test('keeps the three fields and prints the contract format', () {
      final date = BusinessDate(2026, 11, 30);

      expect(date.year, 2026);
      expect(date.month, 11);
      expect(date.day, 30);
      expect(date.iso8601, '2026-11-30');
      expect(date.toString(), '2026-11-30');
      expect(date.asUtcInstant, DateTime.utc(2026, 11, 30));
    });

    test('pads a single-digit month and day', () {
      expect(BusinessDate(2026, 1, 5).iso8601, '2026-01-05');
    });

    test('rejects dates that do not exist', () {
      expect(() => BusinessDate(2026, 2, 29), throwsArgumentError);
      expect(() => BusinessDate(2026, 4, 31), throwsArgumentError);
      expect(() => BusinessDate(2026, 13, 1), throwsArgumentError);
      expect(() => BusinessDate(2026, 0, 1), throwsArgumentError);
      expect(() => BusinessDate(2026, 1, 0), throwsArgumentError);
      expect(() => BusinessDate(1899, 12, 31), throwsArgumentError);
      expect(() => BusinessDate(3000, 1, 1), throwsArgumentError);
    });

    test('accepts the leap day of a leap year only', () {
      expect(BusinessDate(2028, 2, 29).iso8601, '2028-02-29');
      expect(() => BusinessDate(2027, 2, 29), throwsArgumentError);
    });
  });

  group('parse', () {
    test('reads YYYY-MM-DD and trims', () {
      expect(BusinessDate.parse('2026-11-30'), BusinessDate(2026, 11, 30));
      expect(BusinessDate.parse(' 2026-01-01 '), BusinessDate(2026, 1, 1));
    });

    test('rejects anything else with a FormatException', () {
      for (final bad in ['30-11-2026', '2026-11', '2026-11-30T00:00:00Z', '20261130', '']) {
        expect(() => BusinessDate.parse(bad), throwsFormatException, reason: bad);
      }
    });
  });

  test('fromDateTime takes the fields of the instant as given', () {
    expect(
      BusinessDate.fromDateTime(DateTime.utc(2026, 11, 30, 23, 59)),
      BusinessDate(2026, 11, 30),
    );
    expect(BusinessDate.fromDateTime(DateTime(2026, 12, 1, 0, 0)), BusinessDate(2026, 12, 1));
  });

  group('arithmetic', () {
    test('addDays crosses months, years and leap days', () {
      expect(BusinessDate(2026, 11, 30).addDays(1), BusinessDate(2026, 12, 1));
      expect(BusinessDate(2026, 12, 31).addDays(1), BusinessDate(2027, 1, 1));
      expect(BusinessDate(2028, 2, 28).addDays(1), BusinessDate(2028, 2, 29));
      expect(BusinessDate(2026, 1, 1).addDays(-1), BusinessDate(2025, 12, 31));
      expect(BusinessDate(2026, 1, 1).addDays(0), BusinessDate(2026, 1, 1));
    });

    test('differenceInDays is signed', () {
      expect(BusinessDate(2026, 12, 1).differenceInDays(BusinessDate(2026, 11, 30)), 1);
      expect(BusinessDate(2026, 11, 30).differenceInDays(BusinessDate(2026, 12, 1)), -1);
      expect(BusinessDate(2026, 1, 1).differenceInDays(BusinessDate(2025, 12, 1)), 31);
    });
  });

  test('compares by calendar day', () {
    final earlier = BusinessDate(2026, 11, 29);
    final later = BusinessDate(2026, 11, 30);

    expect(earlier.compareTo(later), lessThan(0));
    expect(later.compareTo(earlier), greaterThan(0));
    expect(earlier.isBefore(later), isTrue);
    expect(later.isAfter(earlier), isTrue);
    expect(earlier.isBefore(earlier), isFalse);
    expect([later, earlier]..sort(), [earlier, later]);
  });

  test('is equal by value and hashable in a set', () {
    expect(BusinessDate(2026, 11, 30), BusinessDate(2026, 11, 30));
    expect(BusinessDate(2026, 11, 30).hashCode, BusinessDate(2026, 11, 30).hashCode);
    expect(BusinessDate(2026, 11, 30), isNot(BusinessDate(2026, 11, 29)));
    expect({BusinessDate(2026, 11, 30), BusinessDate(2026, 11, 30)}, hasLength(1));
  });
}
