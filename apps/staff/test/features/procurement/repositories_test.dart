import 'dart:convert';
import 'dart:typed_data';

import 'package:bkdash_staff/features/procurement/data/purchase_invoices_repository.dart';
import 'package:bkdash_staff/features/procurement/data/supplier_payments_repository.dart';
import 'package:bkdash_staff/features/procurement/data/suppliers_repository.dart';
import 'package:bkdash_staff/features/procurement/domain/purchase_invoice.dart';
import 'package:bkdash_staff/features/procurement/domain/supplier_payment.dart';
import 'package:bkdash_staff/features/procurement/domain/supplier_statement.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every request with one fixed body, and keeps the request so the
/// route, body and header can be checked.
final class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.answer);

  final Map<String, Object?> Function(RequestOptions options) answer;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(answer(options)),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(_FakeAdapter adapter) {
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return dio;
}

Map<String, Object?> _purchaseInvoiceBody() => <String, Object?>{
  'invoiceId': 'pi-1',
  'docNo': 'PI-0001',
  'supplierInvoiceNo': null,
  'supplierId': 'sup-1',
  'status': 'CANCELLED',
  'inventoryStatus': 'NOT_REQUIRED',
  'inventoryError': null,
  'invoiceDate': '2026-02-01',
  'dueDate': null,
  'currency': 'SYP',
  'fxRate': '1',
  'subtotal': '3000.00',
  'taxAmount': '0.00',
  'total': '3000.00',
  'totalBase': '3000.00',
  'paidAmount': '0.00',
  'paymentStatus': 'UNPAID',
  'note': null,
  'version': 2,
  'lines': <Map<String, Object?>>[
    <String, Object?>{
      'lineId': 'l-1',
      'lineNo': 1,
      'itemId': 'item-1',
      'itemSku': 'SKU-1',
      'itemName': 'Steel bar',
      'unitCode': 'KG',
      'quantity': '2.000',
      'unitPrice': '1500.00',
      'discountAmount': '0.00',
      'lineTotal': '3000.00',
      'unitCostBase': '1500.00',
    },
  ],
};

Map<String, Object?> _supplierPaymentBody() => <String, Object?>{
  'paymentId': 'pay-1',
  'docNo': 'SP-0001',
  'supplierId': 'sup-1',
  'status': 'VOIDED',
  'paymentDate': '2026-02-05',
  'tenderCurrency': 'SYP',
  'tenderAmount': '5000.00',
  'fxRate': '1',
  'baseAmount': '5000.00',
  'settleCurrency': 'SYP',
  'settleAmount': '5000.00',
  'method': 'CASH',
  'accountId': 'acc-1',
  'reference': null,
  'note': null,
  'unallocated': '5000.00',
  'voidedAt': '2026-02-06T00:00:00.000Z',
  'voidedBy': 'user-1',
  'voidReason': 'paid the wrong supplier',
  'allocations': <Map<String, Object?>>[],
};

void main() {
  group('SuppliersRepository', () {
    test('statement sends only the currency the route names', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (_) => <String, Object?>{
          'supplierId': 'sup-1',
          'supplierName': 'Damascus Steel',
          'currency': 'SYP',
          'openingBalance': '1000.00',
          'entries': <Map<String, Object?>>[],
          'closingBalance': '1000.00',
        },
      );

      final SupplierStatement statement = await SuppliersRepository(_dio(adapter))
          .statement('sup-1', currency: 'SYP');

      final RequestOptions request = adapter.requests.single;
      expect(statement.openingBalance, '1000.00');
      expect(request.path, '/v1/suppliers/sup-1/statement');
      expect(request.queryParameters, <String, Object?>{'currency': 'SYP'});
    });
  });

  group('PurchaseInvoicesRepository', () {
    test('cancel sends the reason and the idempotency key', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (_) => <String, Object?>{'invoice': _purchaseInvoiceBody()},
      );

      final PurchaseInvoice invoice = await PurchaseInvoicesRepository(_dio(adapter))
          .cancel('pi-1', reason: 'supplier sent the wrong goods', idempotencyKey: 'k-1');

      final RequestOptions request = adapter.requests.single;
      expect(invoice.status, PurchaseInvoiceStatus.cancelled);
      expect(request.path, '/v1/purchase-invoices/pi-1/cancel');
      expect(request.headers['Idempotency-Key'], 'k-1');
      expect((request.data as Map<String, Object?>)['reason'], 'supplier sent the wrong goods');
    });

    test('cancel without a reason sends no reason field', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (_) => <String, Object?>{'invoice': _purchaseInvoiceBody()},
      );

      await PurchaseInvoicesRepository(_dio(adapter)).cancel('pi-1', idempotencyKey: 'k-2');

      final RequestOptions request = adapter.requests.single;
      expect((request.data as Map<String, Object?>).containsKey('reason'), isFalse);
    });
  });

  group('SupplierPaymentsRepository', () {
    test('void sends the reason and the idempotency key', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (_) => <String, Object?>{'payment': _supplierPaymentBody()},
      );

      final SupplierPayment payment = await SupplierPaymentsRepository(_dio(adapter))
          .voidPayment('pay-1', reason: 'paid the wrong supplier', idempotencyKey: 'k-1');

      final RequestOptions request = adapter.requests.single;
      expect(payment.isVoided, isTrue);
      expect(request.path, '/v1/supplier-payments/pay-1/void');
      expect(request.headers['Idempotency-Key'], 'k-1');
      expect((request.data as Map<String, Object?>)['reason'], 'paid the wrong supplier');
    });

    test('void without a reason sends no reason field', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (_) => <String, Object?>{'payment': _supplierPaymentBody()},
      );

      await SupplierPaymentsRepository(_dio(adapter)).voidPayment('pay-1', idempotencyKey: 'k-2');

      final RequestOptions request = adapter.requests.single;
      expect((request.data as Map<String, Object?>).containsKey('reason'), isFalse);
    });
  });
}
