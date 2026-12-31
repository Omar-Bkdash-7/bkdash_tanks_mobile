import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/features/production/domain/equipment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/production_harness.dart';

void main() {
  group('equipment parsing', () {
    test('reads a row the contract sends', () {
      final Equipment equipment = Equipment.fromJson(equipmentBody());

      expect(equipment.code, 'KILN-1');
      expect(equipment.name, 'Kiln one');
      expect(equipment.type, EquipmentType.machine);
      expect(equipment.status, EquipmentStatus.active);
      expect(equipment.defaultFuelItemId, isNull);
    });

    test('refuses an unknown type and an unknown status', () {
      expect(() => Equipment.fromJson(equipmentBody()..['type'] = 'ROCKET'), throwsFormatException);
      expect(() => Equipment.fromJson(equipmentBody()..['status'] = 'LOST'), throwsFormatException);
    });

    test('a create sends no null field; an update clears with a null', () {
      const EquipmentWrite write = EquipmentWrite(
        code: 'KILN-2',
        name: 'Kiln two',
        type: EquipmentType.machine,
      );

      expect(write.toJson(includeNulls: false), <String, Object?>{
        'code': 'KILN-2',
        'name': 'Kiln two',
        'type': 'MACHINE',
      });
      final Map<String, Object?> update = write.toJson(includeNulls: true);
      expect(update['defaultFuelItemId'], isNull);
      expect(update['notes'], isNull);
    });
  });

  group('equipment list', () {
    testWidgets('lists the equipment with its type and state', (tester) async {
      await pumpProduction(tester);

      expect(find.text('Kiln one'), findsOneWidget);
      expect(find.text('KILN-1 · Machine'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
    });

    testWidgets('a type chip sends the type', (tester) async {
      final FakeEquipment equipment = FakeEquipment();
      await pumpProduction(tester, equipment: equipment);

      await tester.tap(find.widgetWithText(FilterChip, 'Generator'));
      await tester.pumpAndSettle();

      expect(equipment.lastType, EquipmentType.generator);

      await tester.tap(find.widgetWithText(FilterChip, 'Mold'));
      await tester.pumpAndSettle();

      expect(equipment.lastType, EquipmentType.mold);
      expect(tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Mold')).selected, isTrue);
      expect(
        tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Generator')).selected,
        isFalse,
      );
    });

    testWidgets('the retired chip asks the server to include retired rows', (tester) async {
      final FakeEquipment equipment = FakeEquipment();
      await pumpProduction(tester, equipment: equipment);

      await tester.tap(find.text('Show retired'));
      await tester.pumpAndSettle();

      expect(equipment.lastIncludeRetired, isTrue);
    });

    testWidgets('the search is trimmed before it leaves', (tester) async {
      final FakeEquipment equipment = FakeEquipment();
      await pumpProduction(tester, equipment: equipment);

      await tester.enterText(find.byType(TextField).first, ' kiln ');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(equipment.lastSearch, 'kiln');
    });

    testWidgets('a 403 shows the forbidden state', (tester) async {
      final FakeEquipment equipment = FakeEquipment(failure: const ForbiddenFailure());
      await pumpProduction(tester, equipment: equipment);

      expect(find.text('Kiln one'), findsNothing);
      expect(find.textContaining('permission'), findsWidgets);
    });

    testWidgets('the new action needs production:write', (tester) async {
      await pumpProduction(tester, permissions: const <String>['production:read']);

      expect(find.byKey(const Key('equipment_new')), findsNothing);
    });
  });

  group('equipment detail and form', () {
    testWidgets('the detail shows the master data', (tester) async {
      await pumpProduction(tester, location: '/production/eq-1');

      expect(find.text('Kiln one'), findsOneWidget);
      expect(find.text('KILN-1'), findsOneWidget);
      expect(find.text('Machine'), findsWidgets);
    });

    testWidgets('a create posts the fields once and opens the new equipment', (tester) async {
      final FakeEquipment equipment = FakeEquipment();
      await pumpProduction(tester, equipment: equipment, location: '/production/new');

      await tester.enterText(find.byKey(const Key('equipment_code')), 'KILN-2');
      await tester.enterText(find.byKey(const Key('equipment_name')), 'Kiln two');
      await tester.pump();
      await tester.tap(find.byKey(const Key('equipment_save')));
      await tester.pumpAndSettle();

      final EquipmentWrite write = equipment.lastCreate!;
      expect(write.code, 'KILN-2');
      expect(write.name, 'Kiln two');
      expect(write.type, EquipmentType.machine);
      expect(write.status, isNull);
      expect(equipment.keys, hasLength(1));
    });

    testWidgets('an edit sends the chosen status and the same id', (tester) async {
      final FakeEquipment equipment = FakeEquipment();
      await pumpProduction(tester, equipment: equipment, location: '/production/eq-1/edit');

      await tester.tap(find.byKey(const Key('equipment_status')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Maintenance').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('equipment_save')));
      await tester.pumpAndSettle();

      expect(equipment.lastUpdatedId, 'eq-1');
      expect(equipment.lastUpdate!.status, EquipmentStatus.maintenance);
    });

    testWidgets('tapping the default fuel row opens the item picker', (tester) async {
      await pumpProduction(tester, location: '/production/new');

      await tester.tap(find.byKey(const Key('equipment_fuel_item')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('production_item_item-1')));
      await tester.pumpAndSettle();

      expect(find.text('Steel bar'), findsOneWidget);
      expect(find.byKey(const Key('equipment_clear_fuel')), findsOneWidget);
    });

    testWidgets('an invalid code stops the request', (tester) async {
      final FakeEquipment equipment = FakeEquipment();
      await pumpProduction(tester, equipment: equipment, location: '/production/new');

      await tester.enterText(find.byKey(const Key('equipment_code')), 'bad code');
      await tester.enterText(find.byKey(const Key('equipment_name')), 'Kiln');
      await tester.pump();
      await tester.tap(find.byKey(const Key('equipment_save')));
      await tester.pumpAndSettle();

      expect(equipment.lastCreate, isNull);
      expect(find.textContaining('letters, digits'), findsOneWidget);
    });
  });
}
