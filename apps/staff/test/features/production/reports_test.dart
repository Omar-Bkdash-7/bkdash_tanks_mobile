import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/features/production/domain/production_report.dart';
import 'package:bkdash_staff/features/production/presentation/reports_chart.dart';
import 'package:bkdash_staff/features/production/presentation/reports_csv.dart';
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

  group('report helpers', () {
    test('groups bars by label and sorts by total', () {
      final List<ProductionReportBar> bars = plannedAgainstActual(<(String, String, String)>[
        ('B', '1', '0'),
        ('A', '3', '1'),
        ('A', '1', '1'),
        ('C', 'bad', '2'),
      ]);

      expect(bars.map((bar) => bar.label).toList(), <String>['A', 'C', 'B']);
      expect(bars.first.first.toString(), '4');
      expect(bars.first.second.toString(), '2');
      expect(productionReportDecimal('bad').toString(), '0');
      expect(productionReportDecimal(null).toString(), '0');
    });

    test('quotes CSV fields and gates the cost column', () async {
      final AppLocalizations en = await AppLocalizations.delegate.load(const Locale('en'));
      final WasteReport waste = WasteReport(
        from: '2026-12-01',
        to: '2026-12-14',
        rows: const <WasteRow>[
          WasteRow(
            runId: 'run-1',
            runNo: 'RUN-0001',
            businessDate: '2026-12-14',
            equipmentId: 'eq-1',
            materialItemId: 'item-1',
            materialSku: 'STEEL',
            materialName: 'Steel, "bar"',
            unitCode: 'KG',
            plannedQty: '25.000',
            actualQty: '27.000',
            wasteQty: '2.000',
            wastePercent: '8',
          ),
        ],
        totals: const WasteTotals(plannedQty: '25.000', actualQty: '27.000', wasteQty: '2.000'),
      );
      expect(wasteReportCsv(en, waste), contains('"Steel, ""bar"""'));

      final FakeReports reports = FakeReports();
      final period = _period();
      final OutputReport output = await reports.output(from: period.$1, to: period.$2);
      expect(outputReportCsv(en, output, includeCosts: false), isNot(contains('120.00')));
      expect(outputReportCsv(en, output, includeCosts: true), contains('120.00'));

      final FuelReport fuel = await reports.fuel(from: period.$1, to: period.$2);
      final String fuelWithoutCosts = fuelReportCsv(en, fuel, includeCosts: false);
      final String fuelWithCosts = fuelReportCsv(en, fuel, includeCosts: true);
      expect(fuelWithoutCosts.split('\n').first.split(','), hasLength(3));
      expect(fuelWithCosts.split('\n').first.split(','), hasLength(4));
      expect(fuelWithCosts, contains(',20.00,'));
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
