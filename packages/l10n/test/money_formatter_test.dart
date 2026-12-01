import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final scale = MoneyScale(
    baseCurrency: 'SYP',
    baseDecimals: 0,
    secondaryCurrency: 'USD',
    secondaryDecimals: 2,
  );
  const plain = MoneyFormatter(isolateNumbers: false);
  const isolated = MoneyFormatter();

  Money usd(String value) => Money.parse(value, 'USD', scale);
  Money syp(String value) => Money.parse(value, 'SYP', scale);

  group('amounts', () {
    test('groups thousands and keeps the currency decimals', () {
      expect(plain.format(usd('1250.5')), '1,250.50');
      expect(plain.format(usd('1250000')), '1,250,000.00');
      expect(plain.format(usd('999.99')), '999.99');
      expect(plain.format(usd('1000')), '1,000.00');
    });

    test('a zero-decimal currency shows no fraction', () {
      expect(plain.format(syp('1500000')), '1,500,000');
      expect(plain.format(Money.zero('SYP', scale)), '0');
    });

    test('zero and negatives keep their sign', () {
      expect(plain.format(Money.zero('USD', scale)), '0.00');
      expect(plain.format(usd('-1500')), '-1,500.00');
      expect(plain.format(usd('-0.05')), '-0.05');
    });

    test('never scientific notation, however large', () {
      final huge = Money.parse('123456789012345.67', 'USD', scale);

      expect(plain.format(huge), '123,456,789,012,345.67');
    });

    test('wraps the number in an LTR isolate by default, so -1,500 cannot flip', () {
      final rtl = MoneyFormatter(numerals: NumeralSystem.easternArabic).format(usd('-1500'));

      expect(rtl.startsWith(lri), isTrue, reason: 'the isolate must open the run');
      expect(rtl.endsWith(pdi), isTrue);
      expect(stripBidiMarks(rtl), '-١,٥٠٠.٠٠');
      // Without the isolate the same string is what a naive formatter produces.
      expect(isolated.format(usd('1500')), '\u20661,500.00\u2069');
    });

    test('eastern digits are an explicit setting, applied after grouping', () {
      const formatter = MoneyFormatter(
        numerals: NumeralSystem.easternArabic,
        groupingSeparator: '٬',
        isolateNumbers: false,
      );

      expect(formatter.format(usd('1250.5')), '١٬٢٥٠.٥٠');
      expect(formatter.format(syp('1500000')), '١٬٥٠٠٬٠٠٠');
    });

    test('the separators are the formatter settings, not the platform locale', () {
      const formatter = MoneyFormatter(
        decimalSeparator: ',',
        groupingSeparator: '.',
        isolateNumbers: false,
      );

      expect(formatter.format(usd('1250.5')), '1.250,50');
    });
  });

  group('quantities, prices and rates', () {
    test('a quantity keeps exactly the places it carries', () {
      expect(plain.formatQuantity(Quantity.parse('1.333')), '1.333');
      expect(plain.formatQuantity(Quantity.parse('3')), '3');
      expect(plain.formatQuantity(Quantity.parse('12500.5')), '12,500.5');
    });

    test('a price is shown at the price scale', () {
      expect(plain.formatUnitPrice(UnitPrice.parse('2.5', 'USD')), '2.500000');
      expect(plain.formatUnitPrice(UnitPrice.parse('1234567.891', 'USD')), '1,234,567.891000');
    });

    test('a rate is shown at the rate scale', () {
      expect(plain.formatRate(Rate.parse('15000')), '15,000.000000');
      expect(plain.formatRate(Rate.parse('0.000001')), '0.000001');
    });

    test('a percentage multiplies by a hundred and keeps its symbol', () {
      expect(plain.formatPercent(Decimal.parse('0.15')), '15.00 %');
      expect(plain.formatPercent(Decimal.parse('0.1525'), decimals: 1), '15.3 %');
      const arabic = MoneyFormatter(isolateNumbers: false);
      expect(arabic.formatPercent(Decimal.parse('0.15'), symbol: '٪'), '15.00 ٪');
    });
  });

  test('a field typed in Eastern digits can be turned back into ASCII', () {
    // The keypad may produce ٠١٢; the parser and the API only accept 012.
    expect(NumeralSystem.easternArabic.toWestern('١٢٣٤'), '1234');
    expect(NumeralSystem.western.toWestern('1234'), '1234');
    expect(NumeralSystem.easternArabic.apply(''), '');
  });

  test('the API string and the display string are different by design', () {
    final money = usd('1250.5');

    expect(money.toApiString(), '1250.50');
    expect(plain.format(money), '1,250.50');
  });
}
