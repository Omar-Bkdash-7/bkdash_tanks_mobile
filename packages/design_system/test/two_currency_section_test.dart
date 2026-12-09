import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

final _scale = MoneyScale(
  baseCurrency: 'SYP',
  baseDecimals: 0,
  secondaryCurrency: 'USD',
  secondaryDecimals: 2,
);

void main() {
  testWidgets('switching currency shows the base equivalent and reports the value', (tester) async {
    var currency = 'SYP';
    var total = Money.parse('1250000', 'SYP', _scale);
    var rate = Rate.parse('15000');

    await pumpBkd(
      tester,
      StatefulBuilder(
        builder: (context, setState) => BkdTwoCurrencySection(
          scale: _scale,
          currency: currency,
          total: total,
          rate: rate,
          onChanged: (change) {
            setState(() {
              currency = change.currency;
              rate = change.rate;
              total = change.currency == 'SYP'
                  ? Money.parse('1250000', 'SYP', _scale)
                  : Money.parse('83.33', 'USD', _scale);
            });
          },
        ),
      ),
      locale: en,
    );

    expect(find.textContaining('1,250,000'), findsOneWidget);

    await tester.tap(find.text('USD'));
    await tester.pump();

    expect(currency, 'USD');
    expect(find.textContaining('1,249,950'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '16000');
    await tester.pump();

    expect(rate, Rate.parse('16000'));
    expect(find.textContaining('1,333,280'), findsOneWidget);
  });

  testWidgets('a locked rate cannot be edited and shows no error', (tester) async {
    await pumpBkd(
      tester,
      BkdTwoCurrencySection(
        scale: _scale,
        currency: 'SYP',
        total: Money.parse('1250000', 'SYP', _scale),
        rate: Rate.parse('15000'),
        rateEditable: false,
        onChanged: (_) {},
      ),
      locale: en,
    );

    expect(find.text('The exchange rate is set by the server.'), findsOneWidget);
    expect(tester.widget<TextFormField>(find.byType(TextFormField).first).enabled, isFalse);
  });

  testWidgets('the server warning is shown as a non-blocking bar', (tester) async {
    await pumpBkd(
      tester,
      BkdTwoCurrencySection(
        scale: _scale,
        currency: 'SYP',
        total: Money.parse('1250000', 'SYP', _scale),
        rate: Rate.parse('15000'),
        officialRate: Rate.parse('14900'),
        warning: 'The rate differs from the official rate.',
        onChanged: (_) {},
      ),
      locale: en,
    );

    expect(find.text('The rate differs from the official rate.'), findsOneWidget);
    expect(find.textContaining('14,900'), findsOneWidget);
  });
}
