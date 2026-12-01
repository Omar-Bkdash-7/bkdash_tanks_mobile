import 'package:bkdash_money/bkdash_money.dart';
import 'package:test/test.dart';

void main() {
  final scale = MoneyScale(
    baseCurrency: 'SYP',
    baseDecimals: 0,
    secondaryCurrency: 'USD',
    secondaryDecimals: 2,
  );

  group('MoneyScale', () {
    test('normalises codes and answers the exponent', () {
      expect(scale.decimalsOf(' usd '), 2);
      expect(scale.decimalsOf('SYP'), 0);
      expect(MoneyScale.canonicalCode(' syp '), 'SYP');
      expect(scale.knows('Usd'), isTrue);
      expect(scale.knows('EUR'), isFalse);
    });

    test('refuses an unknown currency instead of defaulting', () {
      expect(
        () => scale.decimalsOf('EUR'),
        throwsA(
          isA<UnknownCurrencyException>().having((e) => e.currency, 'currency', 'EUR').having(
            (e) => e.known,
            'known',
            ['SYP', 'USD'],
          ),
        ),
      );
    });

    test('refuses a bad pair at construction', () {
      expect(
        () => MoneyScale(
          baseCurrency: 'US',
          baseDecimals: 2,
          secondaryCurrency: 'USD',
          secondaryDecimals: 2,
        ),
        throwsA(isA<InvalidAmountException>()),
      );
      expect(
        () => MoneyScale(
          baseCurrency: 'SYP',
          baseDecimals: 5,
          secondaryCurrency: 'USD',
          secondaryDecimals: 2,
        ),
        throwsA(isA<InvalidAmountException>()),
      );
      expect(
        () => MoneyScale(
          baseCurrency: 'USD',
          baseDecimals: 2,
          secondaryCurrency: 'usd',
          secondaryDecimals: 2,
        ),
        throwsA(isA<InvalidAmountException>()),
      );
    });
  });

  group('Money', () {
    test('rounds on construction and serialises at the scale', () {
      expect(Money.parse('1.005', 'USD', scale).toApiString(), '1.01');
      expect(Money.parse('-1.005', 'USD', scale).toApiString(), '-1.01');
      expect(Money.parse('1249', 'USD', scale).toApiString(), '1249.00');
      expect(Money.parse('0.004', 'USD', scale).toApiString(), '0.00');
      expect(Money.parse('1499.6', 'SYP', scale).toApiString(), '1500');
      expect(Money.parse(' 12.5 ', 'usd', scale).toApiString(), '12.50');
      expect(Money.parse('12٫5', 'USD', scale).toApiString(), '12.50');
    });

    test('refuses what the contract would not send', () {
      for (final bad in ['1e3', '1,000', '+1', '1.', '.5', 'NaN', 'Infinity', '', 'abc']) {
        expect(() => Money.parse(bad, 'USD', scale), throwsFormatException, reason: bad);
      }
    });

    test('fromJson accepts strings and refuses numbers', () {
      expect(Money.fromJson('1250.5', 'USD', scale).toApiString(), '1250.50');
      expect(() => Money.fromJson(1250.5, 'USD', scale), throwsFormatException);
      expect(() => Money.fromJson(null, 'USD', scale), throwsFormatException);
      expect(
        () => Money.fromJson('1250.005', 'USD', scale),
        throwsFormatException,
        reason: 'a response has no reason to carry half a cent',
      );
    });

    test('add and subtract keep the scale and are exact in both directions', () {
      final a = Money.parse('0.10', 'USD', scale);
      final b = Money.parse('0.20', 'USD', scale);

      expect(a.add(b).toApiString(), '0.30');
      expect(a.add(b).subtract(b), a);
      expect(a.subtract(a).isZero, isTrue);
    });

    test('a cent does not appear out of the addition of cents', () {
      final cents = Money.parse('0.01', 'USD', scale);

      expect(cents.add(cents).add(cents).toApiString(), '0.03');
    });

    test('operations refuse a currency mismatch', () {
      final usd = Money.parse('1', 'USD', scale);
      final syp = Money.parse('1', 'SYP', scale);

      expect(() => usd.add(syp), throwsA(isA<CurrencyMismatchException>()));
      expect(() => usd.subtract(syp), throwsA(isA<CurrencyMismatchException>()));
      expect(() => usd.compareTo(syp), throwsA(isA<CurrencyMismatchException>()));
    });

    test('compares, signs and normalises', () {
      final small = Money.parse('1.00', 'USD', scale);
      final big = Money.parse('1.01', 'USD', scale);

      expect(small.compareTo(big), lessThan(0));
      expect(big.compareTo(small), greaterThan(0));
      expect(small.isPositive, isTrue);
      expect(small.negate().isNegative, isTrue);
      expect(small.negate().abs(), small);
      expect(Money.zero('USD', scale).isZero, isTrue);
      expect(Money.zero('USD', scale).toApiString(), '0.00');
    });

    test('is equal by currency and amount, and hashes the same way', () {
      expect(Money.parse('1', 'USD', scale), Money.parse('1.000', 'USD', scale));
      expect(Money.parse('1', 'USD', scale).hashCode, Money.parse('1.00', 'USD', scale).hashCode);
      expect(Money.parse('1', 'USD', scale), isNot(Money.parse('1', 'SYP', scale)));
      expect(Money.parse('1', 'USD', scale).equals(Money.parse('1.00', 'USD', scale)), isTrue);
    });

    test('prints the API form, never an exponent', () {
      expect(Money.parse('0.000001', 'USD', scale).toString(), '0.00');
      expect(Money.parse('1000000', 'SYP', scale).toString(), '1000000');
    });

    test('the exception names itself, so a log line is identifiable', () {
      expect(
        const CurrencyMismatchException(left: 'USD', right: 'SYP', operation: 'add').toString(),
        startsWith('CurrencyMismatchException: currency mismatch'),
      );
      expect(const InvalidAmountException('bad').toString(), 'InvalidAmountException: bad');
    });
  });

  group('documentTotals', () {
    test('refuses a component in another currency', () {
      expect(
        () => documentTotals(
          'USD',
          [Money.parse('1', 'USD', scale)],
          discount: Money.parse('1', 'SYP', scale),
          scale: scale,
        ),
        throwsA(
          isA<CurrencyMismatchException>().having((e) => e.operation, 'operation', 'discount'),
        ),
      );
      expect(
        () => documentTotals('USD', [Money.parse('1', 'SYP', scale)], scale: scale),
        throwsA(isA<CurrencyMismatchException>().having((e) => e.operation, 'operation', 'line')),
      );
    });
  });
}
