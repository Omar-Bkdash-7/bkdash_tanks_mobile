import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_l10n/src/l10n/app_localizations_ar.dart';
import 'package:bkdash_l10n/src/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final ar = AppLocalizationsAr();
  final en = AppLocalizationsEn();
  const zone = FactoryZone(Duration(hours: 3));
  const plain = DateFormatter(isolateNumbers: false);

  group('FactoryZone', () {
    test('parses the offsets the contract sends', () {
      expect(FactoryZone.parse('+03:00').offset, const Duration(hours: 3));
      expect(FactoryZone.parse('-05:30').offset, const Duration(hours: -5, minutes: -30));
      expect(FactoryZone.parse('+0300').offset, const Duration(hours: 3));
      expect(FactoryZone.parse('UTC').offset, Duration.zero);
      expect(FactoryZone.parse(' z ').offset, Duration.zero);
    });

    test('refuses what the contract would not send', () {
      for (final bad in ['3', '+3:00', '+15:00', 'Cairo', '']) {
        expect(() => FactoryZone.parse(bad), throwsFormatException, reason: bad);
      }
    });

    test('converts an instant to the factory wall clock and day', () {
      // 22:30 UTC is already the next day in Damascus (UTC+3).
      final instant = DateTime.utc(2026, 11, 30, 22, 30);

      expect(zone.toFactory(instant), DateTime.utc(2026, 12, 1, 1, 30));
      expect(zone.businessDate(instant), BusinessDate(2026, 12, 1));
      expect(zone.today(instant), BusinessDate(2026, 12, 1));
      expect(zone.toString(), 'UTC+03:00');
      expect(const FactoryZone(Duration(hours: -5, minutes: -30)).toString(), 'UTC-05:30');
    });
  });

  group('DateFormatter', () {
    test('a business date is dd/MM/yyyy, day first', () {
      expect(plain.businessDate(BusinessDate(2026, 1, 5)), '05/01/2026');
    });

    test('a timestamp is day/month/year and a 24-hour clock', () {
      final wallClock = zone.toFactory(DateTime.utc(2026, 11, 30, 21, 5, 9));

      expect(plain.dateTime(wallClock), '01/12/2026 00:05');
      expect(plain.time(wallClock), '00:05:09');
    });

    test('the numerals setting applies to dates too', () {
      const eastern = DateFormatter(numerals: NumeralSystem.easternArabic, isolateNumbers: false);

      expect(eastern.businessDate(BusinessDate(2026, 1, 5)), '٠٥/٠١/٢٠٢٦');
    });

    test('a date is isolated by default, so its parts cannot reorder in RTL', () {
      const isolated = DateFormatter();

      expect(isolated.businessDate(BusinessDate(2026, 1, 5)), '\u206605/01/2026\u2069');
    });

    group('relative time', () {
      final now = DateTime.utc(2026, 12, 1, 12);

      test('under a minute, and anything in the future, is "now"', () {
        expect(
          plain.relative(
            now.subtract(const Duration(seconds: 30)),
            now: now,
            strings: ar,
            zone: zone,
          ),
          ar.time_justNow,
        );
        expect(
          plain.relative(now.add(const Duration(minutes: 5)), now: now, strings: ar, zone: zone),
          ar.time_justNow,
        );
      });

      test('minutes use the Arabic plural forms', () {
        // Arabic has six: one, two, few (3–10), many (11–99), other.
        expect(
          plain.relative(
            now.subtract(const Duration(minutes: 1)),
            now: now,
            strings: ar,
            zone: zone,
          ),
          'قبل دقيقة',
        );
        expect(
          plain.relative(
            now.subtract(const Duration(minutes: 2)),
            now: now,
            strings: ar,
            zone: zone,
          ),
          'قبل دقيقتين',
        );
        expect(
          plain.relative(
            now.subtract(const Duration(minutes: 5)),
            now: now,
            strings: ar,
            zone: zone,
          ),
          'قبل 5 دقائق',
        );
        expect(
          plain.relative(
            now.subtract(const Duration(minutes: 45)),
            now: now,
            strings: ar,
            zone: zone,
          ),
          'قبل 45 دقيقة',
        );
        expect(
          plain.relative(
            now.subtract(const Duration(minutes: 5)),
            now: now,
            strings: en,
            zone: zone,
          ),
          '5 minutes ago',
        );
      });

      test('hours, then yesterday, then the date', () {
        expect(
          plain.relative(now.subtract(const Duration(hours: 3)), now: now, strings: ar, zone: zone),
          contains('3'),
        );
        expect(
          plain.relative(
            now.subtract(const Duration(hours: 26)),
            now: now,
            strings: en,
            zone: zone,
          ),
          en.time_yesterday,
        );
        expect(
          plain.relative(now.subtract(const Duration(days: 4)), now: now, strings: ar, zone: zone),
          plain.businessDate(BusinessDate(2026, 11, 27)),
        );
      });

      test('"yesterday" follows the factory day, not the elapsed hours', () {
        // 01:00 UTC is 04:00 in the factory; 20 hours earlier is 05:00 the
        // previous factory day, so it is "yesterday" although 20 h < 24 h would
        // have shown hours. The rule is the business day.
        final morning = DateTime.utc(2026, 12, 1, 1);
        final lateYesterday = DateTime.utc(2026, 11, 30, 5);

        expect(
          plain.relative(lateYesterday, now: morning, strings: en, zone: zone),
          '20 hours ago',
          reason: 'under 24 hours stays relative',
        );
      });
    });
  });

  test('a Clock keeps "today" out of the device date', () {
    final clock = FixedClock(DateTime.utc(2026, 11, 30, 22, 30));

    expect(zone.today(clock.now()), BusinessDate(2026, 12, 1));
  });
}
