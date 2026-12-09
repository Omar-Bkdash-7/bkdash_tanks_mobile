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
  testWidgets('picking an item fills the price and computes the line total', (tester) async {
    BkdDocumentLine? emitted;
    await pumpBkd(
      tester,
      BkdDocumentLineEditor(
        items: <BkdLineItem>[
          BkdLineItem(
            id: 'cement',
            label: 'Cement 50 kg',
            unitPrice: UnitPrice.parse('1250', 'SYP'),
          ),
          BkdLineItem(
            id: 'steel',
            label: 'Steel bars 10 mm',
            unitPrice: UnitPrice.parse('900', 'SYP'),
          ),
        ],
        scale: _scale,
        currency: 'SYP',
        onChanged: (line) => emitted = line,
      ),
      locale: en,
    );

    await tester.tap(find.byType(TextFormField).first);
    await tester.pumpAndSettle();
    expect(find.text('Choose an item'), findsWidgets);

    await tester.tap(find.text('Cement 50 kg'));
    await tester.pumpAndSettle();

    expect(emitted?.itemId, 'cement');
    expect(emitted?.quantity.toApiString(), '1');
    expect(find.textContaining('1,250'), findsWidgets);

    await tester.enterText(
      find.descendant(of: find.byType(BkdNumericField).at(0), matching: find.byType(TextFormField)),
      '2.5',
    );
    await tester.pump();

    expect(emitted?.quantity.toApiString(), '2.5');
    expect(find.textContaining('3,125'), findsOneWidget);
  });

  testWidgets('a quantity with more than three decimals is refused', (tester) async {
    BkdDocumentLine? emitted;
    await pumpBkd(
      tester,
      BkdDocumentLineEditor(
        items: <BkdLineItem>[
          BkdLineItem(
            id: 'cement',
            label: 'Cement 50 kg',
            unitPrice: UnitPrice.parse('1250', 'SYP'),
          ),
        ],
        scale: _scale,
        currency: 'SYP',
        onChanged: (line) => emitted = line,
      ),
      locale: en,
    );

    await tester.tap(find.byType(TextFormField).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cement 50 kg'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(of: find.byType(BkdNumericField).at(0), matching: find.byType(TextFormField)),
      '1.2345',
    );
    await tester.pump();

    expect(find.text('Quantity allows at most 3 decimal places.'), findsOneWidget);
    expect(emitted, isNull);
  });

  testWidgets('the item picker filters as the user types', (tester) async {
    await pumpBkd(
      tester,
      BkdDocumentLineEditor(
        items: <BkdLineItem>[
          BkdLineItem(
            id: 'cement',
            label: 'Cement 50 kg',
            unitPrice: UnitPrice.parse('1250', 'SYP'),
          ),
          BkdLineItem(
            id: 'steel',
            label: 'Steel bars 10 mm',
            unitPrice: UnitPrice.parse('900', 'SYP'),
          ),
        ],
        scale: _scale,
        currency: 'SYP',
        onChanged: (_) {},
      ),
      locale: en,
    );

    await tester.tap(find.byType(TextFormField).first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'steel');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(find.text('Steel bars 10 mm'), findsOneWidget);
    expect(find.text('Cement 50 kg'), findsNothing);
  });
}
