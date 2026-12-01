import 'dart:convert';
import 'dart:io';

import 'package:bkdash_money/bkdash_money.dart';
import 'package:test/test.dart';

/// Every case here was computed by the backend's own `libs/money`, not by hand:
/// if the two implementations ever disagree, this file names the exact input.
void main() {
  final vectors = jsonDecode(
    File('test/fixtures/money-vectors.json').readAsStringSync(),
  ) as Map<String, Object?>;

  final config = vectors['config']! as Map<String, Object?>;
  final base = config['base']! as Map<String, Object?>;
  final secondary = config['secondary']! as Map<String, Object?>;
  final scale = MoneyScale(
    baseCurrency: base['code']! as String,
    baseDecimals: base['decimals']! as int,
    secondaryCurrency: secondary['code']! as String,
    secondaryDecimals: secondary['decimals']! as int,
  );

  test('the vectors are the ones generated from the backend', () {
    expect(vectors['source'], 'bkdash_backend/libs/money');
    expect(vectors['sourceCommit'], isNotEmpty);
    expect(scale.currencies, ['SYP', 'USD']);
  });

  test('amounts round half-up to the currency scale, like decimal.js', () {
    for (final vector in (vectors['rounding']! as List<Object?>).cast<Map<String, Object?>>()) {
      final money = Money.parse(vector['input']! as String, vector['currency']! as String, scale);
      expect(money.toApiString(), vector['api'], reason: 'input ${vector['input']}');
    }
  });

  test('a zero-decimal currency keeps integers and rounds half-up at .5', () {
    for (final vector in (vectors['roundingBase']! as List<Object?>).cast<Map<String, Object?>>()) {
      final money = Money.parse(vector['input']! as String, vector['currency']! as String, scale);
      expect(money.toApiString(), vector['api'], reason: 'input ${vector['input']}');
    }
  });

  test('a quantity keeps its exact scale', () {
    for (final vector in (vectors['quantities']! as List<Object?>).cast<Map<String, Object?>>()) {
      expect(
        Quantity.parse(vector['input']! as String).toApiString(),
        vector['api'],
        reason: 'input ${vector['input']}',
      );
    }
  });

  test('a line total is quantity × price rounded to the currency', () {
    for (final vector in (vectors['lineTotal']! as List<Object?>).cast<Map<String, Object?>>()) {
      final total = lineTotal(
        Quantity.parse(vector['quantity']! as String),
        UnitPrice.parse(vector['price']! as String, vector['currency']! as String),
        scale,
      );
      expect(total.toApiString(), vector['api'], reason: '$vector');
    }
  });

  test('a document total sums the rounded lines', () {
    for (final vector
        in (vectors['documentTotals']! as List<Object?>).cast<Map<String, Object?>>()) {
      final currency = vector['currency']! as String;
      Money? component(String key) {
        final value = vector[key];
        return value == null ? null : Money.parse(value as String, currency, scale);
      }

      final total = documentTotals(
        currency,
        (vector['lines']! as List<Object?>).cast<String>().map(
          (line) => Money.parse(line, currency, scale),
        ),
        discount: component('discount'),
        deliveryFee: component('deliveryFee'),
        tax: component('tax'),
        scale: scale,
      );
      expect(total.toApiString(), vector['api'], reason: '$vector');
    }
  });

  test('a base amount rounds once at the base currency scale', () {
    for (final vector in (vectors['toBase']! as List<Object?>).cast<Map<String, Object?>>()) {
      final amount = Money.parse(vector['amount']! as String, vector['currency']! as String, scale);
      final converted = toBase(
        amount,
        Rate.parse(vector['fxRate']! as String),
        vector['baseCurrency']! as String,
        scale,
      );
      expect(converted.toApiString(), vector['api'], reason: '$vector');
    }
  });

  test('a settle amount divides the tender base by the settle rate', () {
    for (final vector
        in (vectors['convertSettle']! as List<Object?>).cast<Map<String, Object?>>()) {
      final settled = convertSettle(
        Money.parse(vector['tender']! as String, vector['tenderCurrency']! as String, scale),
        Rate.parse(vector['tenderFxRate']! as String),
        vector['settleCurrency']! as String,
        Rate.parse(vector['settleFxRate']! as String),
        scale,
      );
      expect(settled.toApiString(), vector['api'], reason: '$vector');
    }
  });

  // The backend's own wording is kept in the fixture (`errors`) for reference;
  // the app has its own sentences, so these assertions check the type and the
  // facts the exception carries.
  group('refusals match the backend rules', () {
    test('the fixture still documents the server wording', () {
      final errors = vectors['errors']! as Map<String, Object?>;

      expect(errors['currencyMismatch'], contains('currency mismatch'));
      expect(errors['unknownCurrency'], contains('unknown currency'));
      expect(errors['nonPositiveRate'], contains('must be > 0'));
    });

    test('adding two currencies', () {
      expect(
        () => Money.parse('1', 'USD', scale).add(Money.parse('1', 'SYP', scale)),
        throwsA(
          isA<CurrencyMismatchException>()
              .having((e) => e.left, 'left', 'USD')
              .having((e) => e.right, 'right', 'SYP'),
        ),
      );
    });

    test('an unknown currency', () {
      expect(
        () => Money.parse('1', 'EUR', scale),
        throwsA(
          isA<UnknownCurrencyException>().having(
            (e) => e.known,
            'known',
            containsAll(scale.currencies),
          ),
        ),
      );
    });

    test('a zero exchange rate', () {
      expect(
        () => toBase(Money.parse('1', 'USD', scale), Rate.parse('0.000001'), 'SYP', scale),
        returnsNormally,
        reason: 'a positive rate is fine',
      );
      expect(
        () => toBase(Money.parse('1', 'USD', scale), Rate(Decimal.parse('0.000001')), 'SYP', scale),
        returnsNormally,
      );
      expect(
        () => Rate.parse('0'),
        throwsA(isA<NonPositiveRateException>().having((e) => e.value, 'value', '0')),
      );
    });
  });
}
