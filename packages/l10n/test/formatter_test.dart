import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_l10n/src/l10n/app_localizations_ar.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final scale = MoneyScale(
    baseCurrency: 'SYP',
    baseDecimals: 0,
    secondaryCurrency: 'USD',
    secondaryDecimals: 2,
  );
  final formatter = AppFormatter(
    scale: scale,
    zone: const FactoryZone(Duration(hours: 3)),
    isolateNumbers: false,
  );

  test('formats every number type through one object', () {
    expect(formatter.money(Money.parse('1250.5', 'USD', scale)), '1,250.50');
    expect(formatter.money(Money.parse('-0.05', 'USD', scale)), '-0.05');
    expect(formatter.quantity(Quantity.parse('1.333')), '1.333');
    expect(formatter.unitPrice(UnitPrice.parse('2.5', 'USD')), '2.500000');
    expect(formatter.rate(Rate.parse('15000')), '15,000.000000');
    expect(formatter.percent(Decimal.parse('0.15')), '15.00 %');
    expect(formatter.money(Money.zero('SYP', scale)), '0');
  });

  test('dates come out on the factory clock without the caller converting', () {
    // 22:30 UTC is already 01:30 the next day in the factory (UTC+3).
    final instant = DateTime.utc(2026, 11, 30, 22, 30, 9);

    expect(formatter.dateTime(instant), '01/12/2026 01:30');
    expect(formatter.time(instant), '01:30:09');
    expect(formatter.businessDateOf(instant), BusinessDate(2026, 12, 1));
    expect(formatter.today(instant), BusinessDate(2026, 12, 1));
    expect(formatter.businessDate(BusinessDate(2026, 1, 5)), '05/01/2026');
  });

  test('relative time goes through the same zone and strings', () {
    final now = DateTime.utc(2026, 12, 1, 12);

    expect(
      formatter.relative(
        now.subtract(const Duration(minutes: 5)),
        now: now,
        strings: AppLocalizationsAr(),
      ),
      'قبل 5 دقائق',
    );
  });

  test('the digit setting replaces every digit, numbers and dates alike', () {
    final eastern = formatter.withNumerals(NumeralSystem.easternArabic);

    expect(eastern.numerals, NumeralSystem.easternArabic);
    expect(eastern.money(Money.parse('1250.5', 'USD', scale)), '١,٢٥٠.٥٠');
    expect(eastern.businessDate(BusinessDate(2026, 1, 5)), '٠٥/٠١/٢٠٢٦');
    // The original keeps its own setting.
    expect(formatter.numerals, NumeralSystem.western);
    expect(formatter.businessDate(BusinessDate(2026, 1, 5)), '05/01/2026');
  });

  test('isolates by default, so a signed amount cannot flip in RTL', () {
    final isolated = AppFormatter(scale: scale, zone: const FactoryZone(Duration.zero));

    expect(isolated.money(Money.parse('-1500', 'USD', scale)), startsWith('\u2066'));
    expect(isolated.isolateNumbers, isTrue);
  });
}
