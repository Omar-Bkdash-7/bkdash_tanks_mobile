import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/features/procurement/data/purchase_invoices_repository.dart';
import 'package:bkdash_staff/features/procurement/data/supplier_payments_repository.dart';
import 'package:bkdash_staff/features/procurement/domain/purchase_invoice.dart';
import 'package:bkdash_staff/features/procurement/domain/supplier_payment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/procurement_harness.dart';
import '../../support/staff_harness.dart';

/// One supplier payment in the contract's shape.
Map<String, Object?> paymentBody({
  String id = 'pay-1',
  String status = 'CONFIRMED',
  String unallocated = '0.00',
  List<Map<String, Object?>>? allocations,
}) => <String, Object?>{
  'paymentId': id,
  'docNo': 'SP-0001',
  'supplierId': 'sup-1',
  'status': status,
  'paymentDate': '2026-02-05',
  'tenderCurrency': 'SYP',
  'tenderAmount': '5000.00',
  'fxRate': '1',
  'baseAmount': '5000.00',
  'settleCurrency': 'SYP',
  'settleAmount': '5000.00',
  'method': 'CASH',
  'accountId': 'acc-1',
  'reference': 'ref-9',
  'note': null,
  'unallocated': unallocated,
  'voidedAt': null,
  'voidedBy': null,
  'voidReason': null,
  'allocations':
      allocations ??
      <Map<String, Object?>>[
        <String, Object?>{'allocationId': 'al-1', 'invoiceId': 'pi-1', 'amount': '5000.00'},
      ],
};

/// A supplier payment source that records every request.
final class FakePayments implements SupplierPaymentsSource {
  FakePayments({List<Map<String, Object?>>? rows, this.createFailure, this.voidFailure})
    : rows = rows ?? <Map<String, Object?>>[paymentBody()];

  final List<Map<String, Object?>> rows;
  AppFailure? createFailure;
  AppFailure? voidFailure;

  int calls = 0;
  int creates = 0;
  String? lastSupplierId;
  SupplierPaymentWrite? lastCreate;
  String? voidedId;
  String? lastVoidReason;
  final List<String> keys = <String>[];

  @override
  Future<SupplierPaymentPage> list({String? supplierId, int limit = 20, int offset = 0}) async {
    calls++;
    lastSupplierId = supplierId;
    return SupplierPaymentPage.fromJson(<String, Object?>{
      'payments': rows.skip(offset).take(limit).toList(),
      'total': rows.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<SupplierPayment> get(String paymentId) async => SupplierPayment.fromJson(rows.first);

  @override
  Future<SupplierPayment> create(
    SupplierPaymentWrite write, {
    required String idempotencyKey,
  }) async {
    creates++;
    keys.add(idempotencyKey);
    lastCreate = write;
    final AppFailure? thrown = createFailure;
    if (thrown != null) throw thrown;
    return SupplierPayment.fromJson(paymentBody());
  }

  @override
  Future<SupplierPayment> voidPayment(
    String paymentId, {
    String? reason,
    required String idempotencyKey,
  }) async {
    voidedId = paymentId;
    lastVoidReason = reason;
    keys.add(idempotencyKey);
    final AppFailure? thrown = voidFailure;
    if (thrown != null) throw thrown;
    return SupplierPayment.fromJson(paymentBody(status: 'VOIDED'));
  }
}

/// One confirmed, open invoice for `sup-1`, so the form can offer an
/// allocation line.
final class _OpenInvoices implements PurchaseInvoicesSource {
  int calls = 0;
  String? lastSupplierId;

  @override
  Future<PurchaseInvoicePage> list({String? supplierId, int limit = 20, int offset = 0}) async {
    calls++;
    lastSupplierId = supplierId;
    final List<Map<String, Object?>> rows = <Map<String, Object?>>[
      purchaseBody(status: 'CONFIRMED', inventoryStatus: 'APPLIED'),
    ];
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

/// Picks the first account, which the form requires before a write.
Future<void> _pickAccount(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('supplier_payment_account')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('CASH-SYP · Main cashbox (SYP)').last);
  await tester.pumpAndSettle();
}

void main() {
  group('supplier payment parsing', () {
    test('reads a payment with its allocation', () {
      final SupplierPayment payment = SupplierPayment.fromJson(paymentBody());

      expect(payment.docNo, 'SP-0001');
      expect(payment.method, SupplierPaymentMethod.cash);
      expect(payment.allocations.single.invoiceId, 'pi-1');
      expect(payment.isVoided, isFalse);
    });

    test('refuses a state the contract does not have', () {
      expect(() => SupplierPayment.fromJson(paymentBody(status: 'DRAFT')), throwsFormatException);
    });

    test('sends an allocation only when the form filled one', () {
      final SupplierPaymentWrite anyway = SupplierPaymentWrite(
        supplierId: 'sup-1',
        paymentDate: BusinessDate.parse('2026-02-05'),
        tenderCurrency: 'SYP',
        tenderAmount: '5000.00',
        settleCurrency: 'SYP',
        method: SupplierPaymentMethod.cash,
      );
      final SupplierPaymentWrite allocated = SupplierPaymentWrite(
        supplierId: 'sup-1',
        paymentDate: BusinessDate.parse('2026-02-05'),
        tenderCurrency: 'SYP',
        tenderAmount: '5000.00',
        settleCurrency: 'SYP',
        method: SupplierPaymentMethod.cash,
        allocations: const <SupplierPaymentAllocationInput>[
          SupplierPaymentAllocationInput(invoiceId: 'pi-1', amount: '5000.00'),
        ],
      );

      expect(anyway.toJson().containsKey('allocations'), isFalse);
      expect((allocated.toJson()['allocations']! as List<Object?>).single, <String, Object?>{
        'invoiceId': 'pi-1',
        'amount': '5000.00',
      });
    });
  });

  group('supplier payments list', () {
    testWidgets('lists the payments with their state', (tester) async {
      await pumpProcurement(
        tester,
        payments: FakePayments(),
        location: '/more/procurement/payments',
        permissions: const <String>['procurement:read', 'procurement:pay'],
      );

      expect(find.text('SP-0001'), findsOneWidget);
      expect(find.text('Confirmed'), findsOneWidget);
    });

    testWidgets('hides the record action without procurement:pay', (tester) async {
      await pumpProcurement(
        tester,
        payments: FakePayments(),
        location: '/more/procurement/payments',
        permissions: const <String>['procurement:read', 'procurement:write'],
      );

      expect(find.byKey(const Key('supplier_payment_new')), findsNothing);
    });
  });

  group('supplier payment form', () {
    testWidgets('records one payment for a double tap', (tester) async {
      final FakePayments payments = FakePayments();
      await pumpProcurement(
        tester,
        payments: payments,
        location: '/more/procurement/payments/new?supplierId=sup-1',
        permissions: const <String>['procurement:read', 'procurement:pay'],
      );

      await _pickAccount(tester);
      await tester.enterText(find.byKey(const Key('supplier_payment_amount')), '5000');
      await tester.tap(find.byKey(const Key('supplier_payment_save')));
      await tester.tap(find.byKey(const Key('supplier_payment_save')));
      await tester.pumpAndSettle();

      expect(payments.creates, 1);
      final Map<String, Object?> body = payments.lastCreate!.toJson();
      expect(body['supplierId'], 'sup-1');
      expect(body['tenderAmount'], '5000');
      expect(body['tenderCurrency'], 'SYP');
      expect(body['settleCurrency'], 'SYP');
      expect(body['method'], 'CASH');
      expect(body['accountId'], 'acc-1');
      expect(body.containsKey('allocations'), isFalse);
    });

    testWidgets('stops a payment with no amount', (tester) async {
      final FakePayments payments = FakePayments();
      await pumpProcurement(
        tester,
        payments: payments,
        location: '/more/procurement/payments/new?supplierId=sup-1',
        permissions: const <String>['procurement:read', 'procurement:pay'],
      );

      await tester.tap(find.byKey(const Key('supplier_payment_save')));
      await tester.pumpAndSettle();

      expect(payments.creates, 0);
      expect(find.text('Enter an amount above zero.'), findsOneWidget);
    });

    testWidgets('stops a zero settlement amount', (tester) async {
      final FakePayments payments = FakePayments();
      await pumpProcurement(
        tester,
        payments: payments,
        location: '/more/procurement/payments/new?supplierId=sup-1',
        permissions: const <String>['procurement:read', 'procurement:pay'],
      );

      await _pickAccount(tester);
      await tester.enterText(find.byKey(const Key('supplier_payment_amount')), '5000');
      await tester.enterText(find.byKey(const Key('supplier_payment_settle_amount')), '0.00');
      await tester.tap(find.byKey(const Key('supplier_payment_save')));
      await tester.pumpAndSettle();

      // The contract rejects a settle amount that is not positive.
      expect(payments.creates, 0);
    });

    testWidgets('shows the refusal the server sent', (tester) async {
      final FakePayments payments = FakePayments(
        createFailure: const BusinessFailure(
          'payments_allocated',
          message: 'An invoice is already being settled',
        ),
      );
      await pumpProcurement(
        tester,
        payments: payments,
        location: '/more/procurement/payments/new?supplierId=sup-1',
        permissions: const <String>['procurement:read', 'procurement:pay'],
      );

      await _pickAccount(tester);
      await tester.enterText(find.byKey(const Key('supplier_payment_amount')), '5000');
      await tester.tap(find.byKey(const Key('supplier_payment_save')));
      await tester.pumpAndSettle();

      // The contract's own catalogue supplies the sentence for the code, so the
      // raw server text never reaches the screen.
      expect(find.text('Payments are allocated to this document'), findsOneWidget);
      expect(find.text('An invoice is already being settled'), findsNothing);
    });

    testWidgets('picks the supplier when the general list opens the form', (tester) async {
      final FakePayments payments = FakePayments();
      await pumpProcurement(
        tester,
        payments: payments,
        location: '/more/procurement/payments/new',
        permissions: const <String>['procurement:read', 'procurement:pay'],
      );

      expect(find.text('Choose a supplier first.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('supplier_payment_pick_supplier')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('procurement_supplier_sup-1')));
      await tester.pumpAndSettle();

      expect(find.text('Damascus Steel'), findsOneWidget);

      await _pickAccount(tester);
      await tester.enterText(find.byKey(const Key('supplier_payment_amount')), '5000');
      await tester.tap(find.byKey(const Key('supplier_payment_save')));
      await tester.pumpAndSettle();

      expect(payments.creates, 1);
      expect(payments.lastCreate!.supplierId, 'sup-1');
    });

    testWidgets('tapping the supplier row opens the picker', (tester) async {
      await pumpProcurement(
        tester,
        payments: FakePayments(),
        location: '/more/procurement/payments/new',
        permissions: const <String>['procurement:read', 'procurement:pay'],
      );

      await tester.tap(find.byKey(const Key('supplier_payment_supplier')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('procurement_supplier_sup-1')));
      await tester.pumpAndSettle();

      expect(find.text('Damascus Steel'), findsOneWidget);
    });

    testWidgets('stops a payment without a supplier', (tester) async {
      final FakePayments payments = FakePayments();
      await pumpProcurement(
        tester,
        payments: payments,
        location: '/more/procurement/payments/new',
        permissions: const <String>['procurement:read', 'procurement:pay'],
      );

      await _pickAccount(tester);
      await tester.enterText(find.byKey(const Key('supplier_payment_amount')), '5000');
      await tester.tap(find.byKey(const Key('supplier_payment_save')));
      await tester.pumpAndSettle();

      expect(payments.creates, 0);
      expect(find.text('Choose a supplier first.'), findsWidgets);
    });

    testWidgets('sends a filled allocation while the switch is on', (tester) async {
      final FakePayments payments = FakePayments();
      await pumpProcurement(
        tester,
        payments: payments,
        purchases: _OpenInvoices(),
        location: '/more/procurement/payments/new?supplierId=sup-1',
        permissions: const <String>['procurement:read', 'procurement:pay'],
      );

      await tester.tap(find.byKey(const Key('supplier_payment_allocate')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('supplier_payment_allocate_pi-1')), '1000');
      await _pickAccount(tester);
      await tester.enterText(find.byKey(const Key('supplier_payment_amount')), '5000');
      await tester.tap(find.byKey(const Key('supplier_payment_save')));
      await tester.pumpAndSettle();

      final Map<String, Object?> body = payments.lastCreate!.toJson();
      expect(body['allocations'], <Map<String, Object?>>[
        <String, Object?>{'invoiceId': 'pi-1', 'amount': '1000'},
      ]);
    });

    testWidgets('drops an amount the allocation switch no longer covers', (tester) async {
      final FakePayments payments = FakePayments();
      await pumpProcurement(
        tester,
        payments: payments,
        purchases: _OpenInvoices(),
        location: '/more/procurement/payments/new?supplierId=sup-1',
        permissions: const <String>['procurement:read', 'procurement:pay'],
      );

      await tester.tap(find.byKey(const Key('supplier_payment_allocate')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('supplier_payment_allocate_pi-1')), '1000');
      await tester.tap(find.byKey(const Key('supplier_payment_allocate')));
      await tester.pumpAndSettle();

      await _pickAccount(tester);
      await tester.enterText(find.byKey(const Key('supplier_payment_amount')), '5000');
      await tester.tap(find.byKey(const Key('supplier_payment_save')));
      await tester.pumpAndSettle();

      expect(payments.creates, 1);
      expect(payments.lastCreate!.toJson().containsKey('allocations'), isFalse);
    });

    testWidgets('defaults the currencies to the configured base currency', (tester) async {
      final FakePayments payments = FakePayments();
      await pumpProcurement(
        tester,
        payments: payments,
        config: staffTestConfig(baseCurrency: 'USD', secondaryCurrency: 'SYP'),
        location: '/more/procurement/payments/new?supplierId=sup-1',
        permissions: const <String>['procurement:read', 'procurement:pay'],
      );

      expect(find.text('Amount handed over (USD)'), findsOneWidget);

      await _pickAccount(tester);
      await tester.enterText(find.byKey(const Key('supplier_payment_amount')), '5000');
      await tester.tap(find.byKey(const Key('supplier_payment_save')));
      await tester.pumpAndSettle();

      final Map<String, Object?> body = payments.lastCreate!.toJson();
      expect(body['tenderCurrency'], 'USD');
      expect(body['settleCurrency'], 'USD');
    });

    testWidgets('offers the accounts the account source answered', (tester) async {
      await pumpProcurement(
        tester,
        payments: FakePayments(),
        location: '/more/procurement/payments/new?supplierId=sup-1',
        permissions: const <String>['procurement:read', 'procurement:pay'],
      );

      expect(find.byKey(const Key('supplier_payment_account')), findsOneWidget);
      await tester.tap(find.byKey(const Key('supplier_payment_account')));
      await tester.pumpAndSettle();

      expect(find.text('CASH-SYP · Main cashbox (SYP)'), findsWidgets);
      expect(find.text('BANK-USD · Bank in USD (USD)'), findsOneWidget);
    });

    testWidgets('prefills the tender rate from the official rate and resets on a switch', (
      tester,
    ) async {
      final FakePayments payments = FakePayments();
      await pumpProcurement(
        tester,
        payments: payments,
        location: '/more/procurement/payments/new?supplierId=sup-1',
        permissions: const <String>['procurement:read', 'procurement:pay'],
      );
      String rateText() => tester
          .widget<EditableText>(
            find.descendant(
              of: find.byKey(const Key('supplier_payment_fx')),
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .text;

      Finder tenderCurrency(String code) => find.descendant(
        of: find.byKey(const Key('supplier_payment_tender_currency')),
        matching: find.text(code),
      );

      expect(rateText(), '1');
      await tester.tap(tenderCurrency('USD'));
      await tester.pumpAndSettle();
      expect(rateText(), '12500');
      expect(find.text('Official rate: 12500'), findsOneWidget);

      await tester.tap(tenderCurrency('SYP'));
      await tester.pumpAndSettle();
      expect(rateText(), '1');

      await tester.tap(tenderCurrency('USD'));
      await tester.pumpAndSettle();
      expect(rateText(), '12500');

      await _pickAccount(tester);
      await tester.enterText(find.byKey(const Key('supplier_payment_amount')), '100');
      await tester.tap(find.byKey(const Key('supplier_payment_save')));
      await tester.pumpAndSettle();
      final Map<String, Object?> body = payments.lastCreate!.toJson();
      expect(body['tenderCurrency'], 'USD');
      expect(body['fxRate'], '12500');
    });
  });

  group('supplier payment detail', () {
    testWidgets('voids after a typed reason and sends a key', (tester) async {
      final FakePayments payments = FakePayments();
      await pumpProcurement(
        tester,
        payments: payments,
        location: '/more/procurement/payments/pay-1',
        permissions: const <String>['procurement:read', 'procurement:pay'],
      );

      await tester.tap(find.byKey(const Key('supplier_payment_void')));
      await tester.pumpAndSettle();
      expect(payments.voidedId, isNull);

      await tester.enterText(find.byType(TextField), 'paid the wrong supplier');
      await tester.tap(find.text('Void payment').last);
      await tester.pumpAndSettle();

      expect(payments.voidedId, 'pay-1');
      expect(payments.lastVoidReason, 'paid the wrong supplier');
      expect(payments.keys.single, isNotEmpty);
    });

    testWidgets('offers no void on a voided payment', (tester) async {
      await pumpProcurement(
        tester,
        payments: FakePayments(rows: <Map<String, Object?>>[paymentBody(status: 'VOIDED')]),
        location: '/more/procurement/payments/pay-1',
        permissions: const <String>['procurement:read', 'procurement:pay'],
      );

      expect(find.byKey(const Key('supplier_payment_void')), findsNothing);
      expect(find.text('pi-1'), findsOneWidget);
    });

    testWidgets('shows the surplus the payment left', (tester) async {
      await pumpProcurement(
        tester,
        payments: FakePayments(
          rows: <Map<String, Object?>>[
            paymentBody(unallocated: '250.00', allocations: <Map<String, Object?>>[]),
          ],
        ),
        location: '/more/procurement/payments/pay-1',
        permissions: const <String>['procurement:read', 'procurement:pay'],
      );

      expect(find.text('Unallocated'), findsOneWidget);
    });
  });
}
