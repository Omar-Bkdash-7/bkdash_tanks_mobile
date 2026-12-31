import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/features/production/domain/bom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/production_harness.dart';

void main() {
  group('recipe parsing', () {
    test('reads a recipe with its components', () {
      final Bom bom = Bom.fromJson(bomBody());

      expect(bom.itemSku, 'TANK-500');
      expect(bom.status, BomStatus.draft);
      expect(bom.isDraft, isTrue);
      expect(bom.lines, hasLength(1));
      expect(bom.lines.single.quantityPerUnit, '2.500');
      expect(bom.lines.single.wastePercent, '0');
    });

    test('a create names the item; an update never does', () {
      const BomWrite write = BomWrite(
        itemId: 'item-9',
        name: 'Tank',
        lines: <BomLineInput>[BomLineInput(materialItemId: 'item-1', quantityPerUnit: '2.5')],
      );

      expect(write.toCreateJson()['itemId'], 'item-9');
      expect(write.toUpdateJson().containsKey('itemId'), isFalse);
      expect(write.toUpdateJson()['name'], 'Tank');
    });

    test('an omitted waste is absent from the line body', () {
      const BomLineInput line = BomLineInput(materialItemId: 'item-1', quantityPerUnit: '2.5');

      expect(line.toJson(), <String, Object?>{
        'materialItemId': 'item-1',
        'quantityPerUnit': '2.5',
      });
    });
  });

  group('recipe list', () {
    testWidgets('lists the recipes with their version and state', (tester) async {
      await pumpProduction(tester, location: '/production/boms');

      expect(find.text('Tank recipe'), findsOneWidget);
      expect(find.text('TANK-500 · Version 1'), findsOneWidget);
    });

    testWidgets('a status chip sends the status', (tester) async {
      final FakeBoms boms = FakeBoms();
      await pumpProduction(tester, location: '/production/boms', boms: boms);

      await tester.tap(find.widgetWithText(FilterChip, 'Active'));
      await tester.pumpAndSettle();

      expect(boms.lastStatus, BomStatus.active);

      await tester.tap(find.widgetWithText(FilterChip, 'Draft'));
      await tester.pumpAndSettle();

      expect(boms.lastStatus, BomStatus.draft);
      expect(tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Draft')).selected, isTrue);
      expect(
        tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Active')).selected,
        isFalse,
      );
    });

    testWidgets('a 403 shows the forbidden state', (tester) async {
      final FakeBoms boms = FakeBoms(failure: const ForbiddenFailure());
      await pumpProduction(tester, location: '/production/boms', boms: boms);

      expect(find.text('Tank recipe'), findsNothing);
    });

    testWidgets('the new action needs production:write', (tester) async {
      await pumpProduction(
        tester,
        location: '/production/boms',
        permissions: const <String>['production:read'],
      );

      expect(find.byKey(const Key('bom_new')), findsNothing);
    });
  });

  group('recipe detail', () {
    testWidgets('shows the components and activates after one question', (tester) async {
      final FakeBoms boms = FakeBoms();
      await pumpProduction(tester, location: '/production/boms/bom-1', boms: boms);

      expect(find.text('Tank recipe'), findsOneWidget);
      expect(find.text('Steel bar'), findsOneWidget);
      expect(find.textContaining('2.500 KG'), findsOneWidget);

      await tester.tap(find.byKey(const Key('bom_activate')));
      await tester.pumpAndSettle();
      expect(find.text('Activate this recipe?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('bom_activate_confirm')));
      await tester.pumpAndSettle();

      expect(boms.lastActivatedId, 'bom-1');
      expect(boms.keys, hasLength(1));
    });

    testWidgets('an active recipe offers no edit or activate', (tester) async {
      final FakeBoms boms = FakeBoms(rows: <Map<String, Object?>>[bomBody(status: 'ACTIVE')]);
      await pumpProduction(tester, location: '/production/boms/bom-1', boms: boms);

      expect(find.byKey(const Key('bom_edit')), findsNothing);
      expect(find.byKey(const Key('bom_activate')), findsNothing);
    });
  });

  group('recipe form', () {
    testWidgets('tapping the finished item row opens the item picker', (tester) async {
      await pumpProduction(tester, location: '/production/boms/new', boms: FakeBoms());

      await tester.tap(find.byKey(const Key('bom_finished_item')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('production_item_item-9')));
      await tester.pumpAndSettle();

      expect(find.text('Water tank 500 L (TANK-500)'), findsOneWidget);
    });

    testWidgets('a create posts the item and the component once', (tester) async {
      final FakeBoms boms = FakeBoms();
      await pumpProduction(tester, location: '/production/boms/new', boms: boms);

      await tester.tap(find.byKey(const Key('bom_pick_item')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('production_item_item-9')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('bom_add_line')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('production_item_item-1')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('bom_qty_item-1')), '2.5');
      await tester.pump();
      await tester.tap(find.byKey(const Key('bom_save')));
      await tester.pumpAndSettle();

      final BomWrite write = boms.lastCreate!;
      expect(write.itemId, 'item-9');
      expect(write.lines, hasLength(1));
      expect(write.lines.single.materialItemId, 'item-1');
      expect(write.lines.single.quantityPerUnit, '2.5');
      expect(write.lines.single.wastePercent, isNull);
      expect(boms.keys, hasLength(1));
    });

    testWidgets('a create without a component never leaves the device', (tester) async {
      final FakeBoms boms = FakeBoms();
      await pumpProduction(tester, location: '/production/boms/new', boms: boms);

      await tester.tap(find.byKey(const Key('bom_pick_item')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('production_item_item-9')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('bom_save')));
      await tester.pumpAndSettle();

      expect(boms.lastCreate, isNull);
      expect(find.textContaining('at least one component'), findsOneWidget);
    });

    testWidgets('an edit sends the version-free update body', (tester) async {
      final FakeBoms boms = FakeBoms();
      await pumpProduction(tester, location: '/production/boms/bom-1/edit', boms: boms);

      expect(find.text('Steel bar (STEEL)'), findsOneWidget);
      await tester.tap(find.byKey(const Key('bom_save')));
      await tester.pumpAndSettle();

      expect(boms.lastUpdatedId, 'bom-1');
      expect(boms.lastUpdate!.itemId, isNull);
      expect(boms.lastUpdate!.lines, hasLength(1));
    });
  });
}
