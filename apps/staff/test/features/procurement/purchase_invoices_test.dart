import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/features/pending/application/pending_submissions_controller.dart';
import 'package:bkdash_staff/features/pending/data/pending_submission_store.dart';
import 'package:bkdash_staff/features/procurement/application/purchase_invoice_transitions.dart';
import 'package:bkdash_staff/features/procurement/application/purchase_invoices_controller.dart';
import 'package:bkdash_staff/features/procurement/data/purchase_invoices_repository.dart';
import 'package:bkdash_staff/features/procurement/domain/purchase_invoice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/procurement_harness.dart';
import '../../support/staff_harness.dart';

/// A pending-submission store that stays in memory.
final class _MemoryPendingStore implements PendingSubmissionStore {
  List<BkdPendingSubmission> items = <BkdPendingSubmission>[];

  @override
  Future<List<BkdPendingSubmission>> read() async => items;

  @override
  Future<void> write(List<BkdPendingSubmission> submissions) async {
    items = submissions;
  }
}

/// A purchase invoice source over a fixed set that records every request.
final class FakePurchaseInvoices implements PurchaseInvoicesSource {
  FakePurchaseInvoices({
    List<Map<String, Object?>>? rows,
    this.failure,
    this.loadMoreFailure,
    this.confirmFailure,
    this.cancelFailure,
    this.retryFailure,
  }) : rows = rows ?? <Map<String, Object?>>[purchaseBody()];

  final List<Map<String, Object?>> rows;
  AppFailure? failure;
  AppFailure? loadMoreFailure;
  AppFailure? confirmFailure;
  AppFailure? cancelFailure;
  AppFailure? retryFailure;

  int calls = 0;
  String? lastSupplierId;
  int lastOffset = 0;
  PurchaseInvoiceWrite? lastCreate;
  PurchaseInvoiceWrite? lastUpdate;
  int? lastExpectedVersion;
  String? confirmedId;
  String? cancelledId;
  String? lastCancelReason;
  String? retriedId;
  final List<String> keys = <String>[];

  Map<String, Object?> _row([Map<String, Object?>? override]) => override ?? rows.first;

  @override
  Future<PurchaseInvoicePage> list({String? supplierId, int limit = 20, int offset = 0}) async {
    calls++;
    lastSupplierId = supplierId;
    lastOffset = offset;
    final AppFailure? thrown = offset > 0 ? (loadMoreFailure ?? failure) : failure;
    if (thrown != null) throw thrown;
    final List<Map<String, Object?>> matched = supplierId == null
        ? rows
        : rows.where((row) => row['supplierId'] == supplierId).toList();
    return PurchaseInvoicePage.fromJson(<String, Object?>{
      'invoices': matched.skip(offset).take(limit).toList(),
      'total': matched.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<PurchaseInvoice> get(String invoiceId) async => PurchaseInvoice.fromJson(_row());

  @override
  Future<PurchaseInvoice> create(
    PurchaseInvoiceWrite write, {
    required String idempotencyKey,
  }) async {
    lastCreate = write;
    keys.add(idempotencyKey);
    return PurchaseInvoice.fromJson(<String, Object?>{...purchaseBody(), 'invoiceId': 'pi-new'});
  }

  @override
  Future<PurchaseInvoice> update(
    String invoiceId,
    PurchaseInvoiceWrite write, {
    required int expectedVersion,
    required String idempotencyKey,
  }) async {
    lastUpdate = write;
    lastExpectedVersion = expectedVersion;
    keys.add(idempotencyKey);
    return PurchaseInvoice.fromJson(_row());
  }

  @override
  Future<PurchaseInvoice> confirm(String invoiceId, {required String idempotencyKey}) async {
    confirmedId = invoiceId;
    keys.add(idempotencyKey);
    final AppFailure? thrown = confirmFailure;
    if (thrown != null) throw thrown;
    return PurchaseInvoice.fromJson(<String, Object?>{
      ...purchaseBody(),
      'status': 'CONFIRMED',
      'inventoryStatus': 'PENDING',
    });
  }

  @override
  Future<PurchaseInvoice> cancel(
    String invoiceId, {
    String? reason,
    required String idempotencyKey,
  }) async {
    cancelledId = invoiceId;
    lastCancelReason = reason;
    keys.add(idempotencyKey);
    final AppFailure? thrown = cancelFailure;
    if (thrown != null) throw thrown;
    return PurchaseInvoice.fromJson(<String, Object?>{
      ...purchaseBody(),
      'status': 'CANCELLED',
      'inventoryStatus': 'NOT_REQUIRED',
    });
  }

  @override
  Future<PurchaseInvoice> retry(String invoiceId, {required String idempotencyKey}) async {
    retriedId = invoiceId;
    keys.add(idempotencyKey);
    final AppFailure? thrown = retryFailure;
    if (thrown != null) throw thrown;
    return PurchaseInvoice.fromJson(<String, Object?>{
      ...purchaseBody(),
      'status': 'CONFIRMED',
      'inventoryStatus': 'PENDING',
    });
  }
}

void main() {
  group('purchase invoice parsing', () {
    test('reads a draft with its lines', () {
      final PurchaseInvoice invoice = PurchaseInvoice.fromJson(purchaseBody());

      expect(invoice.docNo, 'PI-0001');
      expect(invoice.isDraft, isTrue);
      expect(invoice.lines.single.itemName, 'Steel bar');
      expect(invoice.lines.single.quantity.toApiString(), '2');
      expect(invoice.paymentStatus, PurchasePaymentStatus.unpaid);
    });

    test('offers the retry only on a failed stock posting', () {
      final PurchaseInvoice failed = PurchaseInvoice.fromJson(
        purchaseBody(status: 'CONFIRMED', inventoryStatus: 'FAILED', inventoryError: 'no_stock'),
      );
      final PurchaseInvoice pending = PurchaseInvoice.fromJson(
        purchaseBody(status: 'CONFIRMED', inventoryStatus: 'PENDING'),
      );

      expect(failed.canRetry, isTrue);
      expect(failed.inventoryError, 'no_stock');
      expect(pending.canRetry, isFalse);
    });

    test('refuses a status the contract does not have', () {
      expect(
        () => PurchaseInvoice.fromJson(purchaseBody(status: 'APPROVED')),
        throwsFormatException,
      );
    });

    test('sends the lines and drops the supplier from an update', () {
      final PurchaseInvoiceWrite write = PurchaseInvoiceWrite(
        supplierId: 'sup-1',
        invoiceDate: BusinessDate.parse('2026-02-01'),
        currency: 'SYP',
        fxRate: '1',
        lines: const <PurchaseInvoiceLineInput>[
          PurchaseInvoiceLineInput(itemId: 'item-1', quantity: '2.000', unitCost: '1500.00'),
        ],
      );

      expect(write.toJson()['supplierId'], 'sup-1');
      final Map<String, Object?> update = write.toUpdateJson(4);
      expect(update.containsKey('supplierId'), isFalse);
      expect(update['expectedVersion'], 4);
      expect((update['lines']! as List<Object?>).single, <String, Object?>{
        'itemId': 'item-1',
        'quantity': '2.000',
        'unitPrice': '1500.00',
      });
    });
  });

  group('purchase invoices list', () {
    testWidgets('lists the drafts with their state', (tester) async {
      await pumpProcurement(
        tester,
        purchases: FakePurchaseInvoices(),
        location: '/more/procurement/invoices',
      );

      expect(find.text('PI-0001'), findsOneWidget);
      expect(find.text('Draft'), findsOneWidget);
      expect(find.textContaining('3,000'), findsWidgets);
    });

    testWidgets('reads one supplier only', (tester) async {
      final FakePurchaseInvoices purchases = FakePurchaseInvoices();
      await pumpProcurement(
        tester,
        purchases: purchases,
        location: '/more/procurement/invoices?supplierId=sup-1',
      );

      expect(purchases.lastSupplierId, 'sup-1');
    });

    testWidgets('hides the create action without procurement:write', (tester) async {
      await pumpProcurement(
        tester,
        purchases: FakePurchaseInvoices(),
        location: '/more/procurement/invoices',
        permissions: const <String>['procurement:read'],
      );

      expect(find.byKey(const Key('purchase_new')), findsNothing);
    });
  });

  group('purchase invoice detail', () {
    testWidgets('hides the cost fields without costs:read', (tester) async {
      await pumpProcurement(
        tester,
        purchases: FakePurchaseInvoices(),
        location: '/more/procurement/invoices/pi-1',
        permissions: const <String>['procurement:read', 'procurement:write'],
      );

      expect(find.text('Total in the base currency'), findsNothing);
      expect(find.textContaining('1500'), findsNothing);
    });

    testWidgets('shows the cost fields with costs:read', (tester) async {
      await pumpProcurement(
        tester,
        purchases: FakePurchaseInvoices(),
        location: '/more/procurement/invoices/pi-1',
        permissions: const <String>[
          'procurement:read',
          'procurement:write',
          'costs:read',
          'inventory:read',
        ],
      );

      expect(find.text('Total in the base currency'), findsOneWidget);
      expect(find.textContaining('1500'), findsWidgets);
    });

    testWidgets('confirms only after the question, with one key', (tester) async {
      final FakePurchaseInvoices purchases = FakePurchaseInvoices();
      await pumpProcurement(
        tester,
        purchases: purchases,
        location: '/more/procurement/invoices/pi-1',
      );

      await tester.tap(find.byKey(const Key('purchase_confirm')));
      await tester.pumpAndSettle();
      expect(purchases.confirmedId, isNull);

      await tester.tap(find.byKey(const Key('purchase_confirm_yes')));
      await tester.pumpAndSettle();

      expect(purchases.confirmedId, 'pi-1');
      expect(purchases.keys, hasLength(1));
    });

    testWidgets('cancels a confirmed invoice with a typed reason', (tester) async {
      final FakePurchaseInvoices purchases = FakePurchaseInvoices(
        rows: <Map<String, Object?>>[purchaseBody(status: 'CONFIRMED', inventoryStatus: 'APPLIED')],
      );
      await pumpProcurement(
        tester,
        purchases: purchases,
        location: '/more/procurement/invoices/pi-1',
      );

      expect(find.byKey(const Key('purchase_confirm')), findsNothing);
      await tester.tap(find.byKey(const Key('purchase_cancel')));
      await tester.pumpAndSettle();
      expect(purchases.cancelledId, isNull);

      await tester.enterText(find.byType(TextField), 'supplier sent the wrong goods');
      await tester.tap(find.text('Cancel invoice').last);
      await tester.pumpAndSettle();

      expect(purchases.cancelledId, 'pi-1');
      expect(purchases.lastCancelReason, 'supplier sent the wrong goods');
      expect(purchases.keys, hasLength(1));
    });

    testWidgets('offers the retry on a failed stock posting', (tester) async {
      final FakePurchaseInvoices purchases = FakePurchaseInvoices(
        rows: <Map<String, Object?>>[
          purchaseBody(status: 'CONFIRMED', inventoryStatus: 'FAILED', inventoryError: 'no_stock'),
        ],
      );
      await pumpProcurement(
        tester,
        purchases: purchases,
        location: '/more/procurement/invoices/pi-1',
      );

      expect(find.text('no_stock'), findsOneWidget);
      await tester.tap(find.byKey(const Key('purchase_retry')));
      await tester.pumpAndSettle();

      expect(purchases.retriedId, 'pi-1');
    });

    testWidgets('keeps the saga state visible after a timeout', (tester) async {
      final FakePurchaseInvoices purchases = FakePurchaseInvoices(
        confirmFailure: const NetworkFailure(message: 'offline'),
      );
      await pumpProcurement(
        tester,
        purchases: purchases,
        location: '/more/procurement/invoices/pi-1',
      );

      await tester.tap(find.byKey(const Key('purchase_confirm')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('purchase_confirm_yes')));
      await tester.pumpAndSettle();

      final AppLocalizations en = await AppLocalizations.delegate.load(const Locale('en'));
      expect(find.textContaining(en.error_network), findsOneWidget);
      expect(find.byKey(const Key('purchase_confirm')), findsOneWidget);
    });
  });

  group('purchase invoice form', () {
    testWidgets('tapping the supplier row opens the supplier picker', (tester) async {
      final FakePurchaseInvoices purchases = FakePurchaseInvoices();
      await pumpProcurement(
        tester,
        purchases: purchases,
        location: '/more/procurement/invoices/new',
      );

      await tester.tap(find.byKey(const Key('purchase_supplier')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('procurement_supplier_sup-1')));
      await tester.pumpAndSettle();

      expect(find.text('Damascus Steel'), findsOneWidget);
    });

    testWidgets('writes the supplier, the lines and the fx rate', (tester) async {
      final FakePurchaseInvoices purchases = FakePurchaseInvoices();
      await pumpProcurement(
        tester,
        purchases: purchases,
        location: '/more/procurement/invoices/new?supplierId=sup-1',
      );

      await tester.tap(find.byKey(const Key('purchase_add_line')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('purchase_item_item-1')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('purchase_qty_item-1')), '2.5');
      await tester.enterText(find.byKey(const Key('purchase_cost_item-1')), '1500');
      await tester.tap(find.byKey(const Key('purchase_save')));
      await tester.pumpAndSettle();

      final Map<String, Object?> body = purchases.lastCreate!.toJson();
      expect(body['supplierId'], 'sup-1');
      expect(body['currency'], 'SYP');
      expect(body['fxRate'], '1');
      expect((body['lines']! as List<Object?>).single, <String, Object?>{
        'itemId': 'item-1',
        'quantity': '2.5',
        'unitPrice': '1500',
      });
    });

    testWidgets('stops a line without a quantity', (tester) async {
      final FakePurchaseInvoices purchases = FakePurchaseInvoices();
      await pumpProcurement(
        tester,
        purchases: purchases,
        location: '/more/procurement/invoices/new?supplierId=sup-1',
      );

      await tester.tap(find.byKey(const Key('purchase_add_line')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('purchase_item_item-1')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('purchase_qty_item-1')), '0');
      await tester.enterText(find.byKey(const Key('purchase_cost_item-1')), '1500');
      await tester.tap(find.byKey(const Key('purchase_save')));
      await tester.pumpAndSettle();

      expect(purchases.lastCreate, isNull);
      expect(find.text('Add at least one line with a valid quantity and cost.'), findsOneWidget);
    });

    testWidgets('saves a free line at a zero unit price', (tester) async {
      final FakePurchaseInvoices purchases = FakePurchaseInvoices();
      await pumpProcurement(
        tester,
        purchases: purchases,
        location: '/more/procurement/invoices/new?supplierId=sup-1',
      );

      await tester.tap(find.byKey(const Key('purchase_add_line')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('purchase_item_item-1')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('purchase_qty_item-1')), '2');
      await tester.enterText(find.byKey(const Key('purchase_cost_item-1')), '0');
      await tester.tap(find.byKey(const Key('purchase_save')));
      await tester.pumpAndSettle();

      expect(purchases.lastCreate, isNotNull);
    });

    testWidgets('defaults the currency to the configured base', (tester) async {
      final FakePurchaseInvoices purchases = FakePurchaseInvoices();
      await pumpProcurement(
        tester,
        purchases: purchases,
        config: staffTestConfig(baseCurrency: 'USD', secondaryCurrency: 'SYP'),
        location: '/more/procurement/invoices/new?supplierId=sup-1',
      );

      await tester.tap(find.byKey(const Key('purchase_add_line')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('purchase_item_item-1')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('purchase_qty_item-1')), '2');
      await tester.enterText(find.byKey(const Key('purchase_cost_item-1')), '1500');
      await tester.tap(find.byKey(const Key('purchase_save')));
      await tester.pumpAndSettle();

      expect(purchases.lastCreate!.currency, 'USD');
    });

    testWidgets('stops a draft with no line', (tester) async {
      final FakePurchaseInvoices purchases = FakePurchaseInvoices();
      await pumpProcurement(
        tester,
        purchases: purchases,
        location: '/more/procurement/invoices/new?supplierId=sup-1',
      );

      await tester.tap(find.byKey(const Key('purchase_save')));
      await tester.pumpAndSettle();

      expect(purchases.lastCreate, isNull);
    });

    testWidgets('edits with the version it read', (tester) async {
      final FakePurchaseInvoices purchases = FakePurchaseInvoices(
        rows: <Map<String, Object?>>[purchaseBody(version: 7)],
      );
      await pumpProcurement(
        tester,
        purchases: purchases,
        location: '/more/procurement/invoices/pi-1/edit',
      );

      await tester.tap(find.byKey(const Key('purchase_save')));
      await tester.pumpAndSettle();

      expect(purchases.lastExpectedVersion, 7);
      expect(purchases.lastUpdate!.supplierId, 'sup-1');
      expect(purchases.keys.single, isNotEmpty);
    });

    testWidgets('keeps the invoice currency on edit when the base is another one', (tester) async {
      final FakePurchaseInvoices purchases = FakePurchaseInvoices(
        rows: <Map<String, Object?>>[
          <String, Object?>{...purchaseBody(version: 7), 'currency': 'USD'},
        ],
      );
      await pumpProcurement(
        tester,
        purchases: purchases,
        config: staffTestConfig(baseCurrency: 'SYP', secondaryCurrency: 'USD'),
        location: '/more/procurement/invoices/pi-1/edit',
      );

      await tester.tap(find.byKey(const Key('purchase_save')));
      await tester.pumpAndSettle();

      expect(purchases.lastUpdate!.currency, 'USD');
    });

    testWidgets('prefills the official rate on a currency switch without overwriting edits', (
      tester,
    ) async {
      final FakePurchaseInvoices purchases = FakePurchaseInvoices();
      await pumpProcurement(
        tester,
        purchases: purchases,
        location: '/more/procurement/invoices/new?supplierId=sup-1',
      );
      String rateText() => tester
          .widget<EditableText>(
            find.descendant(
              of: find.byKey(const Key('purchase_fx_rate')),
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .text;

      expect(rateText(), '1');
      await tester.tap(find.text('USD'));
      await tester.pumpAndSettle();
      expect(rateText(), '12500');
      expect(find.text('Official rate: 12500'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('purchase_fx_rate')), '13000');
      await tester.pump();
      await tester.tap(find.text('SYP'));
      await tester.pumpAndSettle();
      expect(rateText(), '1');

      await tester.tap(find.text('USD'));
      await tester.pumpAndSettle();
      expect(rateText(), '12500');
    });
  });

  group('pending tray seams', () {
    test('checks and replays a purchase confirm with the stored key', () async {
      final FakePurchaseInvoices purchases = FakePurchaseInvoices(
        rows: <Map<String, Object?>>[purchaseBody(status: 'CONFIRMED', inventoryStatus: 'APPLIED')],
      );
      final _MemoryPendingStore store = _MemoryPendingStore();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          purchaseInvoicesRepositoryProvider.overrideWithValue(purchases),
          pendingSubmissionStoreProvider.overrideWithValue(store),
        ],
      );
      try {
        container.read(purchasePendingHandlersProvider);
        final BkdPendingSubmission submission = BkdPendingSubmission(
          id: 'purchase-confirm:pi-1',
          idempotencyKey: 'stored-key',
          title: 'PI-0001',
          createdAt: DateTime.utc(2026, 2, 1),
        );

        expect(await pendingHandlerRegistry.statusCheck!(submission), isTrue);

        await pendingHandlerRegistry.retry!(submission);
        await Future<void>.delayed(Duration.zero);

        expect(purchases.confirmedId, 'pi-1');
        expect(purchases.keys, <String>['stored-key']);
        expect(store.items, isEmpty);
      } finally {
        container.dispose();
      }

      // The purchase provider gives the sales pair back when it goes away.
      expect(pendingHandlerRegistry.statusCheck, isNull);
      expect(pendingHandlerRegistry.retry, isNull);
    });
  });
}
