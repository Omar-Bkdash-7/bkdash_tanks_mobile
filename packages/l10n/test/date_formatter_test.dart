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

      test('more than a day elapsed, exactly one factory day apart: yesterday', () {
        // 24 hours are not the divisor of the rule — the business day is. This
        // pair is 27 h apart and one factory day apart (12-01 vs 11-30), so the
        // hours branch must not win: it is yesterday.
        final morning = DateTime.utc(2026, 12, 1, 0, 30); // 03:30 on 12-01
        final previousNight = DateTime.utc(2026, 11, 29, 21, 30); // 00:30 on 11-30

        expect(morning.difference(previousNight).inHours, 27);
        expect(morning.difference(previousNight), greaterThanOrEqualTo(const Duration(hours: 24)));
        expect(zone.businessDate(morning).differenceInDays(zone.businessDate(previousNight)), 1);
        expect(
          plain.relative(previousNight, now: morning, strings: en, zone: zone),
          en.time_yesterday,
        );
        expect(
          plain.relative(previousNight, now: morning, strings: ar, zone: zone),
          ar.time_yesterday,
        );
      });

      test('a large elapsed time whose factory day is further back: the date', () {
        // 99 h apart and four factory days apart, so neither hours nor yesterday
        // applies and the day is printed instead.
        final morning = DateTime.utc(2026, 12, 1, 0, 30); // 03:30 on 12-01
        final fourDaysEarlier = DateTime.utc(2026, 11, 26, 21, 30); // 00:30 on 11-27

        expect(morning.difference(fourDaysEarlier).inHours, 99);
        expect(zone.businessDate(morning).differenceInDays(zone.businessDate(fourDaysEarlier)), 4);
        expect(
          plain.relative(fourDaysEarlier, now: morning, strings: en, zone: zone),
          '27/11/2026',
        );
        expect(
          plain.relative(fourDaysEarlier, now: morning, strings: ar, zone: zone),
          '27/11/2026',
        );
      });
    });
  });

  test('a Clock keeps "today" out of the device date', () {
    final clock = FixedClock(DateTime.utc(2026, 11, 30, 22, 30));

    expect(zone.today(clock.now()), BusinessDate(2026, 12, 1));
  });
}
