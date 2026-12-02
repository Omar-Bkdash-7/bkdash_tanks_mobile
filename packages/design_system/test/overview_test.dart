import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  group('BkdStatCard', () {
    testWidgets('shows label, value, unit and the trend arrow', (tester) async {
      await pumpBkd(
        tester,
        const BkdStatCard(
          label: 'Sales this month',
          value: '1,250,000.00',
          unit: 'SYP',
          icon: Icons.receipt_long,
          deltaLabel: '+12.4%',
          trend: BkdTrend.up,
        ),
      );

      expect(find.text('Sales this month'), findsOneWidget);
      expect(find.text('1,250,000.00'), findsOneWidget);
      expect(find.text('SYP'), findsOneWidget);
      expect(find.text('+12.4%'), findsOneWidget);
      expect(find.byIcon(Icons.receipt_long), findsOneWidget);
      expect(find.byIcon(Icons.trending_up), findsOneWidget, reason: 'the trend arrow');
    });

    testWidgets('colours a fall as danger and a rise as success', (tester) async {
      await pumpBkd(
        tester,
        const BkdStatCard(
          label: 'Returns',
          value: '340',
          deltaLabel: '-8.1%',
          trend: BkdTrend.down,
        ),
      );

      final context = tester.element(find.text('Returns'));
      final colors = BkdColors.of(context);
      final delta = tester.widget<Text>(find.text('-8.1%'));
      expect(
        delta.style!.color,
        colors.tone(BkdTone.danger, Theme.of(context).colorScheme).foreground,
      );
      expect(find.byIcon(Icons.trending_down), findsOneWidget);

      await pumpBkd(
        tester,
        const BkdStatCard(label: 'Sales', value: '900', deltaLabel: '+3%', trend: BkdTrend.up),
      );
      final deltaUp = tester.widget<Text>(find.text('+3%'));
      final scheme = Theme.of(tester.element(find.text('Sales'))).colorScheme;
      expect(
        deltaUp.style!.color,
        BkdColors.of(tester.element(find.text('Sales'))).tone(BkdTone.success, scheme).foreground,
      );
    });

    testWidgets('without a delta it stays one value and no arrow', (tester) async {
      await pumpBkd(tester, const BkdStatCard(label: 'Invoices today', value: '32'));

      expect(find.text('32'), findsOneWidget);
      expect(find.byIcon(Icons.trending_flat), findsNothing);
    });

    testWidgets('a row of cards taps like the summary it is', (tester) async {
      var taps = 0;
      await pumpBkd(tester, BkdStatCard(label: 'Invoices today', value: '32', onTap: () => taps++));

      await tester.tap(find.text('32'));
      await tester.pump();
      expect(taps, 1);
    });
  });

  group('BkdAmount', () {
    // The widget isolates the number for bidi (LRI/PDI), so an exact-text
    // finder cannot match it; every assertion looks for the digits inside.
    Finder amount(String value) => find.byWidgetPredicate(
      (widget) => widget is Text && (widget.data?.contains(value) ?? false),
    );

    testWidgets('colours the amount by its direction', (tester) async {
      await pumpBkd(
        tester,
        const BkdAmount(value: '-50.00', currency: 'SYP', direction: BkdAmountDirection.negative),
      );
      final colors = BkdColors.of(tester.element(amount('-50.00')));
      expect(tester.widget<Text>(amount('-50.00')).style!.color, colors.moneyNegative);
      expect(find.text('SYP'), findsOneWidget);

      await pumpBkd(
        tester,
        const BkdAmount(value: '+50.00', direction: BkdAmountDirection.positive),
      );
      expect(
        tester.widget<Text>(amount('+50.00')).style!.color,
        BkdColors.of(tester.element(amount('+50.00'))).moneyPositive,
      );
    });

    testWidgets('keeps the sign on the left of the digits in Arabic', (tester) async {
      await pumpBkd(tester, const BkdAmount(value: '-1,250.00'));

      final text = tester.widget<Text>(amount('-1,250.00'));
      // LRI ... PDI around the number, so the minus cannot migrate to the end.
      expect(text.data!.codeUnitAt(0), 0x2066);
      expect(text.data!.codeUnitAt(text.data!.length - 1), 0x2069);
    });

    testWidgets('a neutral amount is the normal text colour', (tester) async {
      await pumpBkd(tester, const BkdAmount(value: '1,200.00'));
      expect(
        tester.widget<Text>(amount('1,200.00')).style!.color,
        Theme.of(tester.element(amount('1,200.00'))).colorScheme.onSurface,
      );
    });

    testWidgets('emphasised uses the large tabular figures', (tester) async {
      await pumpBkd(tester, const BkdAmount(value: '1,200.00', emphasized: true));
      final styles = BkdTextStyles.of(tester.element(amount('1,200.00')));
      final text = tester.widget<Text>(amount('1,200.00'));
      expect(text.style!.fontSize, styles.numericLarge.fontSize);
      expect(text.style!.fontFeatures!.map((feature) => feature.feature), contains('tnum'));
    });
  });

  group('BkdBrandMark', () {
    testWidgets('draws the mark and reads as the wordmark once', (tester) async {
      await pumpBkd(tester, const BkdBrandMark(tagline: 'Retail operations'));

      expect(find.text('B'), findsOneWidget);
      expect(find.text('Bkdash'), findsOneWidget);
      expect(find.text('Retail operations'), findsOneWidget);
      expect(tester.getSemantics(find.byType(BkdBrandMark)).label, 'Bkdash');
    });

    testWidgets('mark only is a single readable node', (tester) async {
      await pumpBkd(tester, const BkdBrandMark(showWordmark: false, semanticLabel: 'Bkdash app'));
      expect(find.text('Bkdash'), findsNothing);
      expect(tester.getSemantics(find.byType(BkdBrandMark)).label, 'Bkdash app');
    });
  });
}
