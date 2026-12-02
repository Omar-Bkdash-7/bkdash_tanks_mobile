import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  group('BkdCard', () {
    testWidgets('a tappable card is a button and calls back', (tester) async {
      var taps = 0;
      await pumpBkd(
        tester,
        BkdCard(onTap: () => taps++, semanticLabel: 'Invoice 1', child: const Text('Invoice')),
      );

      final node = tester.getSemantics(find.byType(BkdCard));
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      expect(node.label, 'Invoice 1');

      await tester.tap(find.text('Invoice'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('a plain card is not a button', (tester) async {
      await pumpBkd(tester, const BkdCard(child: Text('Summary')));

      final node = tester.getSemantics(find.text('Summary'));
      expect(node.flagsCollection.isButton, isFalse);
    });

    testWidgets('the default padding is the card token', (tester) async {
      await pumpBkd(tester, const BkdCard(child: Text('Summary')));
      expect(
        find.byWidgetPredicate((widget) => widget is Padding && widget.padding == BkdSpacing.card),
        findsOneWidget,
      );
    });
  });

  group('BkdListTile', () {
    testWidgets('shows title, subtitle and trailing, then taps', (tester) async {
      var taps = 0;
      await pumpBkd(
        tester,
        BkdCard(
          padding: EdgeInsets.zero,
          child: BkdListTile(
            leading: const Icon(Icons.person_outline),
            title: 'Al Noor',
            subtitle: 'Customer since 2024',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => taps++,
          ),
        ),
      );

      expect(find.text('Al Noor'), findsOneWidget);
      expect(find.text('Customer since 2024'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);

      await tester.tap(find.text('Al Noor'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('a disabled tile does not tap', (tester) async {
      var taps = 0;
      await pumpBkd(tester, BkdListTile(title: 'Locked', enabled: false, onTap: () => taps++));

      await tester.tap(find.text('Locked'), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
      expect(tester.widget<ListTile>(find.byType(ListTile)).enabled, isFalse);
    });

    testWidgets('meets the 48 dp target', (tester) async {
      await pumpBkd(tester, const BkdListTile(title: 'Row'));
      expect(tester.getSize(find.byType(ListTile)).height, greaterThanOrEqualTo(48));
    });
  });

  group('BkdKeyValueRow', () {
    testWidgets('shows the label and value with an optional trailing', (tester) async {
      await pumpBkd(
        tester,
        const BkdKeyValueRow(label: 'Total', value: '1,200.00', trailing: Icon(Icons.info_outline)),
      );

      expect(find.text('Total'), findsOneWidget);
      expect(find.text('1,200.00'), findsOneWidget);
      expect(find.byIcon(Icons.info_outline), findsOneWidget);
    });

    testWidgets('an emphasised value uses tabular figures', (tester) async {
      await pumpBkd(
        tester,
        const BkdKeyValueRow(label: 'Total', value: '1,200.00', emphasized: true),
      );

      final value = tester.widget<Text>(find.text('1,200.00'));
      expect(value.style!.fontFeatures!.map((feature) => feature.feature), contains('tnum'));
    });

    testWidgets('follows the reading direction', (tester) async {
      await pumpBkd(
        tester,
        const BkdKeyValueRow(label: 'Total', value: '1,200.00'),
        locale: en,
      );
      expect(
        tester.getTopLeft(find.text('Total')).dx,
        lessThan(tester.getTopLeft(find.text('1,200.00')).dx),
      );

      await pumpBkd(tester, const BkdKeyValueRow(label: 'Total', value: '1,200.00'));
      expect(
        tester.getTopLeft(find.text('Total')).dx,
        greaterThan(tester.getTopLeft(find.text('1,200.00')).dx),
      );
    });
  });

  group('BkdSectionHeader', () {
    testWidgets('is announced as a header with its subtitle', (tester) async {
      await pumpBkd(tester, const BkdSectionHeader(title: 'Details', subtitle: 'Latest first'));

      final node = tester.getSemantics(find.text('Details'));
      expect(node.flagsCollection.isHeader, isTrue);
      expect(find.text('Latest first'), findsOneWidget);
    });

    testWidgets('keeps a trailing action on the same row', (tester) async {
      await pumpBkd(
        tester,
        BkdSectionHeader(
          title: 'Details',
          action: BkdButton(label: 'Edit', variant: BkdButtonVariant.secondary, onPressed: () {}),
        ),
      );

      expect(find.text('Edit'), findsOneWidget);
      expect(
        tester.getCenter(find.text('Edit')).dy,
        closeTo(tester.getCenter(find.text('Details')).dy, 24),
      );
    });
  });
}
