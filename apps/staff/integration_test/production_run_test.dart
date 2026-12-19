import 'package:bkdash_api_client/bkdash_api_client.dart' show Idempotency;
import 'package:bkdash_staff/features/inventory/application/inventory_providers.dart';
import 'package:bkdash_staff/features/inventory/data/items_repository.dart';
import 'package:bkdash_staff/features/inventory/domain/item.dart';
import 'package:bkdash_staff/features/inventory/domain/item_write.dart';
import 'package:bkdash_staff/features/production/application/boms_controller.dart';
import 'package:bkdash_staff/features/production/application/equipment_controller.dart';
import 'package:bkdash_staff/features/production/application/runs_controller.dart';
import 'package:bkdash_staff/features/production/data/boms_repository.dart';
import 'package:bkdash_staff/features/production/data/equipment_repository.dart';
import 'package:bkdash_staff/features/production/data/production_runs_repository.dart';
import 'package:bkdash_staff/features/production/domain/bom.dart';
import 'package:bkdash_staff/features/production/domain/equipment.dart';
import 'package:bkdash_staff/features/production/domain/production_run.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/e2e_app.dart';
import 'support/e2e_environment.dart';

/// The fixed, test-owned finished item the production journey uses. It is not
/// part of the staging seed, so activating its recipe never touches the seeded
/// tank's active recipe.
const String _testFinishedSku = 'E2E-BOM-FG';

/// S9.4 — production run against staging: plan from a test-owned active recipe
/// and equipment, start, complete with counted actuals, then verify the stock
/// posting result.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('production clerk plans, starts and completes a run', (WidgetTester tester) async {
    final E2EEnvironment env = E2EEnvironment.fromDefines();
    final E2EMailbox mailbox = E2EMailbox(baseUrl: env.mailboxUrl, token: env.mailboxToken);
    addTearDown(mailbox.close);

    final ProviderContainer container = await launchStaffE2EApp(
      tester,
      env,
      env.productionEmail,
      mailbox,
    );
    expectLanguageDirection(tester, env);
    logStep('PRODUCTION', '${env.language.name} shell ready');

    final ItemsSource items = container.read(itemsRepositoryProvider);
    final Item material = await _findItem(items, 'GL-SHEET-2MM');

    // The production account may only read items, so the warehouse account
    // creates the test-owned finished item once. Repeated runs reuse it.
    final warehouse = await signInStaffModule(env, env.warehouseEmail, mailbox);
    final ItemsSource warehouseItems = ItemsRepository(warehouse.http.dio);
    Item? finished;
    final ItemPage existing = await warehouseItems.list(search: _testFinishedSku, limit: 10);
    for (final Item row in existing.items) {
      if (row.sku == _testFinishedSku) finished = row;
    }
    finished ??= await warehouseItems.create(
      ItemWrite(
        sku: _testFinishedSku,
        type: ItemType.finishedGood,
        name: 'E2E staging tank',
        unitCode: material.unitCode,
        // The gateway requires a tank spec on every FINISHED_GOOD create.
        tankSpec: const TankSpecWrite(
          capacityLiters: 1000,
          shape: TankShape.verticalCylinder,
          color: 'blue',
        ),
      ),
      idempotencyKey: Idempotency.newKey(),
    );
    final String finishedItemId = finished.itemId;

    // The recipe belongs to the test-owned finished item, never to the seeded
    // GL-TANK-1000. An existing active test recipe is reused instead of making
    // a new version.
    final BomsSource boms = container.read(bomsRepositoryProvider);
    Bom? bom = await _activeBom(boms, finishedItemId, material.itemId);
    if (bom == null) {
      final Bom draft = await boms.create(
        BomWrite(
          itemId: finishedItemId,
          name: 'E2E staging recipe',
          lines: <BomLineInput>[
            BomLineInput(materialItemId: material.itemId, quantityPerUnit: '1'),
          ],
        ),
        idempotencyKey: Idempotency.newKey(),
      );
      bom = await boms.activate(draft.bomId, idempotencyKey: Idempotency.newKey());
    }
    final String bomId = bom.bomId;

    final EquipmentSource equipmentSource = container.read(equipmentRepositoryProvider);
    final EquipmentPage equipmentPage = await equipmentSource.list(
      search: 'E${env.suffix}',
      limit: 50,
    );
    Equipment? equipment;
    for (final Equipment row in equipmentPage.equipment) {
      if (row.code == 'E${env.suffix}') equipment = row;
    }
    equipment ??= await equipmentSource.create(
      EquipmentWrite(
        code: 'E${env.suffix}',
        name: 'E2E machine ${env.suffix}',
        type: EquipmentType.machine,
      ),
      idempotencyKey: Idempotency.newKey(),
    );
    final String equipmentId = equipment.equipmentId;
    final String note = 'e2e-run-${env.suffix}';

    await openTab(tester, Icons.precision_manufacturing_outlined);
    await waitForKey(tester, 'production_runs_button', timeout: const Duration(seconds: 60));
    await tapKey(tester, 'production_runs_button');
    await waitForKey(tester, 'run_new', timeout: const Duration(seconds: 60));
    await tapKey(tester, 'run_new');
    await waitForKey(tester, 'run_bom_pick', timeout: const Duration(seconds: 60));
    await tapKey(tester, 'run_bom_pick');
    await waitForKey(tester, 'production_bom_$bomId', timeout: const Duration(seconds: 60));
    await tapKey(tester, 'production_bom_$bomId');
    await enterKey(tester, 'run_goodQty', '1');
    await tapKey(tester, 'run_equipment_pick');
    await waitForKey(
      tester,
      'production_equipment_$equipmentId',
      timeout: const Duration(seconds: 60),
    );
    await tapKey(tester, 'production_equipment_$equipmentId');
    await enterKey(tester, 'run_note', note);
    await tapKey(tester, 'run_save');
    await waitForKey(tester, 'run_start', timeout: const Duration(seconds: 90));

    final ProductionRunsSource runs = container.read(productionRunsRepositoryProvider);
    String? runId;
    await waitUntil(tester, () async {
      final RunPage page = await runs.list(limit: 20);
      for (final ProductionRun row in page.runs) {
        if (row.note == note) {
          runId = row.runId;
          return true;
        }
      }
      return false;
    }, description: 'the planned production run');

    await tapKey(tester, 'run_start');
    await waitUntil(
      tester,
      () async => (await runs.get(runId!)).status == RunStatus.inProgress,
      description: 'the started run',
    );
    await waitForKey(tester, 'run_complete', timeout: const Duration(seconds: 60));
    await tapKey(tester, 'run_complete');
    await waitForKey(tester, 'run_confirm_complete', timeout: const Duration(seconds: 60));
    await tapKey(tester, 'run_confirm_complete');

    ProductionRun? completed;
    await waitUntil(
      tester,
      () async {
        final ProductionRun run = await runs.get(runId!);
        if (run.status == RunStatus.completed) {
          completed = run;
          return true;
        }
        return false;
      },
      timeout: const Duration(seconds: 120),
      description: 'the completed run',
    );
    final ProductionRun result = completed!;
    if (result.inventoryStatus == RunInventoryStatus.applied) {
      await waitForKey(tester, 'run_reverse', timeout: const Duration(seconds: 60));
      logStep('PRODUCTION', 'run completed; stock posting applied');
    } else if (result.inventoryStatus == RunInventoryStatus.failed) {
      await waitForKey(tester, 'run_resend', timeout: const Duration(seconds: 60));
      logStep('PRODUCTION', 'run completed; stock posting failed and is offered for resend');
    } else {
      // PENDING is the saga still in flight; the screen polls the status banner.
      logStep('PRODUCTION', 'run completed; stock posting pending');
    }
    expect(result.status, RunStatus.completed);
  }, timeout: const Timeout(Duration(minutes: 15)));
}

Future<Item> _findItem(ItemsSource items, String sku) async {
  final ItemPage page = await items.list(search: sku, limit: 20);
  for (final Item item in page.items) {
    if (item.sku == sku) return item;
  }
  throw StateError('the staging catalogue has no seeded item $sku');
}

Future<Bom?> _activeBom(BomsSource boms, String itemId, String materialItemId) async {
  final BomPage page = await boms.list(itemId: itemId, status: BomStatus.active, limit: 50);
  for (final Bom row in page.boms) {
    if (row.itemId == itemId &&
        row.lines.any((BomLine line) => line.materialItemId == materialItemId)) {
      return row;
    }
  }
  return null;
}
