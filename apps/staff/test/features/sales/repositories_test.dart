import 'dart:convert';
import 'dart:typed_data';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_staff/features/sales/data/catalogue_repository.dart';
import 'package:bkdash_staff/features/sales/data/customers_repository.dart';
import 'package:bkdash_staff/features/sales/data/invoices_repository.dart';
import 'package:bkdash_staff/features/sales/data/orders_repository.dart';
import 'package:bkdash_staff/features/sales/data/price_lists_repository.dart';
import 'package:bkdash_staff/features/sales/domain/catalogue_item.dart';
import 'package:bkdash_staff/features/sales/domain/customer.dart';
import 'package:bkdash_staff/features/sales/domain/invoice.dart';
import 'package:bkdash_staff/features/sales/domain/price_list.dart';
import 'package:bkdash_staff/features/sales/domain/sales_order.dart';
import 'package:bkdash_staff/features/sales/domain/statement.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every request with one fixed body, and keeps the request for the
/// route, query and header checks.
final class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.answer);

  Object? Function(RequestOptions options) answer;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final Object? body = answer(options);
    if (body is ResponseBody) return body;
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// A Dio with the real [IdempotencyInterceptor], so a write that only sets the
/// header fails before it reaches the adapter.
Dio _dio(_FakeAdapter adapter) {
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.interceptors.add(IdempotencyInterceptor());
  dio.httpClientAdapter = adapter;
  return dio;
}

/// The key reaches the interceptor on `Options.extra` and the wire on the
/// contract header.
void _expectKey(RequestOptions request, String key) {
  expect(request.headers[Idempotency.header], key);
  expect(request.extra[Idempotency.extraKey], key);
}

Map<String, Object?> _customerBody({String id = 'c-1', String status = 'ACTIVE'}) =>
    <String, Object?>{
      'customerId': id,
      'code': 'C-1',
      'type': 'WHOLESALE',
      'status': status,
      'name': 'ACME Trading',
      'contactName': null,
      'phone': null,
      'email': null,
      'address': null,
      'city': null,
      'userId': null,
      'priceListId': null,
      'creditLimitBase': null,
      'paymentTermsDays': null,
      'taxNumber': null,
      'mergedIntoId': null,
      'notes': null,
    };

Map<String, Object?> _orderBody() => <String, Object?>{
  'orderId': 'o-1',
  'orderNo': 'SO-1',
  'customerId': 'c-1',
  'status': 'REQUESTED',
  'source': 'CUSTOMER_APP',
  'reservationStatus': 'PENDING',
  'currency': 'SYP',
  'fxRate': '1',
  'orderDate': '2026-01-02',
  'requestedDeliveryDate': null,
  'deliveryMethod': 'PICKUP',
  'deliveryAddress': null,
  'deliveryContactName': null,
  'deliveryContactPhone': null,
  'deliveryFee': '0',
  'subtotal': '72000',
  'discountAmount': '0',
  'taxAmount': '0',
  'total': '72000',
  'totalBase': '72000',
  'customerNote': null,
  'internalNote': null,
  'rejectReason': null,
  'version': 1,
  'lines': <Object?>[
    <String, Object?>{
      'lineId': 'l-1',
      'lineNo': 1,
      'itemId': 'i-1',
      'itemSku': 'CEM-1',
      'itemName': 'Cement',
      'unitCode': 'bag',
      'quantity': '12',
      'unitPrice': '6000',
      'discountAmount': '0',
      'lineTotal': '72000',
      'invoicedQty': '0',
    },
  ],
};

Map<String, Object?> _invoiceBody() => <String, Object?>{
  'invoiceId': 'inv-1',
  'invoiceNo': 'INV-1',
  'orderId': null,
  'customerId': 'c-1',
  'customerName': 'ACME Trading',
  'customerPhone': null,
  'status': 'DRAFT',
  'paymentStatus': 'UNPAID',
  'deliveryStatus': 'NOT_REQUIRED',
  'stockError': null,
  'currency': 'SYP',
  'fxRate': '1',
  'invoiceDate': '2026-01-02',
  'dueDate': null,
  'deliveryMethod': 'PICKUP',
  'deliveryAddress': null,
  'deliveryFee': '0',
  'deliveredAt': null,
  'subtotal': '72000',
  'discountAmount': '0',
  'taxAmount': '0',
  'total': '72000',
  'totalBase': '72000',
  'cogsBase': null,
  'paidAmount': '0',
  'note': null,
  'version': 1,
  'lines': <Object?>[
    <String, Object?>{
      'lineId': 'l-1',
      'orderLineId': null,
      'lineNo': 1,
      'itemId': 'i-1',
      'itemSku': 'CEM-1',
      'itemName': 'Cement',
      'unitCode': 'bag',
      'quantity': '12',
      'unitPrice': '6000',
      'discountAmount': '0',
      'lineTotal': '72000',
      'unitCostBase': null,
      'returnedQty': '0',
    },
  ],
};

Map<String, Object?> _priceListBody() => <String, Object?>{
  'priceListId': 'pl-1',
  'code': 'WHOLESALE',
  'name': 'Wholesale',
  'isDefault': true,
  'isActive': true,
};

Map<String, Object?> _tierBody() => <String, Object?>{
  'itemId': 'i-1',
  'itemSku': 'CEM-1',
  'itemName': 'Cement',
  'currency': 'SYP',
  'minQty': '1',
  'unitPrice': '1250.500000',
  'updatedAt': '2026-01-01T00:00:00.000Z',
};

Map<String, Object?> _priceListDetail() => <String, Object?>{
  ..._priceListBody(),
  'items': <Object?>[_tierBody()],
};

void main() {
  group('CustomersRepository', () {
    test('list sends the filters and omits the empty search', () async {
      final adapter = _FakeAdapter(
        (_) => <String, Object?>{
          'customers': <Object?>[_customerBody()],
          'total': 1,
          'limit': 20,
          'offset': 0,
        },
      );
      final CustomersRepository repository = CustomersRepository(_dio(adapter));

      final CustomerPage page = await repository.list(search: '  ', status: CustomerStatus.active);

      expect(page.customers.single.name, 'ACME Trading');
      expect(adapter.requests.single.path, '/v1/customers');
      expect(adapter.requests.single.queryParameters.containsKey('search'), isFalse);
      expect(adapter.requests.single.queryParameters['status'], 'ACTIVE');
    });

    test('get reads the customer envelope', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'customer': _customerBody()});

      final Customer customer = await CustomersRepository(_dio(adapter)).get('c-1');

      expect(customer.customerId, 'c-1');
      expect(adapter.requests.single.path, '/v1/customers/c-1');
    });

    test('create posts the write with its idempotency key', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'customer': _customerBody()});

      await CustomersRepository(_dio(adapter)).create(
        const CustomerWrite(code: 'C-2', type: CustomerType.retail, name: 'New'),
        idempotencyKey: 'key-0001',
      );

      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'POST');
      _expectKey(request, 'key-0001');
      expect((request.data as Map<String, Object?>)['code'], 'C-2');
      expect((request.data as Map<String, Object?>).containsKey('notes'), isFalse);
    });

    test('update patches and keeps null fields', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'customer': _customerBody()});

      await CustomersRepository(_dio(adapter)).update(
        'c-1',
        const CustomerWrite(code: 'C-1', type: CustomerType.wholesale, name: 'Renamed'),
        idempotencyKey: 'key-0002',
      );

      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'PATCH');
      expect(request.path, '/v1/customers/c-1');
      expect((request.data as Map<String, Object?>).containsKey('phone'), isTrue);
      _expectKey(request, 'key-0002');
    });

    test('approve posts the type, the locale and the price list', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'customer': _customerBody()});

      await CustomersRepository(_dio(adapter)).approve(
        'c-1',
        type: CustomerType.wholesale,
        priceListId: 'pl-1',
        idempotencyKey: 'key-0003',
      );

      final Map<String, Object?> body = adapter.requests.single.data as Map<String, Object?>;
      expect(adapter.requests.single.path, '/v1/customers/c-1/approve');
      _expectKey(adapter.requests.single, 'key-0003');
      expect(body['type'], 'WHOLESALE');
      expect(body['priceListId'], 'pl-1');
      expect(body['locale'], 'ar');
    });

    test('merge answers both customers', () async {
      final adapter = _FakeAdapter(
        (_) => <String, Object?>{
          'customer': _customerBody(id: 'c-2'),
          'merged': _customerBody(status: 'MERGED'),
        },
      );

      final CustomerMergeResult result = await CustomersRepository(_dio(adapter))
          .merge('c-1', intoCustomerId: 'c-2', idempotencyKey: 'key-0004');

      expect(result.customer.customerId, 'c-2');
      expect(result.merged.status, CustomerStatus.merged);
      expect(adapter.requests.single.path, '/v1/customers/c-1/merge');
      _expectKey(adapter.requests.single, 'key-0004');
    });

    test('openingBalance posts one entry and reads it back', () async {
      final adapter = _FakeAdapter(
        (_) => <String, Object?>{
          'entry': <String, Object?>{
            'entryId': 'e-1',
            'entryType': 'OPENING_BALANCE',
            'amount': '100',
            'fxRate': '1',
            'baseAmount': '100',
            'sourceType': 'MANUAL',
            'sourceId': null,
            'reversalOfId': null,
            'businessDate': '2026-01-02',
            'occurredAt': '2026-01-02T00:00:00.000Z',
            'note': null,
          },
        },
      );

      final StatementEntry entry = await CustomersRepository(_dio(adapter)).openingBalance(
        'c-1',
        OpeningBalanceWrite(currency: 'SYP', amount: '100', businessDate: BusinessDate(2026, 1, 2)),
        idempotencyKey: 'key-0005',
      );

      expect(entry.amount, '100');
      expect(adapter.requests.single.path, '/v1/customers/c-1/opening-balance');
      _expectKey(adapter.requests.single, 'key-0005');
    });

    test('statement sends the currency, window and format', () async {
      final adapter = _FakeAdapter(
        (_) => <String, Object?>{
          'customerId': 'c-1',
          'customerName': 'ACME Trading',
          'currency': 'USD',
          'openingBalance': '0',
          'entries': <Object?>[],
          'closingBalance': '0',
        },
      );

      final CustomerStatement statement = await CustomersRepository(_dio(adapter)).statement(
        'c-1',
        currency: 'USD',
        from: '2026-01-01',
        to: '2026-01-31',
        format: StatementFormat.csv,
      );

      expect(statement.currency, 'USD');
      expect(adapter.requests.single.queryParameters['format'], 'CSV');
      expect(adapter.requests.single.queryParameters['from'], '2026-01-01');
    });

    test('a body that is not an object fails instead of a blank screen', () async {
      final adapter = _FakeAdapter((_) => <Object?>[]);

      expect(CustomersRepository(_dio(adapter)).list, throwsA(isA<FormatException>()));
    });

    test('a customer answer with no customer fails', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{});

      expect(CustomersRepository(_dio(adapter)).get('c-1'), throwsA(isA<FormatException>()));
    });
  });

  group('OrdersRepository', () {
    test('list sends the filters', () async {
      final adapter = _FakeAdapter(
        (_) => <String, Object?>{
          'orders': <Object?>[_orderBody()],
          'total': 1,
          'limit': 20,
          'offset': 0,
        },
      );

      final OrderPage page = await OrdersRepository(_dio(adapter))
          .list(status: OrderStatus.requested, source: OrderSource.customerApp, customerId: 'c-1');

      expect(page.orders.single.orderNo, 'SO-1');
      expect(adapter.requests.single.queryParameters['status'], 'REQUESTED');
      expect(adapter.requests.single.queryParameters['source'], 'CUSTOMER_APP');
      expect(adapter.requests.single.queryParameters['customerId'], 'c-1');
    });

    test('get reads the order envelope', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'order': _orderBody()});

      final SalesOrder order = await OrdersRepository(_dio(adapter)).get('o-1');

      expect(order.orderId, 'o-1');
      expect(adapter.requests.single.path, '/v1/orders/o-1');
    });

    test('create posts the draft with its key', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'order': _orderBody()});

      await OrdersRepository(_dio(adapter)).create(
        SalesDocumentDraft(
          customerId: 'c-1',
          currency: 'SYP',
          deliveryMethod: DeliveryMethod.pickup,
          lines: <OrderLineInput>[OrderLineInput(itemId: 'i-1', quantity: Quantity.parse('12'))],
        ),
        idempotencyKey: 'key-0001',
      );

      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'POST');
      _expectKey(request, 'key-0001');
      expect((request.data as Map<String, Object?>)['customerId'], 'c-1');
    });

    test('confirm, reject and cancel post their own routes', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'order': _orderBody()});
      final OrdersRepository repository = OrdersRepository(_dio(adapter));

      await repository.confirm('o-1', idempotencyKey: 'k-000001');
      await repository.reject('o-1', reason: 'no stock', idempotencyKey: 'k-000002');
      await repository.cancel('o-1', reason: 'changed', idempotencyKey: 'k-000003');

      expect(adapter.requests.map((r) => r.path).toList(), <String>[
        '/v1/orders/o-1/confirm',
        '/v1/orders/o-1/reject',
        '/v1/orders/o-1/cancel',
      ]);
      _expectKey(adapter.requests[0], 'k-000001');
      _expectKey(adapter.requests[1], 'k-000002');
      _expectKey(adapter.requests[2], 'k-000003');
      expect((adapter.requests[1].data as Map<String, Object?>)['reason'], 'no stock');
      expect((adapter.requests[2].data as Map<String, Object?>)['reason'], 'changed');
    });

    test('a body without an order fails', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{});

      expect(OrdersRepository(_dio(adapter)).get('o-1'), throwsA(isA<FormatException>()));
    });
  });

  group('InvoicesRepository', () {
    test('list sends the filters', () async {
      final adapter = _FakeAdapter(
        (_) => <String, Object?>{
          'invoices': <Object?>[_invoiceBody()],
          'total': 1,
          'limit': 20,
          'offset': 0,
        },
      );

      final InvoicePage page = await InvoicesRepository(_dio(adapter)).list(
        status: InvoiceStatus.draft,
        paymentStatus: InvoicePaymentStatus.unpaid,
        orderId: 'o-1',
      );

      expect(page.invoices.single.invoiceNo, 'INV-1');
      expect(adapter.requests.single.queryParameters['status'], 'DRAFT');
      expect(adapter.requests.single.queryParameters['paymentStatus'], 'UNPAID');
      expect(adapter.requests.single.queryParameters['orderId'], 'o-1');
    });

    test('get reads the invoice envelope', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'invoice': _invoiceBody()});

      final Invoice invoice = await InvoicesRepository(_dio(adapter)).get('inv-1');

      expect(invoice.invoiceId, 'inv-1');
      expect(adapter.requests.single.path, '/v1/invoices/inv-1');
    });

    test('create posts the draft with its key', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'invoice': _invoiceBody()});

      await InvoicesRepository(_dio(adapter)).create(
        InvoiceDraft(
          currency: 'SYP',
          deliveryMethod: DeliveryMethod.pickup,
          lines: <InvoiceLineInput>[
            InvoiceLineInput(itemId: 'i-1', quantity: Quantity.parse('12')),
          ],
        ),
        idempotencyKey: 'key-0001',
      );

      final RequestOptions request = adapter.requests.single;
      _expectKey(request, 'key-0001');
      expect((request.data as Map<String, Object?>)['currency'], 'SYP');
      expect(request.data as Map<String, Object?>, contains('lines'));
    });

    test('a draft from an order sends the order without lines', () {
      final InvoiceDraft draft = InvoiceDraft(
        orderId: 'o-1',
        currency: 'SYP',
        deliveryMethod: DeliveryMethod.pickup,
        lines: <InvoiceLineInput>[InvoiceLineInput(itemId: 'i-1', quantity: Quantity.parse('12'))],
      );

      final Map<String, Object?> body = draft.toJson();
      expect(body['orderId'], 'o-1');
      expect(body.containsKey('lines'), isFalse);
    });

    test('confirm sends the override and the version, cancel sends the reason', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'invoice': _invoiceBody()});
      final InvoicesRepository repository = InvoicesRepository(_dio(adapter));

      await repository.confirm(
        'inv-1',
        overrideCredit: true,
        expectedVersion: 3,
        idempotencyKey: 'k-000001',
      );
      await repository.cancel('inv-1', reason: 'wrong', idempotencyKey: 'k-000002');

      final Map<String, Object?> confirmBody = adapter.requests[0].data as Map<String, Object?>;
      expect(adapter.requests[0].path, '/v1/invoices/inv-1/confirm');
      _expectKey(adapter.requests[0], 'k-000001');
      _expectKey(adapter.requests[1], 'k-000002');
      expect(confirmBody['overrideCredit'], isTrue);
      expect(confirmBody['expectedVersion'], 3);
      expect((adapter.requests[1].data as Map<String, Object?>)['reason'], 'wrong');
    });

    test('a body without an invoice fails', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{});

      expect(InvoicesRepository(_dio(adapter)).get('inv-1'), throwsA(isA<FormatException>()));
    });
  });

  group('PriceListsRepository', () {
    test('list sends the search and the inactive flag', () async {
      final adapter = _FakeAdapter(
        (_) => <String, Object?>{
          'priceLists': <Object?>[_priceListBody()],
          'total': 1,
          'limit': 20,
          'offset': 0,
        },
      );

      final PriceListPage page = await PriceListsRepository(_dio(adapter))
          .list(search: 'whole', includeInactive: true);

      expect(page.priceLists.single.code, 'WHOLESALE');
      expect(adapter.requests.single.queryParameters['search'], 'whole');
      expect(adapter.requests.single.queryParameters['includeInactive'], 'true');
    });

    test('get reads the detail with its tiers', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'priceList': _priceListDetail()});

      final PriceListDetail detail = await PriceListsRepository(_dio(adapter)).get('pl-1');

      expect(detail.items.single.itemSku, 'CEM-1');
      expect(adapter.requests.single.path, '/v1/price-lists/pl-1');
    });

    test('create posts the header', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'priceList': _priceListDetail()});

      await PriceListsRepository(_dio(adapter))
          .create(code: 'RETAIL', name: 'Retail', isDefault: true, idempotencyKey: 'key-0001');

      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'POST');
      _expectKey(request, 'key-0001');
      expect((request.data as Map<String, Object?>)['code'], 'RETAIL');
      expect((request.data as Map<String, Object?>)['isDefault'], true);
    });

    test('update patches only the fields it received', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'priceList': _priceListDetail()});

      await PriceListsRepository(_dio(adapter))
          .update('pl-1', name: 'Renamed', idempotencyKey: 'key-0002');

      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'PATCH');
      _expectKey(request, 'key-0002');
      expect((request.data as Map<String, Object?>).containsKey('code'), isFalse);
      expect((request.data as Map<String, Object?>)['name'], 'Renamed');
    });

    test('upsertItems posts each tier', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'priceList': _priceListDetail()});

      await PriceListsRepository(_dio(adapter)).upsertItems('pl-1', <PriceListItemInput>[
        PriceListItemInput(
          itemId: 'i-1',
          currency: 'SYP',
          minQty: Quantity.parse('1'),
          unitPrice: UnitPrice.parse('1250.5', 'SYP'),
        ),
      ], idempotencyKey: 'key-0003');

      final RequestOptions request = adapter.requests.single;
      expect(request.path, '/v1/price-lists/pl-1/items');
      _expectKey(request, 'key-0003');
      expect((request.data as Map<String, Object?>)['items'], isA<List<Object?>>());
    });

    test('removeItem sends the tier identity as the query', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'priceList': _priceListDetail()});

      await PriceListsRepository(
        _dio(adapter),
      ).removeItem('pl-1', itemId: 'i-1', currency: 'SYP', minQty: '1', idempotencyKey: 'key-0004');

      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'DELETE');
      _expectKey(request, 'key-0004');
      expect(request.path, '/v1/price-lists/pl-1/items/i-1');
      expect(request.queryParameters['currency'], 'SYP');
      expect(request.queryParameters['minQty'], '1');
    });

    test('a body without a price list fails', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{});

      expect(PriceListsRepository(_dio(adapter)).get('pl-1'), throwsA(isA<FormatException>()));
    });
  });

  group('CatalogueRepository', () {
    test('list sends the search and the archive flag', () async {
      final adapter = _FakeAdapter(
        (_) => <String, Object?>{
          'items': <Object?>[
            <String, Object?>{
              'itemId': 'i-1',
              'sku': 'CEM-1',
              'name': 'Cement',
              'unitCode': 'bag',
              'isActive': true,
            },
          ],
          'total': 1,
          'limit': 50,
          'offset': 0,
        },
      );

      final CataloguePage page = await CatalogueRepository(_dio(adapter)).list(search: 'cem');

      expect(page.items.single.sku, 'CEM-1');
      expect(adapter.requests.single.path, '/v1/items');
      expect(adapter.requests.single.queryParameters['search'], 'cem');
      expect(adapter.requests.single.queryParameters['includeArchived'], 'false');
    });

    test('a body that is not an object fails', () async {
      final adapter = _FakeAdapter((_) => <Object?>[]);

      expect(CatalogueRepository(_dio(adapter)).list, throwsA(isA<FormatException>()));
    });
  });
}
