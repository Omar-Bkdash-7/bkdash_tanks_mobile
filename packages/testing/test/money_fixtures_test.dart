import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:flutter_test/flutter_test.dart';

/// The fixtures are only useful if they still describe the backend, so this
/// suite replays every generated vector through the money package.
void main() {
  final fixtures = MoneyFixtures();
  final vectors = fixtures.vectors;

  test('the vectors are generated, and say where from', () {
    expect(vectors.sourceCommit, isNotEmpty);
    expect(vectors.baseCurrency, 'SYP');
    expect(vectors.secondaryCurrency, 'USD');
    expect(vectors.rounding, isNotEmpty);
    expect(vectors.quantities, isNotEmpty);
    expect(vectors.lineTotal, isNotEmpty);
    expect(vectors.documentTotals, isNotEmpty);
    expect(vectors.toBase, isNotEmpty);
    expect(vectors.convertSettle, isNotEmpty);
  });

  test('the scale is the pair the vectors were computed with', () {
    expect(fixtures.scale.baseCurrency, vectors.baseCurrency);
    expect(fixtures.scale.secondaryCurrency, vectors.secondaryCurrency);
    expect(fixtures.scale.decimalsOf(vectors.secondaryCurrency), vectors.secondaryDecimals);
    expect(fixtures.scale.decimalsOf(vectors.baseCurrency), vectors.baseDecimals);
  });

  test('the helpers build values in the vector currencies', () {
    expect(fixtures.usd('1.005').toApiString(), '1.01');
    expect(fixtures.syp('1500.4').toApiString(), '1500');
    expect(fixtures.quantity('1.333').toApiString(), '1.333');
    expect(fixtures.price('2.5').toApiString(), '2.500000');
    expect(fixtures.rate('15000').toApiString(), '15000.000000');
  });

  test('every rounding vector still holds', () {
    for (final vector in [...vectors.rounding, ...vectors.roundingBase]) {
      expect(
        Money.parse(vector.input, vector.currency, fixtures.scale).toApiString(),
        vector.api,
        reason: '${vector.input} ${vector.currency}',
      );
    }
  });

  test('every quantity vector still holds', () {
    for (final vector in vectors.quantities) {
      expect(Quantity.parse(vector.input).toApiString(), vector.api, reason: vector.input);
    }
  });

  test('every line total, document total, conversion and settle still holds', () {
    for (final vector in vectors.lineTotal) {
      final total = lineTotal(
        Quantity.parse(vector.quantity),
        UnitPrice.parse(vector.price, vector.currency),
        fixtures.scale,
      );
      expect(total.toApiString(), vector.api, reason: '$vector');
    }
    for (final vector in vectors.documentTotals) {
      final total = documentTotals(
        vector.currency,
        vector.lines.map((line) => Money.parse(line, vector.currency, fixtures.scale)),
        discount: vector.discount == null
            ? null
            : Money.parse(vector.discount!, vector.currency, fixtures.scale),
        deliveryFee: vector.deliveryFee == null
            ? null
            : Money.parse(vector.deliveryFee!, vector.currency, fixtures.scale),
        tax: vector.tax == null ? null : Money.parse(vector.tax!, vector.currency, fixtures.scale),
        scale: fixtures.scale,
      );
      expect(total.toApiString(), vector.api, reason: '$vector');
    }
    for (final vector in vectors.toBase) {
      final converted = toBase(
        Money.parse(vector.amount, vector.currency, fixtures.scale),
        Rate.parse(vector.fxRate),
        vector.baseCurrency,
        fixtures.scale,
      );
      expect(converted.toApiString(), vector.api, reason: '$vector');
    }
    for (final vector in vectors.convertSettle) {
      final settled = convertSettle(
        Money.parse(vector.tender, vector.tenderCurrency, fixtures.scale),
        Rate.parse(vector.tenderFxRate),
        vector.settleCurrency,
        Rate.parse(vector.settleFxRate),
        fixtures.scale,
      );
      expect(settled.toApiString(), vector.api, reason: '$vector');
    }
  });

  test('a test can supply its own vectors without touching the generated ones', () {
    final custom = MoneyFixtures(
      vectors: MoneyVectors(
        sourceCommit: 'local',
        baseCurrency: 'SYP',
        baseDecimals: 2,
        secondaryCurrency: 'USD',
        secondaryDecimals: 2,
        rounding: const [RoundingCase(input: '1', currency: 'SYP', api: '1.00')],
        roundingBase: const [],
        quantities: const [],
        lineTotal: const [],
        documentTotals: const [],
        toBase: const [],
        convertSettle: const [],
      ),
    );

    expect(custom.syp('1').toApiString(), '1.00');
    expect(custom.vectors.sourceCommit, 'local');
  });
}
