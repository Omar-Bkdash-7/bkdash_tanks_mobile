import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/features/inventory/application/inventory_providers.dart';
import 'package:bkdash_staff/features/inventory/data/adjustments_repository.dart';
import 'package:bkdash_staff/features/inventory/data/items_repository.dart';
import 'package:bkdash_staff/features/inventory/domain/item.dart';
import 'package:bkdash_staff/features/inventory/domain/stock_adjustment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/e2e_app.dart';
import 'support/e2e_environment.dart';

/// S9.4 — warehouse stocktake against staging: scan, count, confirm, and check
/// that the server holds a confirmed stocktake document for the count.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('warehouse clerk counts an item through a confirmed stocktake', (
    WidgetTester tester,
  ) async {
    final E2EEnvironment env = E2EEnvironment.fromDefines();
    final E2EMailbox mailbox = E2EMailbox(baseUrl: env.mailboxUrl, token: env.mailboxToken);
    addTearDown(mailbox.close);

    final ProviderContainer container = await launchStaffE2EApp(
      tester,
      env,
      env.warehouseEmail,
      mailbox,
    );
    final AppLocalizations l10n = l10nOf(tester);
    expectLanguageDirection(tester, env);
    logStep('WAREHOUSE', '${env.language.name} shell ready');

    final ItemsSource items = container.read(itemsRepositoryProvider);
    final ItemPage itemPage = await items.list(search: 'GL-TANK-1000', limit: 20);
    Item? item;
    for (final Item row in itemPage.items) {
      if (row.sku == 'GL-TANK-1000') item = row;
    }
    if (item == null) {
      throw StateError('the staging catalogue has no seeded item GL-TANK-1000');
    }
    final String itemId = item.itemId;

    final AdjustmentsSource adjustments = container.read(adjustmentsRepositoryProvider);
    final AdjustmentPage before = await adjustments.list(limit: 100);
    final Set<String> beforeIds = <String>{
      for (final StockAdjustment row in before.adjustments) row.adjustmentId,
    };

    await openTab(tester, Icons.inventory_2_outlined);
    await waitForKey(tester, 'inventory_more', timeout: const Duration(seconds: 60));
    await tapKey(tester, 'inventory_more');
    await waitFor(tester, find.text(l10n.inventory_adjustmentsTitle));
    await tapFinder(tester, find.text(l10n.inventory_adjustmentsTitle).last);
    await waitForKey(tester, 'stocktake_new', timeout: const Duration(seconds: 60));
    await tapKey(tester, 'stocktake_new');
    await waitForKey(tester, 'stocktake_scan', timeout: const Duration(seconds: 60));

    await enterKey(tester, 'stocktake_scan', item.sku);
    await tapKey(tester, 'stocktake_scan_add');
    await waitForKey(tester, 'stocktake_count_$itemId', timeout: const Duration(seconds: 60));
    await enterKey(tester, 'stocktake_count_$itemId', '1');
    // The form is a lazy list and the keyboard is up: the confirm button is
    // below the fold until the list scrolls to it.
    await scrollToKey(tester, 'stocktake_confirm');
    await tapKey(tester, 'stocktake_confirm');
    await waitForKey(tester, 'stocktake_summary_continue', timeout: const Duration(seconds: 90));
    await tapKey(tester, 'stocktake_summary_continue');
    await waitForKey(tester, 'stocktake_confirm_final');
    await tapKey(tester, 'stocktake_confirm_final');

    StockAdjustment? confirmed;
    await waitUntil(
      tester,
      () async {
        final AdjustmentPage page = await adjustments.list(limit: 50);
        for (final StockAdjustment row in page.adjustments) {
          if (!beforeIds.contains(row.adjustmentId) &&
              row.status == AdjustmentStatus.confirmed &&
              row.type == AdjustmentType.stocktake &&
              row.lines.any((AdjustmentLine line) => line.itemId == itemId)) {
            confirmed = row;
            return true;
          }
        }
        return false;
      },
      timeout: const Duration(seconds: 90),
      description: 'the confirmed stocktake document',
    );
    expect(confirmed!.docNo, isNotEmpty);
    final String docNo = confirmed!.docNo;
    await waitFor(
      tester,
      find.textContaining(docNo),
      timeout: const Duration(seconds: 60),
      description: 'the confirmed stocktake detail',
    );
    logStep('WAREHOUSE', 'stocktake confirmed');
  }, timeout: const Timeout(Duration(minutes: 15)));
}
