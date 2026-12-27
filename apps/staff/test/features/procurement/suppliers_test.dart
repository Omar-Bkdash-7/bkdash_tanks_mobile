import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_staff/features/procurement/data/purchase_invoices_repository.dart';
import 'package:bkdash_staff/features/procurement/data/supplier_payments_repository.dart';
import 'package:bkdash_staff/features/procurement/domain/purchase_invoice.dart';
import 'package:bkdash_staff/features/procurement/domain/supplier.dart';
import 'package:bkdash_staff/features/procurement/domain/supplier_payment.dart';
import 'package:bkdash_staff/features/procurement/domain/supplier_statement.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/procurement_harness.dart';

/// A purchase source that only records the scope the list asked for.
final class _RecordingPurchases implements PurchaseInvoicesSource {
  final List<String?> scopes = <String?>[];

  @override
  Future<PurchaseInvoicePage> list({String? supplierId, int limit = 20, int offset = 0}) async {
    scopes.add(supplierId);
    return const PurchaseInvoicePage(invoices: <PurchaseInvoice>[], total: 0, limit: 20, offset: 0);
  }

  @override
  Future<PurchaseInvoice> get(String invoiceId) => throw UnimplementedError();

  @override
  Future<PurchaseInvoice> create(PurchaseInvoiceWrite write, {required String idempotencyKey}) =>
      throw UnimplementedError();

  @override
  Future<PurchaseInvoice> update(
    String invoiceId,
    PurchaseInvoiceWrite write, {
    required int expectedVersion,
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<PurchaseInvoice> confirm(String invoiceId, {required String idempotencyKey}) =>
      throw UnimplementedError();

  @override
  Future<PurchaseInvoice> cancel(
    String invoiceId, {
    String? reason,
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<PurchaseInvoice> retry(String invoiceId, {required String idempotencyKey}) =>
      throw UnimplementedError();
}

/// A payment source that only records the scope the list asked for.
final class _RecordingPayments implements SupplierPaymentsSource {
  final List<String?> scopes = <String?>[];

  @override
  Future<SupplierPaymentPage> list({String? supplierId, int limit = 20, int offset = 0}) async {
    scopes.add(supplierId);
    return const SupplierPaymentPage(payments: <SupplierPayment>[], total: 0, limit: 20, offset: 0);
  }

  @override
  Future<SupplierPayment> get(String paymentId) => throw UnimplementedError();

  @override
  Future<SupplierPayment> create(SupplierPaymentWrite write, {required String idempotencyKey}) =>
      throw UnimplementedError();

  @override
  Future<SupplierPayment> voidPayment(
    String paymentId, {
    String? reason,
    required String idempotencyKey,
  }) => throw UnimplementedError();
}

void main() {
  group('supplier parsing', () {
    test('reads a row the contract sends', () {
      final Supplier supplier = Supplier.fromJson(supplierBody());

      expect(supplier.code, 'SUP-1');
      expect(supplier.name, 'Damascus Steel');
      expect(supplier.isActive, isTrue);
      expect(supplier.defaultCurrency, 'SYP');
      expect(supplier.paymentTermsDays, 30);
    });

    test('refuses a row that omits an optional key', () {
      final Map<String, Object?> body = supplierBody()..remove('notes');

      expect(() => Supplier.fromJson(body), throwsFormatException);
    });

    test('sends no null field on a create and a null field on an update', () {
      const SupplierWrite write = SupplierWrite(code: 'SUP-2', name: 'New one');

      expect(write.toJson(includeNulls: false), <String, Object?>{
        'code': 'SUP-2',
        'name': 'New one',
      });
      expect(write.toJson(includeNulls: true)['phone'], isNull);
    });
  });

  group('suppliers list', () {
    testWidgets('lists the suppliers with their state', (tester) async {
      await pumpProcurement(tester);

      expect(find.text('Damascus Steel'), findsOneWidget);
      expect(find.text('SUP-1'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
    });

    testWidgets('searches from the first page with a trimmed term', (tester) async {
      final FakeSuppliers suppliers = FakeSuppliers();
      await pumpProcurement(tester, suppliers: suppliers);

      await tester.enterText(find.byType(TextField), '  steel  ');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(suppliers.lastSearch, 'steel');
      expect(suppliers.lastOffset, 0);
    });

    testWidgets('reads the next page without repeating a row', (tester) async {
      final FakeSuppliers suppliers = FakeSuppliers(
        rows: <Map<String, Object?>>[
          for (int index = 0; index < 45; index++)
            supplierBody(id: 'sup-$index', code: 'SUP-$index', name: 'Supplier $index'),
        ],
      );
      await pumpProcurement(tester, suppliers: suppliers, size: const Size(400, 800));

      await tester.drag(find.text('Supplier 0'), const Offset(0, -4000));
      await tester.pumpAndSettle();

      expect(suppliers.lastOffset, 20);
      expect(find.text('Supplier 0'), findsNothing);
      expect(find.text('Supplier 20'), findsOneWidget);
    });

    testWidgets('shows the forbidden state on a 403', (tester) async {
      await pumpProcurement(tester, suppliers: FakeSuppliers(failure: const ForbiddenFailure()));

      expect(find.text('Damascus Steel'), findsNothing);
      expect(find.text('Search suppliers'), findsOneWidget);
    });

    testWidgets('hides the create action without procurement:write', (tester) async {
      await pumpProcurement(tester, permissions: const <String>['procurement:read']);

      expect(find.byKey(const Key('supplier_new')), findsNothing);
    });
  });

  group('procurement entry points', () {
    testWidgets('opens all purchase invoices from the suppliers screen', (tester) async {
      final _RecordingPurchases purchases = _RecordingPurchases();
      await pumpProcurement(tester, purchases: purchases);

      await tester.tap(find.byKey(const Key('procurement_invoices_button')));
      await tester.pumpAndSettle();

      expect(find.text('Purchase invoices'), findsOneWidget);
      expect(purchases.scopes.last, isNull);
    });

    testWidgets('opens all supplier payments from the suppliers screen', (tester) async {
      final _RecordingPayments payments = _RecordingPayments();
      await pumpProcurement(tester, payments: payments);

      await tester.tap(find.byKey(const Key('procurement_payments_button')));
      await tester.pumpAndSettle();

      expect(find.text('Supplier payments'), findsOneWidget);
      expect(payments.scopes.last, isNull);
    });

    testWidgets('opens the supplier-scoped lists from the detail', (tester) async {
      final _RecordingPurchases purchases = _RecordingPurchases();
      final _RecordingPayments payments = _RecordingPayments();
      await pumpProcurement(
        tester,
        purchases: purchases,
        payments: payments,
        location: '/more/procurement/sup-1',
      );

      await tester.tap(find.byKey(const Key('supplier_invoices')));
      await tester.pumpAndSettle();

      expect(find.text('Purchase invoices'), findsOneWidget);
      expect(purchases.scopes.last, 'sup-1');

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('supplier_payments')));
      await tester.pumpAndSettle();

      expect(find.text('Supplier payments'), findsOneWidget);
      expect(payments.scopes.last, 'sup-1');
    });

    testWidgets('hides the list links without procurement:read', (tester) async {
      await pumpProcurement(tester, permissions: const <String>['procurement:write']);

      expect(find.byKey(const Key('procurement_invoices_button')), findsNothing);
      expect(find.byKey(const Key('procurement_payments_button')), findsNothing);
    });
  });

  group('supplier writes', () {
    testWidgets('creates with the code and the name only', (tester) async {
      final FakeSuppliers suppliers = FakeSuppliers();
      await pumpProcurement(tester, suppliers: suppliers, location: '/more/procurement/new');

      await tester.enterText(find.byKey(const Key('supplier_code')), 'SUP-9');
      await tester.enterText(find.byKey(const Key('supplier_name')), 'Nine Co');
      await tester.tap(find.byKey(const Key('supplier_save')));
      await tester.pumpAndSettle();

      final Map<String, Object?> body = suppliers.lastCreate!.toJson(includeNulls: false);
      expect(body, <String, Object?>{'code': 'SUP-9', 'name': 'Nine Co'});
      expect(suppliers.keys.single, isNotEmpty);
    });

    testWidgets('stops a code the contract would refuse', (tester) async {
      final FakeSuppliers suppliers = FakeSuppliers();
      await pumpProcurement(tester, suppliers: suppliers, location: '/more/procurement/new');

      await tester.enterText(find.byKey(const Key('supplier_code')), 'bad code!');
      await tester.enterText(find.byKey(const Key('supplier_name')), 'Nine Co');
      await tester.tap(find.byKey(const Key('supplier_save')));
      await tester.pumpAndSettle();

      expect(suppliers.lastCreate, isNull);
      expect(find.text('Use 1 to 20 letters, digits, dot, dash or underscore.'), findsOneWidget);
    });

    testWidgets('chooses the default currency from the configured ones', (tester) async {
      final FakeSuppliers suppliers = FakeSuppliers();
      await pumpProcurement(tester, suppliers: suppliers, location: '/more/procurement/new');

      await tester.tap(find.byKey(const Key('supplier_default_currency')));
      await tester.pumpAndSettle();
      expect(find.text('SYP'), findsWidgets);
      expect(find.text('USD'), findsWidgets);
      expect(find.text('No default currency'), findsWidgets);
      await tester.tap(find.text('USD').last);
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('supplier_code')), 'SUP-9');
      await tester.enterText(find.byKey(const Key('supplier_name')), 'Nine Co');
      await tester.tap(find.byKey(const Key('supplier_save')));
      await tester.pumpAndSettle();

      expect(suppliers.lastCreate!.defaultCurrency, 'USD');
    });

    testWidgets('an edit normalises and keeps a legacy currency', (tester) async {
      final FakeSuppliers suppliers = FakeSuppliers(
        rows: <Map<String, Object?>>[supplierBody(defaultCurrency: 'gbp')],
      );
      await pumpProcurement(tester, suppliers: suppliers, location: '/more/procurement/sup-1/edit');

      expect(find.text('gbp'), findsNothing);
      expect(find.text('GBP'), findsWidgets);

      await tester.ensureVisible(find.byKey(const Key('supplier_save')));
      await tester.tap(find.byKey(const Key('supplier_save')));
      await tester.pumpAndSettle();

      expect(suppliers.lastUpdate!.defaultCurrency, 'GBP');
    });

    testWidgets('an edit can clear the default currency', (tester) async {
      final FakeSuppliers suppliers = FakeSuppliers(
        rows: <Map<String, Object?>>[supplierBody(defaultCurrency: 'usd')],
      );
      await pumpProcurement(tester, suppliers: suppliers, location: '/more/procurement/sup-1/edit');

      expect(find.text('usd'), findsNothing);
      expect(find.text('USD'), findsWidgets);

      await tester.ensureVisible(find.byKey(const Key('supplier_default_currency')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('supplier_default_currency')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('No default currency').last);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('supplier_save')));
      await tester.tap(find.byKey(const Key('supplier_save')));
      await tester.pumpAndSettle();

      expect(suppliers.lastUpdate!.defaultCurrency, isNull);
      expect(suppliers.lastUpdate!.toJson(includeNulls: true)['defaultCurrency'], isNull);
    });

    testWidgets('deactivates only after the confirmation', (tester) async {
      final FakeSuppliers suppliers = FakeSuppliers();
      await pumpProcurement(tester, suppliers: suppliers, location: '/more/procurement/sup-1');

      await tester.tap(find.byKey(const Key('supplier_deactivate')));
      await tester.pumpAndSettle();
      expect(suppliers.lastDeactivatedId, isNull);

      await tester.tap(find.byKey(const Key('supplier_deactivate_confirm')));
      await tester.pumpAndSettle();

      expect(suppliers.lastDeactivatedId, 'sup-1');
      expect(suppliers.keys.single, isNotEmpty);
    });

    testWidgets('hides the write actions without procurement:write', (tester) async {
      await pumpProcurement(
        tester,
        permissions: const <String>['procurement:read'],
        location: '/more/procurement/sup-1',
      );

      expect(find.byKey(const Key('supplier_opening_balance')), findsNothing);
      expect(find.byKey(const Key('supplier_deactivate')), findsNothing);
      expect(find.byKey(const Key('supplier_statement')), findsOneWidget);
    });
  });

  group('supplier opening balance', () {
    testWidgets('posts the signed amount, the currency and the date', (tester) async {
      final FakeSuppliers suppliers = FakeSuppliers();
      await pumpProcurement(tester, suppliers: suppliers, location: '/more/procurement/sup-1');

      await tester.tap(find.byKey(const Key('supplier_opening_balance')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('opening_balance_amount')), '-1500.50');
      await tester.tap(find.byKey(const Key('opening_balance_save')));
      await tester.pumpAndSettle();

      final Map<String, Object?> body = suppliers.lastOpening!.toJson();
      expect(body['currency'], 'SYP');
      expect(body['amount'], '-1500.50');
      expect(body['businessDate'], matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
      expect(body.containsKey('allowNonEmpty'), isFalse);
    });

    testWidgets('asks once before posting to a ledger that already moved', (tester) async {
      final FakeSuppliers suppliers = FakeSuppliers(
        openingFailure: const BusinessFailure('entries_exist'),
      );
      await pumpProcurement(tester, suppliers: suppliers, location: '/more/procurement/sup-1');

      await tester.tap(find.byKey(const Key('supplier_opening_balance')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('opening_balance_amount')), '900');
      await tester.tap(find.byKey(const Key('opening_balance_save')));
      await tester.pumpAndSettle();

      expect(
        find.text('This supplier already has entries. Record the opening balance anyway?'),
        findsOneWidget,
      );
      expect(suppliers.keys, hasLength(1));

      await tester.tap(find.byKey(const Key('opening_balance_anyway')));
      await tester.pumpAndSettle();

      expect(suppliers.lastOpening!.allowNonEmpty, isTrue);
      expect(suppliers.keys, hasLength(2));
      expect(suppliers.keys.toSet(), hasLength(2));
    });

    testWidgets('refuses a second opening balance for the same currency', (tester) async {
      final FakeSuppliers suppliers = FakeSuppliers(
        openingFailure: const BusinessFailure('already_opened'),
      );
      await pumpProcurement(tester, suppliers: suppliers, location: '/more/procurement/sup-1');

      await tester.tap(find.byKey(const Key('supplier_opening_balance')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('opening_balance_amount')), '900');
      await tester.tap(find.byKey(const Key('opening_balance_save')));
      await tester.pumpAndSettle();

      expect(find.text('An opening balance already exists for this currency.'), findsOneWidget);
      expect(find.byKey(const Key('opening_balance_save')), findsOneWidget);
    });

    testWidgets('stops an amount with three decimals', (tester) async {
      final FakeSuppliers suppliers = FakeSuppliers();
      await pumpProcurement(tester, suppliers: suppliers, location: '/more/procurement/sup-1');

      await tester.tap(find.byKey(const Key('supplier_opening_balance')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('opening_balance_amount')), '1.234');
      await tester.tap(find.byKey(const Key('opening_balance_save')));
      await tester.pumpAndSettle();

      expect(suppliers.lastOpening, isNull);
    });

    testWidgets('stops a zero amount written with decimals', (tester) async {
      final FakeSuppliers suppliers = FakeSuppliers();
      await pumpProcurement(tester, suppliers: suppliers, location: '/more/procurement/sup-1');

      await tester.tap(find.byKey(const Key('supplier_opening_balance')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('opening_balance_amount')), '0.00');
      await tester.tap(find.byKey(const Key('opening_balance_save')));
      await tester.pumpAndSettle();

      expect(suppliers.lastOpening, isNull);
    });
  });

  group('supplier statement', () {
    test('adds every signed entry to the opening balance', () {
      final SupplierStatement statement = SupplierStatement.fromJson(<String, Object?>{
        'supplierId': 'sup-1',
        'supplierName': 'Damascus Steel',
        'currency': 'SYP',
        'openingBalance': '1000.00',
        'entries': <Map<String, Object?>>[
          entryBody(id: 'e-1', type: 'INVOICE', amount: '500.00'),
          entryBody(id: 'e-2', type: 'PAYMENT', amount: '-250.00'),
        ],
        'closingBalance': '1250.00',
      });
      final MoneyScale scale = MoneyScale(
        baseCurrency: 'SYP',
        baseDecimals: 2,
        secondaryCurrency: 'USD',
        secondaryDecimals: 2,
      );

      final List<Money> running = statement.runningBalances(scale);

      expect(running, <Money>[
        Money.parse('1500.00', 'SYP', scale),
        Money.parse('1250.00', 'SYP', scale),
      ]);
      expect(running.last, Money.parse(statement.closingBalance, 'SYP', scale));
    });

    test('renders the statement as CSV with the running balance', () {
      final SupplierStatement statement = SupplierStatement.fromJson(<String, Object?>{
        'supplierId': 'sup-1',
        'supplierName': 'Damascus Steel',
        'currency': 'SYP',
        'openingBalance': '1000.00',
        'entries': <Map<String, Object?>>[
          entryBody(id: 'e-1', type: 'INVOICE', amount: '500.00', sourceId: 'pi-1'),
          entryBody(id: 'e-2', type: 'PAYMENT', amount: '-250.00'),
        ],
        'closingBalance': '1250.00',
      });
      final MoneyScale scale = MoneyScale(
        baseCurrency: 'SYP',
        baseDecimals: 2,
        secondaryCurrency: 'USD',
        secondaryDecimals: 2,
      );

      expect(
        statement.toCsv(scale),
        'businessDate,entryType,sourceType,sourceId,amount,currency,balance\n'
        '2026-02-01,INVOICE,PURCHASE_INVOICE,pi-1,500.00,SYP,1500.00\n'
        '2026-02-01,PAYMENT,PURCHASE_INVOICE,,-250.00,SYP,1250.00\n',
      );
    });

    test('refuses an entry kind the contract does not have', () {
      expect(
        () => SupplierStatement.fromJson(<String, Object?>{
          'supplierId': 'sup-1',
          'supplierName': 'Damascus Steel',
          'currency': 'SYP',
          'openingBalance': '0.00',
          'entries': <Map<String, Object?>>[
            entryBody(id: 'e-1', type: 'WRITE_OFF', amount: '5.00'),
          ],
          'closingBalance': '5.00',
        }),
        throwsFormatException,
      );
    });

    testWidgets('reads the chosen currency and copies the rendered CSV', (tester) async {
      // The copy writes to the clipboard, which is a platform channel in a
      // widget test; without a handler the call never answers.
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
        call,
      ) async {
        if (call.method == 'Clipboard.setData') {
          copied = ((call.arguments as Map<Object?, Object?>)['text'] as String?);
        }
        return null;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final FakeSuppliers suppliers = FakeSuppliers();
      await pumpProcurement(
        tester,
        suppliers: suppliers,
        location: '/more/procurement/sup-1/statement',
      );

      expect(suppliers.lastStatementCurrency, 'SYP');
      expect(find.text('Purchase invoice'), findsOneWidget);
      expect(find.text('Supplier payment'), findsOneWidget);

      await tester.tap(find.byKey(const Key('supplier_statement_share_csv')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // The route has no format=CSV: the share is one read and a local render.
      expect(suppliers.statementCalls, 1);
      expect(
        copied,
        'businessDate,entryType,sourceType,sourceId,amount,currency,balance\n'
        '2026-02-01,INVOICE,PURCHASE_INVOICE,pi-1,500.00,SYP,1500.00\n'
        '2026-02-01,PAYMENT,PURCHASE_INVOICE,,-250.00,SYP,1250.00\n',
      );
      expect(find.text('The CSV was copied.'), findsOneWidget);
    });

    testWidgets('shows the forbidden state on a 403', (tester) async {
      await pumpProcurement(
        tester,
        suppliers: FakeSuppliers(statementFailure: const ForbiddenFailure()),
        location: '/more/procurement/sup-1/statement',
      );

      expect(find.text('Purchase invoice'), findsNothing);
      expect(find.text('Supplier payment'), findsNothing);
    });
  });

  group('keys', () {
    testWidgets('takes a new key for the retry, never a reused one', (tester) async {
      final FakeSuppliers suppliers = FakeSuppliers(
        openingFailure: const BusinessFailure('entries_exist'),
      );
      await pumpProcurement(tester, suppliers: suppliers, location: '/more/procurement/sup-1');

      await tester.tap(find.byKey(const Key('supplier_opening_balance')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('opening_balance_amount')), '10');
      await tester.tap(find.byKey(const Key('opening_balance_save')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('opening_balance_anyway')));
      await tester.pumpAndSettle();

      expect(suppliers.keys.first, isNot(suppliers.keys.last));
    });
  });
}
