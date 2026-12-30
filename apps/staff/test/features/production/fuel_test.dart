import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/features/production/domain/fuel_log.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/production_harness.dart';

void main() {
  group('fuel parsing', () {
    test('reads a record and its stock posting', () {
      final FuelLog log = FuelLog.fromJson(fuelBody());

      expect(log.equipmentCode, 'KILN-1');
      expect(log.fuelName, 'Diesel');
      expect(log.quantity, '20.000');
      expect(log.status, FuelStatus.confirmed);
      expect(log.isVoid, isFalse);
    });

    test('a voided record keeps its reason', () {
      final FuelLog log = FuelLog.fromJson(fuelBody(status: 'VOIDED', voidReason: 'wrong machine'));

      expect(log.isVoid, isTrue);
      expect(log.voidReason, 'wrong machine');
    });

    test('the create body omits empty optionals', () {
      final FuelWrite write = FuelWrite(
        equipmentId: 'eq-1',
        fuelItemId: 'item-1',
        quantity: '20',
        businessDate: BusinessDate(2026, 12, 14),
      );

      expect(write.toJson(), <String, Object?>{
        'equipmentId': 'eq-1',
        'fuelItemId': 'item-1',
        'quantity': '20',
        'businessDate': '2026-12-14',
      });
    });
  });

  group('fuel screens', () {
    testWidgets('lists fuel records', (tester) async {
      await pumpProduction(tester, location: '/production/fuel');

      expect(find.text('Diesel · KILN-1'), findsOneWidget);
      expect(find.textContaining('20.000 L'), findsOneWidget);
    });

    testWidgets('a status chip replaces the previous state', (tester) async {
      final FakeFuel fuel = FakeFuel();
      await pumpProduction(tester, location: '/production/fuel', fuel: fuel);

      await tester.tap(find.widgetWithText(FilterChip, 'Voided'));
      await tester.pumpAndSettle();
      expect(fuel.lastStatus, FuelStatus.voided);

      await tester.tap(find.widgetWithText(FilterChip, 'Confirmed'));
      await tester.pumpAndSettle();
      expect(fuel.lastStatus, FuelStatus.confirmed);
      expect(
        tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Confirmed')).selected,
        isTrue,
      );
      expect(
        tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Voided')).selected,
        isFalse,
      );
    });

    testWidgets('recording sends the equipment, item and quantity once', (tester) async {
      final FakeFuel fuel = FakeFuel();
      await pumpProduction(tester, location: '/production/fuel/new', fuel: fuel);

      await tester.tap(find.byKey(const Key('fuel_equipment_pick')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('production_equipment_eq-1')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('fuel_item_pick')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('production_item_item-1')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('fuel_quantity')), '20');
      await tester.pump();
      await tester.tap(find.byKey(const Key('fuel_save')));
      await tester.pumpAndSettle();

      final FuelWrite write = fuel.lastWrite!;
      expect(write.equipmentId, 'eq-1');
      expect(write.fuelItemId, 'item-1');
      expect(write.quantity, '20');
      expect(fuel.keys, hasLength(1));
    });

    testWidgets('the calendar starts on the local day and sends it', (tester) async {
      final FakeFuel fuel = FakeFuel();
      final DateTime instant = DateTime.utc(2026, 12, 14, 22, 30);
      final DateTime local = instant.toLocal();
      final BusinessDate localDay = BusinessDate(local.year, local.month, local.day);
      await pumpProduction(
        tester,
        location: '/production/fuel/new',
        fuel: fuel,
        clock: FixedClock(instant),
      );

      await tester.tap(find.byKey(const Key('fuel_equipment_pick')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('production_equipment_eq-1')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('fuel_item_pick')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('production_item_item-1')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('fuel_quantity')), '20');
      await tester.pump();

      await tester.tap(find.byKey(const Key('fuel_date')));
      await tester.pumpAndSettle();
      final DatePickerDialog dialog = tester.widget(find.byType(DatePickerDialog));
      final DateTime initial = dialog.initialDate!;
      expect(initial.isUtc, isFalse);
      expect(initial, DateTime(localDay.year, localDay.month, localDay.day));

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('fuel_save')));
      await tester.pumpAndSettle();

      expect(fuel.lastWrite!.businessDate, localDay);
    });

    testWidgets('void asks for a reason and sends it once', (tester) async {
      final FakeFuel fuel = FakeFuel();
      await pumpProduction(tester, location: '/production/fuel/fuel-1', fuel: fuel);

      await tester.tap(find.byKey(const Key('fuel_void')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'wrong machine');
      await tester.pump();
      await tester.tap(find.text('Void record').last);
      await tester.pumpAndSettle();

      expect(fuel.lastVoidedId, 'fuel-1');
      expect(fuel.lastVoidReason, 'wrong machine');
      expect(fuel.keys, hasLength(1));
    });

    testWidgets('a voided record offers no void action', (tester) async {
      await pumpProduction(
        tester,
        location: '/production/fuel/fuel-1',
        fuel: FakeFuel(rows: <Map<String, Object?>>[fuelBody(status: 'VOIDED')]),
      );

      expect(find.byKey(const Key('fuel_void')), findsNothing);
    });

    testWidgets('recording needs production:write', (tester) async {
      await pumpProduction(
        tester,
        location: '/production/fuel',
        permissions: const <String>['production:read'],
      );

      expect(find.byKey(const Key('fuel_new')), findsNothing);
    });
  });
}
