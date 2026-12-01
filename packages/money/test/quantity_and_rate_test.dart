import 'package:bkdash_money/bkdash_money.dart';
import 'package:test/test.dart';

void main() {
  group('Quantity', () {
    test('keeps the exact value, without padding or rounding', () {
      expect(Quantity.parse('1.333').toApiString(), '1.333');
      expect(Quantity.parse('3').toApiString(), '3');
      expect(Quantity.parse('0.001').toApiString(), '0.001');
      expect(Quantity.parse('-2.5').toApiString(), '-2.5');
    });

    test('refuses more places than the type allows', () {
      expect(() => Quantity.parse('1.3335'), throwsFormatException);
      expect(() => Quantity(Decimal.parse('1.3335')), throwsA(isA<InvalidAmountException>()));
      expect(() => Quantity.parse('1.333', decimals: 2), throwsFormatException);
    });

    test('never accepts more than three places, even when the caller asks for more', () {
      // 3 is the contract's `quantityDecimals` and a hard cap: a caller with a
      // mis-read config must not be able to widen the type.
      expect(Quantity.maxDecimals, 3);
      expect(() => Quantity.parse('1.3335', decimals: 6), throwsFormatException);
      expect(
        () => Quantity(Decimal.parse('1.3335'), decimals: 6),
        throwsA(
          isA<InvalidAmountException>().having(
            (e) => e.message,
            'message',
            contains('at most 3 decimal places'),
          ),
        ),
      );
      expect(Quantity.parse('1.333', decimals: 6).toApiString(), '1.333');
      expect(Quantity.parse('1.33', decimals: 2).toApiString(), '1.33');
    });

    test('refuses a JSON number', () {
      expect(() => Quantity.fromJson(3), throwsFormatException);
      expect(Quantity.fromJson('3').toApiString(), '3');
    });

    test('compares by value', () {
      expect(Quantity.parse('1.5').compareTo(Quantity.parse('1.6')), lessThan(0));
      expect(Quantity.parse('1.5'), Quantity.parse('1.500'));
    });

    test('is a value: equal, hashable and printable', () {
      final quantity = Quantity.parse('1.5');

      expect(quantity, Quantity(Decimal.parse('1.5')));
      expect(quantity.hashCode, Quantity.parse('1.5').hashCode);
      expect(quantity.toString(), '1.5');
    });
  });

  group('UnitPrice', () {
    test('is fixed at six places and keeps its currency', () {
      final price = UnitPrice.parse('2.5', 'usd');

      expect(price.toApiString(), '2.500000');
      expect(price.currency, 'USD');
      expect(price.toString(), 'USD 2.500000');
    });

    test('allows six places but not seven', () {
      expect(UnitPrice.parse('1.234567', 'USD').toApiString(), '1.234567');
      expect(() => UnitPrice.parse('1.2345678', 'USD'), throwsFormatException);
    });

    test('compares only within one currency', () {
      expect(UnitPrice.parse('1', 'USD').compareTo(UnitPrice.parse('2', 'USD')), lessThan(0));
      expect(
        () => UnitPrice.parse('1', 'USD').compareTo(UnitPrice.parse('1', 'SYP')),
        throwsA(isA<CurrencyMismatchException>()),
      );
    });

    test('refuses a JSON number', () {
      expect(() => UnitPrice.fromJson(1.5, 'USD'), throwsFormatException);
      expect(UnitPrice.fromJson('1.5', 'USD').toApiString(), '1.500000');
    });

    test('is a value: equal by currency and amount, hashable and printable', () {
      final price = UnitPrice.parse('1.5', 'USD');

      expect(price, UnitPrice.parse('1.50', 'USD'));
      expect(price.hashCode, UnitPrice.parse('1.5', 'USD').hashCode);
      expect(price.toString(), 'USD 1.500000');
      expect(price, isNot(UnitPrice.parse('1.5', 'SYP')));
    });
  });

  group('Rate', () {
    test('must be positive and serialises at the rate scale', () {
      expect(Rate.parse('15000').toApiString(), '15000.000000');
      expect(Rate.parse('0.000001').toApiString(), '0.000001');
      expect(() => Rate.parse('0'), throwsA(isA<NonPositiveRateException>()));
      expect(() => Rate.parse('-15000'), throwsA(isA<NonPositiveRateException>()));
      expect(() => Rate(Decimal.zero), throwsA(isA<NonPositiveRateException>()));
    });

    test('refuses more than six places', () {
      expect(() => Rate.parse('1.2345678'), throwsFormatException);
    });

    test('refuses a JSON number and compares by value', () {
      expect(() => Rate.fromJson(1), throwsFormatException);
      expect(Rate.fromJson('1').toApiString(), '1.000000');
      expect(Rate.parse('1').compareTo(Rate.parse('2')), lessThan(0));
      expect(Rate.parse('1'), Rate.parse('1.0'));
    });

    test('is a value: hashable and printable', () {
      final rate = Rate.parse('15000');

      expect(rate.hashCode, Rate.parse('15000.0').hashCode);
      expect(rate.toString(), '15000.000000');
    });
  });
}
