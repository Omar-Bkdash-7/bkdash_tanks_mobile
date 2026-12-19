import 'dart:convert';
import 'dart:typed_data';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/features/sales/application/customers_controller.dart';
import 'package:bkdash_staff/features/sales/application/invoices_controller.dart';
import 'package:bkdash_staff/features/sales/application/official_rates.dart';
import 'package:bkdash_staff/features/sales/application/payments_controller.dart';
import 'package:bkdash_staff/features/sales/data/customers_repository.dart';
import 'package:bkdash_staff/features/sales/data/exchange_rates_repository.dart';
import 'package:bkdash_staff/features/sales/data/invoices_repository.dart';
import 'package:bkdash_staff/features/sales/data/payments_repository.dart';
import 'package:bkdash_staff/features/sales/domain/cash_sale.dart';
import 'package:bkdash_staff/features/sales/domain/customer.dart';
import 'package:bkdash_staff/features/sales/domain/invoice.dart';
import 'package:bkdash_staff/features/sales/domain/official_rates.dart';
import 'package:bkdash_staff/features/sales/domain/payment.dart';
import 'package:bkdash_staff/features/sales/domain/statement.dart';
import 'package:bkdash_staff/features/sales/presentation/payment_detail_screen.dart';
import 'package:bkdash_staff/features/sales/presentation/payment_form_screen.dart';
import 'package:bkdash_staff/features/sales/presentation/payments_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/staff_harness.dart';

Map<String, Object?> paymentBody({
  String id = 'pay-1',
  String status = 'CONFIRMED',
  String unallocated = '0',
  List<Object?>? allocations,
}) => <String, Object?>{
  'paymentId': id,
  'receiptNo': 'RCP-1',
  'customerId': 'c-1',
  'status': status,
  'paymentDate': '2026-01-02',
  'tenderCurrency': 'SYP',
  'tenderAmount': '7500000',
  'fxRate': '1',
  'baseAmount': '7500000',
  'settleCurrency': 'SYP',
  'settleAmount': '7500000',
  'method': 'CASH',
  'accountId': null,
  'reference': null,
  'note': null,
  'receivedBy': 'staff-user-1',
  'unallocated': unallocated,
  'voidedAt': null,
  'voidedBy': null,
  'voidReason': null,
  'allocations':
      allocations ??
      <Object?>[
        <String, Object?>{
          'allocationId': 'a-1',
          'invoiceId': 'inv-1',
          'invoiceNo': 'INV-1',
          'amount': '7500000',
        },
      ],
};

Map<String, Object?> invoiceBody() => <String, Object?>{
  'invoiceId': 'inv-1',
  'invoiceNo': 'INV-1',
  'orderId': null,
  'customerId': 'c-1',
  'customerName': 'ACME Trading',
  'customerPhone': null,
  'status': 'CONFIRMED',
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

Map<String, Object?> customerBody() => <String, Object?>{
  'customerId': 'c-1',
  'code': 'C-1',
  'type': 'WHOLESALE',
  'status': 'ACTIVE',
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

/// Answers every request with one fixed body and keeps the request.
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

final class _FakePayments implements PaymentsSource {
  PaymentResult? nextResult;
  AppFailure? createFailure;
  AppFailure? voidFailure;
  AppFailure? listFailure;
  AppFailure? listMoreFailure;
  int listTotal = 1;
  int listCalls = 0;
  PaymentDraft? lastDraft;
  CashSaleDraft? lastCashSale;
  String? lastVoidReason;
  final List<String> keys = <String>[];

  @override
  Future<PaymentPage> list({int limit = 20, int offset = 0}) async {
    listCalls++;
    final AppFailure? failure = offset == 0 ? listFailure : listMoreFailure;
    if (failure != null) throw failure;
    return PaymentPage.fromJson(<String, Object?>{
      'payments': <Object?>[
        if (offset == 0) paymentBody(),
        if (offset > 0) paymentBody(id: 'pay-2'),
      ],
      'total': listTotal,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<Payment> get(String paymentId) async => Payment.fromJson(paymentBody());

  @override
  Future<PaymentResult> create(PaymentDraft draft, {required String idempotencyKey}) async {
    lastDraft = draft;
    keys.add(idempotencyKey);
    final AppFailure? failure = createFailure;
    if (failure != null) throw failure;
    return nextResult ?? PaymentResult(payment: Payment.fromJson(paymentBody()));
  }

  @override
  Future<PaymentResult> voidPayment(
    String paymentId, {
    String? reason,
    required String idempotencyKey,
  }) async {
    lastVoidReason = reason;
    keys.add(idempotencyKey);
    final AppFailure? failure = voidFailure;
    if (failure != null) throw failure;
    return PaymentResult(
      payment: Payment.fromJson(<String, Object?>{
        ...paymentBody(status: 'VOIDED'),
        'voidReason': reason,
      }),
    );
  }

  @override
  Future<CashSaleResult> cashSale(CashSaleDraft draft, {required String idempotencyKey}) async {
    lastCashSale = draft;
    keys.add(idempotencyKey);
    return CashSaleResult(
      invoice: Invoice.fromJson(invoiceBody()),
      payment: Payment.fromJson(paymentBody()),
    );
  }
}

final class _FakeCustomers implements CustomersSource {
  @override
  Future<CustomerPage> list({
    String? search,
    CustomerStatus? status,
    CustomerType? type,
    String? priceListId,
    bool includeMerged = false,
    int limit = 20,
    int offset = 0,
  }) async {
    return CustomerPage.fromJson(<String, Object?>{
      'customers': <Object?>[customerBody()],
      'total': 1,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<Customer> get(String customerId) async => Customer.fromJson(customerBody());

  @override
  Future<Customer> create(CustomerWrite write, {required String idempotencyKey}) =>
      throw UnimplementedError();

  @override
  Future<Customer> update(
    String customerId,
    CustomerWrite write, {
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<Customer> approve(
    String customerId, {
    required CustomerType type,
    String? priceListId,
    String locale = 'ar',
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<CustomerMergeResult> merge(
    String customerId, {
    required String intoCustomerId,
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<StatementEntry> openingBalance(
    String customerId,
    OpeningBalanceWrite write, {
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<CustomerStatement> statement(
    String customerId, {
    required String currency,
    String? from,
    String? to,
    StatementFormat format = StatementFormat.json,
  }) => throw UnimplementedError();
}

final class _FakeInvoices implements InvoicesSource {
  @override
  Future<InvoicePage> list({
    String? search,
    InvoiceStatus? status,
    InvoicePaymentStatus? paymentStatus,
    String? customerId,
    String? orderId,
    int limit = 20,
    int offset = 0,
  }) async {
    return InvoicePage.fromJson(<String, Object?>{
      'invoices': <Object?>[invoiceBody()],
      'total': 1,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<Invoice> get(String invoiceId) async => Invoice.fromJson(invoiceBody());

  @override
  Future<Invoice> create(InvoiceDraft draft, {required String idempotencyKey}) =>
      throw UnimplementedError();

  @override
  Future<Invoice> confirm(
    String invoiceId, {
    bool overrideCredit = false,
    int? expectedVersion,
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<Invoice> cancel(
    String invoiceId, {
    String? reason,
    int? expectedVersion,
    required String idempotencyKey,
  }) => throw UnimplementedError();
}

final class _FakeRates implements ExchangeRatesSource {
  const _FakeRates();

  @override
  Future<OfficialRates> current() async => OfficialRates.fromJson(<String, Object?>{
    'baseCurrency': 'SYP',
    'rates': <Object?>[
      <String, Object?>{'currency': 'USD', 'rate': '12500', 'effectiveAt': '2026-01-01T00:00:00Z'},
    ],
  });
}

Future<void> _pump(
  WidgetTester tester,
  _FakePayments source, {
  String initialLocation = '/sales/payments/new',
  List<String> permissions = const <String>['sales:read', 'sales:pay', 'sales:write'],
}) async {
  final AuthModule module = staffAuthModule(session: staffSession(permissions: permissions));
  addTearDown(module.dispose);
  await module.controller.restore();

  final GoRouter router = GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: '/sales/payments',
        builder: (context, state) => const SizedBox.shrink(),
        routes: <RouteBase>[
          GoRoute(path: 'new', builder: (context, state) => const PaymentFormScreen()),
          GoRoute(
            path: ':paymentId',
            builder: (context, state) =>
                PaymentDetailScreen(paymentId: state.pathParameters['paymentId']!),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        authModuleProvider.overrideWithValue(module),
        paymentsRepositoryProvider.overrideWithValue(source),
        customersRepositoryProvider.overrideWithValue(_FakeCustomers()),
        invoicesRepositoryProvider.overrideWithValue(_FakeInvoices()),
        exchangeRatesRepositoryProvider.overrideWithValue(const _FakeRates()),
        systemConfigProvider.overrideWith((ref) async => staffTestConfig()),
      ],
      child: MaterialApp.router(
        theme: BkdTheme.light(brand: BkdBrand.staff),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpList(
  WidgetTester tester,
  _FakePayments source, {
  String initialLocation = '/sales/payments',
  List<String> permissions = const <String>['sales:read', 'sales:pay'],
}) async {
  final AuthModule module = staffAuthModule(session: staffSession(permissions: permissions));
  addTearDown(module.dispose);
  await module.controller.restore();

  final GoRouter router = GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: '/sales/payments',
        builder: (context, state) => const PaymentsScreen(),
        routes: <RouteBase>[
          GoRoute(
            path: 'new',
            builder: (context, state) => const Scaffold(body: Text('new payment')),
          ),
          GoRoute(
            path: ':paymentId',
            builder: (context, state) =>
                Scaffold(body: Text('payment ${state.pathParameters['paymentId']}')),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        authModuleProvider.overrideWithValue(module),
        paymentsRepositoryProvider.overrideWithValue(source),
        systemConfigProvider.overrideWith((ref) async => staffTestConfig()),
      ],
      child: MaterialApp.router(
        theme: BkdTheme.light(brand: BkdBrand.staff),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _selectCustomer(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('payment_customer_search')), 'ACME');
  await tester.tap(find.text('Search'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('payment_customer_c-1')));
  await tester.pumpAndSettle();
}

/// The form is a long list; a field below the fold is not built yet.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.dragUntilVisible(finder, find.byType(ListView), const Offset(0, -300));
  await tester.pumpAndSettle();
}

void main() {
  group('Payment', () {
    test('reads the contract row with its allocations', () {
      final Payment payment = Payment.fromJson(paymentBody());

      expect(payment.receiptNo, 'RCP-1');
      expect(payment.status, PaymentStatus.confirmed);
      expect(payment.method, PaymentMethod.cash);
      expect(payment.allocations.single.invoiceNo, 'INV-1');
      expect(payment.isVoided, isFalse);
    });

    test('reproduces the backend two-currency example', () {
      // `PAYMENT_EXAMPLE` in the gateway's payments controller: 100 USD at
      // 15,000 settles 1,500,000 SYP, with no allocations so the server
      // chooses them.
      const PaymentDraft draft = PaymentDraft(
        customerId: '018f0000-0000-7cc2-9d3e-0000000000c1',
        tenderCurrency: 'USD',
        tenderAmount: '100',
        fxRate: '15000',
        settleCurrency: 'SYP',
        settleAmount: '1500000',
        method: PaymentMethod.cash,
      );

      expect(draft.toJson(), <String, Object?>{
        'customerId': '018f0000-0000-7cc2-9d3e-0000000000c1',
        'tenderCurrency': 'USD',
        'tenderAmount': '100',
        'fxRate': '15000',
        'settleCurrency': 'SYP',
        'settleAmount': '1500000',
        'method': 'CASH',
      });
    });

    test('an unknown status or method fails loudly', () {
      expect(() => Payment.fromJson(paymentBody(status: 'PAID')), throwsFormatException);
      expect(
        () => Payment.fromJson(<String, Object?>{...paymentBody(), 'method': 'CARD'}),
        throwsFormatException,
      );
    });
  });

  group('PaymentsRepository', () {
    test('an automatic allocation sends no allocations and keeps the key', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'payment': paymentBody()});
      final PaymentsRepository repository = PaymentsRepository(_dio(adapter));

      await repository.create(
        const PaymentDraft(
          customerId: 'c-1',
          tenderCurrency: 'SYP',
          tenderAmount: '7500000',
          settleCurrency: 'SYP',
          method: PaymentMethod.cash,
        ),
        idempotencyKey: 'key-0001',
      );

      final RequestOptions request = adapter.requests.single;
      expect(request.path, '/v1/payments');
      _expectKey(request, 'key-0001');
      expect((request.data as Map<String, Object?>).containsKey('allocations'), isFalse);
    });

    test('a manual allocation sends each invoice and amount', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'payment': paymentBody()});

      await PaymentsRepository(_dio(adapter)).create(
        const PaymentDraft(
          customerId: 'c-1',
          tenderCurrency: 'SYP',
          tenderAmount: '7500000',
          settleCurrency: 'SYP',
          method: PaymentMethod.cash,
          allocations: <AllocationInput>[AllocationInput(invoiceId: 'inv-1', amount: '72000')],
        ),
        idempotencyKey: 'key-0002',
      );

      _expectKey(adapter.requests.single, 'key-0002');
      final List<Object?> rows =
          (adapter.requests.single.data as Map<String, Object?>)['allocations']! as List<Object?>;
      expect(rows, hasLength(1));
      expect((rows.single! as Map<String, Object?>)['invoiceId'], 'inv-1');
    });

    test('the answer carries the server rate warning', () async {
      final adapter = _FakeAdapter(
        (_) => ResponseBody.fromString(
          jsonEncode(<String, Object?>{'payment': paymentBody()}),
          201,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            'x-rate-deviation-warning': <String>[
              'USD 16000 vs official 14500 (10.34% off, limit 5%)',
            ],
          },
        ),
      );

      final PaymentResult result = await PaymentsRepository(_dio(adapter)).create(
        const PaymentDraft(
          customerId: 'c-1',
          tenderCurrency: 'SYP',
          tenderAmount: '7500000',
          settleCurrency: 'SYP',
          method: PaymentMethod.cash,
        ),
        idempotencyKey: 'key-0003',
      );

      expect(result.deviationWarning, contains('10.34%'));
      _expectKey(adapter.requests.single, 'key-0003');
    });

    test('void posts the reason with its key', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'payment': paymentBody()});

      await PaymentsRepository(_dio(adapter))
          .voidPayment('pay-1', reason: 'wrong customer', idempotencyKey: 'key-0004');

      final RequestOptions request = adapter.requests.single;
      expect(request.path, '/v1/payments/pay-1/void');
      expect((request.data as Map<String, Object?>)['reason'], 'wrong customer');
      _expectKey(request, 'key-0004');
    });

    test('a cash sale reads the invoice and the payment', () async {
      final adapter = _FakeAdapter(
        (_) => <String, Object?>{'invoice': invoiceBody(), 'payment': paymentBody()},
      );

      final CashSaleResult result = await PaymentsRepository(_dio(adapter)).cashSale(
        const CashSaleDraft(
          customerId: 'c-1',
          currency: 'SYP',
          tenderCurrency: 'SYP',
          tenderAmount: '72000',
          lines: <CashSaleLine>[],
        ),
        idempotencyKey: 'key-0005',
      );

      expect(result.invoice.invoiceNo, 'INV-1');
      expect(result.payment.receiptNo, 'RCP-1');
      expect(adapter.requests.single.path, '/v1/payments/cash-sale');
      _expectKey(adapter.requests.single, 'key-0005');
    });
  });

  group('PaymentsController', () {
    test('pages 20 at a time', () async {
      final _FakePayments source = _FakePayments();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[paymentsRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(paymentsControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      expect(container.read(paymentsControllerProvider).items, hasLength(1));
    });

    test('a forbidden answer sets the forbidden state', () async {
      final _FakePayments source = _FakePayments()..listFailure = const ForbiddenFailure();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[paymentsRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(paymentsControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      expect(container.read(paymentsControllerProvider).forbidden, isTrue);
    });

    test('loadMore appends the next page', () async {
      final _FakePayments source = _FakePayments()..listTotal = 2;
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[paymentsRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(paymentsControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      await container.read(paymentsControllerProvider.notifier).loadMore();

      expect(container.read(paymentsControllerProvider).items, hasLength(2));
      expect(container.read(paymentsControllerProvider).items.last.paymentId, 'pay-2');
      expect(source.listCalls, 2);
    });

    test('a failed next page keeps the first page', () async {
      final _FakePayments source = _FakePayments()
        ..listTotal = 2
        ..listMoreFailure = const NetworkFailure(message: 'offline');
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[paymentsRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(paymentsControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      await container.read(paymentsControllerProvider.notifier).loadMore();

      expect(container.read(paymentsControllerProvider).items, hasLength(1));
      expect(container.read(paymentsControllerProvider).footerErrorMessage, 'offline');
    });
  });

  group('PaymentsScreen', () {
    testWidgets('lists a receipt and opens the next screen', (tester) async {
      final _FakePayments source = _FakePayments();
      await _pumpList(tester, source);

      expect(find.text('RCP-1'), findsOneWidget);

      await tester.tap(find.text('RCP-1'));
      await tester.pumpAndSettle();
      expect(find.text('payment pay-1'), findsOneWidget);
    });

    testWidgets('the new action opens the form for sales:pay', (tester) async {
      final _FakePayments source = _FakePayments();
      await _pumpList(tester, source);

      expect(find.byKey(const Key('payment_new')), findsOneWidget);
      await tester.tap(find.byKey(const Key('payment_new')));
      await tester.pumpAndSettle();
      expect(find.text('new payment'), findsOneWidget);
    });

    testWidgets('without sales:pay the new action is hidden', (tester) async {
      final _FakePayments source = _FakePayments();
      await _pumpList(tester, source, permissions: const <String>['sales:read']);

      expect(find.byKey(const Key('payment_new')), findsNothing);
    });

    testWidgets('a list failure shows its message and support code', (tester) async {
      final _FakePayments source = _FakePayments()
        ..listFailure = const NetworkFailure(message: 'offline', correlationId: 'corr-9');
      await _pumpList(tester, source);

      expect(find.textContaining('offline'), findsOneWidget);
      expect(find.textContaining('corr-9'), findsOneWidget);
    });
  });

  group('PaymentFormScreen', () {
    testWidgets('an automatic allocation sends no allocations', (tester) async {
      final _FakePayments source = _FakePayments();
      await _pump(tester, source);

      await _selectCustomer(tester);
      await _scrollTo(tester, find.byKey(const Key('payment_tender_amount')));
      await tester.enterText(find.byKey(const Key('payment_tender_amount')), '7500000');
      await _scrollTo(tester, find.byKey(const Key('payment_save')));
      await tester.tap(find.byKey(const Key('payment_save')));
      await tester.pumpAndSettle();

      expect(source.lastDraft?.customerId, 'c-1');
      expect(source.lastDraft?.allocations, isNull);
      expect(source.keys, hasLength(1));
    });

    testWidgets('a timed-out attempt retries with the same key', (tester) async {
      final _FakePayments source = _FakePayments()..createFailure = const TimeoutFailure();
      await _pump(tester, source);

      await _selectCustomer(tester);
      await _scrollTo(tester, find.byKey(const Key('payment_tender_amount')));
      await tester.enterText(find.byKey(const Key('payment_tender_amount')), '7500000');
      await _scrollTo(tester, find.byKey(const Key('payment_save')));
      await tester.tap(find.byKey(const Key('payment_save')));
      await tester.pumpAndSettle();

      source.createFailure = null;
      await _scrollTo(tester, find.byKey(const Key('payment_save')));
      await tester.tap(find.byKey(const Key('payment_save')));
      await tester.pumpAndSettle();

      // The screen's one intent keeps its key, so the server replays the first
      // receipt instead of recording a second one.
      expect(source.keys, hasLength(2));
      expect(source.keys.toSet(), hasLength(1));
    });

    testWidgets('a manual allocation sends the chosen invoice', (tester) async {
      final _FakePayments source = _FakePayments();
      await _pump(tester, source);

      await _selectCustomer(tester);
      await _scrollTo(tester, find.byKey(const Key('payment_tender_amount')));
      await tester.enterText(find.byKey(const Key('payment_tender_amount')), '7500000');
      await _scrollTo(tester, find.text('Choose the invoices'));
      await tester.tap(find.text('Choose the invoices'));
      await tester.pumpAndSettle();
      expect(find.text('INV-1'), findsOneWidget, reason: 'the open invoices load');
      await _scrollTo(tester, find.byKey(const Key('payment_allocation_inv-1')));
      await tester.enterText(find.byKey(const Key('payment_allocation_inv-1')), '72000');
      await _scrollTo(tester, find.byKey(const Key('payment_save')));
      await tester.tap(find.byKey(const Key('payment_save')));
      await tester.pumpAndSettle();

      expect(source.lastDraft?.allocations, hasLength(1));
      expect(source.lastDraft?.allocations!.single.invoiceId, 'inv-1');
    });

    testWidgets('the answer shows the server deviation warning', (tester) async {
      final _FakePayments source = _FakePayments()
        ..nextResult = PaymentResult(
          payment: Payment.fromJson(paymentBody()),
          deviationWarning: 'USD 16000 vs official 14500 (10.34% off, limit 5%)',
        );
      await _pump(tester, source);

      await _selectCustomer(tester);
      await _scrollTo(tester, find.byKey(const Key('payment_tender_amount')));
      await tester.enterText(find.byKey(const Key('payment_tender_amount')), '7500000');
      await _scrollTo(tester, find.byKey(const Key('payment_save')));
      await tester.tap(find.byKey(const Key('payment_save')));
      await tester.pumpAndSettle();

      expect(find.textContaining('10.34%'), findsOneWidget);
    });

    testWidgets('switching settle currency clears the old rate and prefills the new one', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(900, 2200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final _FakePayments source = _FakePayments();
      await _pump(tester, source);
      String rateText() => tester
          .widget<EditableText>(
            find.descendant(
              of: find.byKey(const Key('payment_fx_rate')),
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .text;
      Finder settleCurrency(String code) => find.descendant(
        of: find.byKey(const Key('payment_settle_currency_switch')),
        matching: find.text(code),
      );

      expect(rateText(), '1');
      await tester.tap(settleCurrency('USD'));
      await tester.pumpAndSettle();
      expect(rateText(), '12500');

      await tester.tap(settleCurrency('SYP'));
      await tester.pumpAndSettle();
      expect(rateText(), '1');
    });
  });

  group('PaymentDetailScreen void', () {
    testWidgets('a refusal shows its localised message and support code', (tester) async {
      final _FakePayments source = _FakePayments()
        ..voidFailure = const BusinessFailure('payments_allocated', correlationId: 'corr-1');
      await _pump(tester, source, initialLocation: '/sales/payments/pay-1');

      await tester.dragUntilVisible(
        find.byKey(const Key('payment_void')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('payment_void')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('payment_void_reason')), 'wrong customer');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('payment_void_confirm')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Payments are allocated to this document'), findsOneWidget);
      expect(find.textContaining('corr-1'), findsOneWidget);
      expect(source.keys, hasLength(1));
    });

    testWidgets('a void sends one key and its reason', (tester) async {
      final _FakePayments source = _FakePayments();
      await _pump(tester, source, initialLocation: '/sales/payments/pay-1');

      await tester.dragUntilVisible(
        find.byKey(const Key('payment_void')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('payment_void')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('payment_void_reason')), 'wrong customer');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('payment_void_confirm')));
      await tester.pumpAndSettle();

      expect(source.lastVoidReason, 'wrong customer');
      expect(source.keys, hasLength(1));
    });

    testWidgets('the confirm stays disabled until the reason has three characters', (tester) async {
      final _FakePayments source = _FakePayments();
      await _pump(tester, source, initialLocation: '/sales/payments/pay-1');

      await tester.dragUntilVisible(
        find.byKey(const Key('payment_void')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('payment_void')));
      await tester.pumpAndSettle();

      BkdIdempotentButton confirm() =>
          tester.widget<BkdIdempotentButton>(find.byKey(const Key('payment_void_confirm')));

      expect(confirm().onSubmit, isNull);
      await tester.enterText(find.byKey(const Key('payment_void_reason')), 'ab');
      await tester.pump();
      expect(confirm().onSubmit, isNull);
      await tester.enterText(find.byKey(const Key('payment_void_reason')), 'abc');
      await tester.pump();
      expect(confirm().onSubmit, isNotNull);
    });

    testWidgets('a timed-out void retries with the same key', (tester) async {
      final _FakePayments source = _FakePayments()..voidFailure = const TimeoutFailure();
      await _pump(tester, source, initialLocation: '/sales/payments/pay-1');

      await tester.dragUntilVisible(
        find.byKey(const Key('payment_void')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('payment_void')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('payment_void_reason')), 'wrong customer');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('payment_void_confirm')));
      await tester.pumpAndSettle();

      source.voidFailure = null;
      await tester.tap(find.byKey(const Key('payment_void_confirm')));
      await tester.pumpAndSettle();

      // One sheet intent keeps its key, so the server replays the first void
      // instead of reversing the receipt twice.
      expect(source.keys, hasLength(2));
      expect(source.keys.toSet(), hasLength(1));
    });
  });
}
