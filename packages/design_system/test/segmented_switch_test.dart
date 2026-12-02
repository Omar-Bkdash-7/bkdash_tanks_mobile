import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  testWidgets('renders every segment and reports the selected one', (tester) async {
    String? selected;
    await pumpBkd(
      tester,
      BkdSegmentedSwitch<String>(
        segments: const [
          BkdSegment(value: 'list', label: 'List', icon: Icons.view_list),
          BkdSegment(value: 'grid', label: 'Grid', icon: Icons.grid_view),
        ],
        selected: 'list',
        onChanged: (value) => selected = value,
      ),
    );

    expect(find.text('List'), findsOneWidget);
    expect(find.text('Grid'), findsOneWidget);
    expect(find.byIcon(Icons.view_list), findsOneWidget);

    await tester.tap(find.text('Grid'));
    await tester.pump();
    expect(selected, 'grid');
  });

  testWidgets('marks the selected segment', (tester) async {
    await pumpBkd(
      tester,
      BkdSegmentedSwitch<String>(
        segments: const [
          BkdSegment(value: 'list', label: 'List'),
          BkdSegment(value: 'grid', label: 'Grid'),
        ],
        selected: 'grid',
        onChanged: (_) {},
      ),
    );

    final button = tester.widget<SegmentedButton<String>>(find.byType(SegmentedButton<String>));
    expect(button.selected, {'grid'});
    expect(button.showSelectedIcon, isFalse);
  });

  testWidgets('does not expand when asked not to', (tester) async {
    await pumpBkd(
      tester,
      BkdSegmentedSwitch<String>(
        segments: const [
          BkdSegment(value: 'a', label: 'A'),
          BkdSegment(value: 'b', label: 'B'),
        ],
        selected: 'a',
        onChanged: (_) {},
        expand: false,
      ),
    );

    expect(tester.getSize(find.byType(SegmentedButton<String>)).width, lessThan(420));
  });

  testWidgets('the currency switch uses the configured codes', (tester) async {
    String? selected;
    await pumpBkd(
      tester,
      BkdCurrencySwitch(
        currencies: const ['SYP', 'USD'],
        selected: 'SYP',
        onChanged: (value) => selected = value,
      ),
    );

    expect(find.text('SYP'), findsOneWidget);
    expect(find.text('USD'), findsOneWidget);

    await tester.tap(find.text('USD'));
    await tester.pump();
    expect(selected, 'USD');
  });

  testWidgets('the control meets the 48 dp target', (tester) async {
    await pumpBkd(
      tester,
      BkdCurrencySwitch(currencies: const ['SYP', 'USD'], selected: 'SYP', onChanged: (_) {}),
    );

    expect(tester.getSize(find.byType(SegmentedButton<String>)).height, greaterThanOrEqualTo(48));
  });
}
