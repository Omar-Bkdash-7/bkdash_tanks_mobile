import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/production_harness.dart';

void main() {
  group('report parsing', () {
    test('the fake source builds each report from its envelope', () async {
      final FakeReports reports = FakeReports();
      final period = _period();

      final waste = await reports.waste(from: period.$1, to: period.$2);
      expect(waste.rows.single.materialSku, 'STEEL');
      expect(waste.totals.wasteQty, '2.000');

      final output = await reports.output(from: period.$1, to: period.$2);
      expect(output.rows.single.runs, 2);

      final fuel = await reports.fuel(from: period.$1, to: period.$2);
      expect(fuel.rows.single.quantity, '20.000');
      expect(fuel.totals.totalCostBase, '20.00');
    });
  });

  group('reports screen', () {
    testWidgets('shows the waste tab with its totals and table', (tester) async {
      await pumpProduction(tester, location: '/production/reports');

      expect(find.text('Waste'), findsWidgets);
      expect(find.text('25.000'), findsWidgets);
      expect(find.textContaining('Steel bar'), findsWidgets);
      expect(find.byKey(const Key('reports_share')), findsOneWidget);
    });

    testWidgets('the output tab shows good and rejected', (tester) async {
      await pumpProduction(tester, location: '/production/reports');

      await tester.tap(find.text('Output').first);
      await tester.pumpAndSettle();

      expect(find.text('10.000'), findsWidgets);
      expect(find.textContaining('Water tank 500 L'), findsWidgets);
    });

    testWidgets('the fuel tab shows the equipment rows', (tester) async {
      await pumpProduction(tester, location: '/production/reports');

      await tester.tap(find.text('Fuel').first);
      await tester.pumpAndSettle();

      expect(find.textContaining('Kiln one'), findsWidgets);
      expect(find.textContaining('DEL'), findsNothing);
    });

    testWidgets('a bare production:read account still reads reports', (tester) async {
      await pumpProduction(
        tester,
        location: '/production/reports',
        permissions: const <String>['production:read'],
      );

      expect(find.text('Waste'), findsWidgets);
    });
  });
}

(BusinessDate, BusinessDate) _period() {
  return (BusinessDate(2026, 12, 1), BusinessDate(2026, 12, 14));
}
