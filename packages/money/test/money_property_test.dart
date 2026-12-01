import 'dart:math';

import 'package:bkdash_money/bkdash_money.dart';
import 'package:test/test.dart';

/// Properties that must hold for any amount, checked over a seeded sample so a
/// failure is reproducible (`Random(20261130)` always yields the same cases).
void main() {
  final scale = MoneyScale(
    baseCurrency: 'SYP',
    baseDecimals: 0,
    secondaryCurrency: 'USD',
    secondaryDecimals: 2,
  );
  final random = Random(20261130);

  /// A random amount with at most four decimals, written the way the API would.
  String randomAmount(int maxWhole) {
    final whole = random.nextInt(maxWhole);
    final fraction = random.nextInt(10000);
    return '$whole.${fraction.toString().padLeft(4, '0')}';
  }

  final samples = [for (var i = 0; i < 300; i++) randomAmount(100000)];

  test('parse(toApiString(x)) round-trips at the currency scale', () {
    for (final input in samples) {
      final money = Money.parse(input, 'USD', scale);
      expect(Money.parse(money.toApiString(), 'USD', scale), money, reason: input);
    }
  });

  test('rounding a rounded amount changes nothing', () {
    for (final input in samples) {
      final money = Money.parse(input, 'USD', scale);
      expect(Money(money.amount, 'USD', scale).toApiString(), money.toApiString());
    }
  });

  test('addition is associative and commutative at the currency scale', () {
    for (var i = 0; i + 2 < samples.length; i += 3) {
      final a = Money.parse(samples[i], 'USD', scale);
      final b = Money.parse(samples[i + 1], 'USD', scale);
      final c = Money.parse(samples[i + 2], 'USD', scale);

      expect(a.add(b).add(c), a.add(b.add(c)), reason: '$a $b $c');
      expect(a.add(b), b.add(a), reason: '$a $b');
    }
  });

  test('subtracting what was added returns the original amount', () {
    for (var i = 0; i + 1 < samples.length; i += 2) {
      final a = Money.parse(samples[i], 'USD', scale);
      final b = Money.parse(samples[i + 1], 'USD', scale);

      expect(a.add(b).subtract(b), a, reason: '$a + $b - $b');
      expect(a.subtract(b).add(b), a, reason: '$a - $b + $b');
    }
  });

  test('a line total equals the rounded product of quantity and price', () {
    for (var i = 0; i + 1 < samples.length; i += 2) {
      final quantity = Quantity.parse(
        '${random.nextInt(1000)}.${random.nextInt(1000).toString().padLeft(3, '0')}',
      );
      final price = UnitPrice.parse(randomAmount(10000), 'USD');

      // The server multiplies by the price rounded to the currency, so the
      // property is the product of the quantity and the order price.
      final orderPrice = Money(price.value, price.currency, scale);
      expect(
        lineTotal(quantity, price, scale),
        Money(quantity.value * orderPrice.amount, 'USD', scale),
        reason: '${quantity.toApiString()} × ${price.toApiString()}',
      );
    }
  });

  test('a quantity keeps its value through the API string', () {
    for (var i = 0; i < 200; i++) {
      final value = '${random.nextInt(1000)}.${random.nextInt(1000).toString().padLeft(3, '0')}';
      final quantity = Quantity.parse(value);

      expect(Quantity.parse(quantity.toApiString()), quantity, reason: value);
    }
  });

  test('converting to base never changes the sign', () {
    for (final input in samples.take(100)) {
      final money = Money.parse(input, 'USD', scale);
      final base = toBase(money, Rate.parse('15000'), 'SYP', scale);

      expect(base.isNegative, money.isNegative, reason: input);
      expect(base.isZero, money.isZero, reason: input);
    }
  });

  test('negating twice is the identity', () {
    for (final input in samples.take(100)) {
      final money = Money.parse(input, 'USD', scale);

      expect(money.negate().negate(), money, reason: input);
    }
  });
}
