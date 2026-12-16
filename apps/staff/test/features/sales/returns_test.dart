import 'dart:convert';
import 'dart:typed_data';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/features/sales/application/invoices_controller.dart';
import 'package:bkdash_staff/features/sales/application/returns_controller.dart';
import 'package:bkdash_staff/features/sales/data/invoices_repository.dart';
import 'package:bkdash_staff/features/sales/data/returns_repository.dart';
import 'package:bkdash_staff/features/sales/domain/invoice.dart';
import 'package:bkdash_staff/features/sales/domain/sales_return.dart';
import 'package:bkdash_staff/features/sales/presentation/return_detail_screen.dart';
import 'package:bkdash_staff/features/sales/presentation/return_form_screen.dart';
import 'package:bkdash_staff/features/sales/presentation/returns_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/staff_harness.dart';

Map<String, Object?> returnBody({
  String status = 'CONFIRMED',
  String inventory = 'APPLIED',
  String quantity = '2',
}) => <String, Object?>{
  'returnId': 'ret-1',
  'returnNo': 'RET-1',
  'invoiceId': 'inv-1',
  'customerId': 'c-1',
  'status': status,
  'inventoryStatus': inventory,
  'reason': 'damaged',
  'returnDate': '2026-01-03',
  'currency': 'SYP',
  'fxRate': '1',
  'total': '12000',
  'totalBase': '12000',
  'version': 1,
  'lines': <Object?>[
    <String, Object?>{
      'lineId': 'rl-1',
      'invoiceLineId': 'l-1',
      'itemId': 'i-1',
      'itemSku': 'CEM-1',
      'itemName': 'Cement',
      'quantity': quantity,
      'unitPrice': '6000',
      'lineTotal': '12000',
      'condition': 'RESTOCK',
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
  'paymentStatus': 'PAID',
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
  'paidAmount': '72000',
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

final class _FakeReturns implements ReturnsSource {
  _FakeReturns({this.row});

  Map<String, Object?>? row;
  AppFailure? createFailure;
  AppFailure? listFailure;
  AppFailure? listMoreFailure;
  int listTotal = 1;
  int listCalls = 0;
  ReturnDraft? lastDraft;
  final List<String> keys = <String>[];
  ReturnStatus? lastStatus;
  ReturnInventoryStatus? lastInventory;
  String? lastInvoiceId;
  String? lastCustomerId;

  Map<String, Object?> get _row => row ?? returnBody();

  @override
  Future<ReturnPage> list({
    ReturnStatus? status,
    ReturnInventoryStatus? inventoryStatus,
    String? invoiceId,
    String? customerId,
    int limit = 20,
    int offset = 0,
  }) async {
    listCalls++;
    lastStatus = status;
    lastInventory = inventoryStatus;
    lastInvoiceId = invoiceId;
    lastCustomerId = customerId;
    final AppFailure? failure = offset == 0 ? listFailure : listMoreFailure;
    if (failure != null) throw failure;
    return ReturnPage.fromJson(<String, Object?>{
      'returns': <Object?>[
        if (offset == 0) _row,
        if (offset > 0) <String, Object?>{..._row, 'returnId': 'ret-2', 'returnNo': 'RET-2'},
      ],
      'total': listTotal,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<SalesReturn> get(String returnId) async => SalesReturn.fromJson(_row);

  @override
  Future<SalesReturn> create(ReturnDraft draft, {required String idempotencyKey}) async {
    lastDraft = draft;
    keys.add(idempotencyKey);
    final AppFailure? failure = createFailure;
    if (failure != null) throw failure;
    return SalesReturn.fromJson(_row);
  }

  @override
  Future<SalesReturn> retry(String returnId, {required String idempotencyKey}) async {
    keys.add(idempotencyKey);
    return SalesReturn.fromJson(<String, Object?>{..._row, 'inventoryStatus': 'APPLIED'});
  }
}

final class _FakeInvoices implements InvoicesSource {
  @override
  Future<Invoice> get(String invoiceId) async => Invoice.fromJson(invoiceBody());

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

Future<void> _pump(
  WidgetTester tester,
  _FakeReturns source, {
  String initialLocation = '/sales/returns/new?invoiceId=inv-1',
  List<String> permissions = const <String>['sales:read', 'sales:write'],
}) async {
  final AuthModule module = staffAuthModule(session: staffSession(permissions: permissions));
  addTearDown(module.dispose);
  await module.controller.restore();

  final GoRouter router = GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: '/sales/returns',
        builder: (context, state) => const SizedBox.shrink(),
        routes: <RouteBase>[
          GoRoute(
            path: 'new',
            builder: (context, state) =>
                ReturnFormScreen(invoiceId: state.uri.queryParameters['invoiceId']),
          ),
          GoRoute(
            path: ':returnId',
            builder: (context, state) =>
                ReturnDetailScreen(returnId: state.pathParameters['returnId']!),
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
        returnsRepositoryProvider.overrideWithValue(source),
        invoicesRepositoryProvider.overrideWithValue(_FakeInvoices()),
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
  _FakeReturns source, {
  String initialLocation = '/sales/returns',
  List<String> permissions = const <String>['sales:read', 'sales:write'],
}) async {
  final AuthModule module = staffAuthModule(session: staffSession(permissions: permissions));
  addTearDown(module.dispose);
  await module.controller.restore();

  final GoRouter router = GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: '/sales/returns',
        builder: (context, state) => ReturnsScreen(
          invoiceId: state.uri.queryParameters['invoiceId'],
          customerId: state.uri.queryParameters['customerId'],
        ),
        routes: <RouteBase>[
          GoRoute(
            path: 'new',
            builder: (context, state) => const Scaffold(body: Text('new return')),
          ),
          GoRoute(
            path: ':returnId',
            builder: (context, state) =>
                Scaffold(body: Text('return ${state.pathParameters['returnId']}')),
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
        returnsRepositoryProvider.overrideWithValue(source),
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

void main() {
  group('SalesReturn', () {
    test('reads the contract row and its stock state', () {
      final SalesReturn salesReturn = SalesReturn.fromJson(returnBody());

      expect(salesReturn.returnNo, 'RET-1');
      expect(salesReturn.inventoryStatus, ReturnInventoryStatus.applied);
      expect(salesReturn.lines.single.condition, ReturnCondition.restock);
      expect(salesReturn.canRetry, isFalse);
    });

    test('a failed restock on a confirmed return is retryable', () {
      final SalesReturn salesReturn = SalesReturn.fromJson(returnBody(inventory: 'FAILED'));

      expect(salesReturn.canRetry, isTrue);
    });

    test('an unknown inventory status fails loudly', () {
      expect(() => SalesReturn.fromJson(returnBody(inventory: 'LOST')), throwsFormatException);
    });
  });

  group('ReturnsRepository', () {
    test('the list sends the status and the stock filter', () async {
      final adapter = _FakeAdapter(
        (_) => <String, Object?>{
          'returns': <Object?>[returnBody()],
          'total': 1,
          'limit': 20,
          'offset': 0,
        },
      );

      await ReturnsRepository(_dio(adapter))
          .list(status: ReturnStatus.confirmed, inventoryStatus: ReturnInventoryStatus.failed);

      expect(adapter.requests.single.queryParameters['status'], 'CONFIRMED');
      expect(adapter.requests.single.queryParameters['inventoryStatus'], 'FAILED');
    });

    test('create posts the lines, the reason and the key', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'salesReturn': returnBody()});

      await ReturnsRepository(_dio(adapter)).create(
        ReturnDraft(
          invoiceId: 'inv-1',
          reason: 'damaged',
          lines: <ReturnDraftLine>[
            ReturnDraftLine(
              invoiceLineId: 'l-1',
              quantity: Quantity.parse('2'),
              condition: ReturnCondition.scrap,
            ),
          ],
        ),
        idempotencyKey: 'key-0001',
      );

      final RequestOptions request = adapter.requests.single;
      final Map<String, Object?> body = request.data as Map<String, Object?>;
      expect(request.path, '/v1/returns');
      _expectKey(request, 'key-0001');
      expect(body['reason'], 'damaged');
      expect((body['lines']! as List<Object?>).single, isA<Map<String, Object?>>());
    });

    test('retry posts the same route with its key', () async {
      final adapter = _FakeAdapter((_) => <String, Object?>{'salesReturn': returnBody()});

      await ReturnsRepository(_dio(adapter)).retry('ret-1', idempotencyKey: 'key-0002');

      expect(adapter.requests.single.path, '/v1/returns/ret-1/retry');
      _expectKey(adapter.requests.single, 'key-0002');
    });
  });

  group('ReturnsController', () {
    test('the chips become one request', () async {
      final _FakeReturns source = _FakeReturns();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[returnsRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(returnsControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      container.read(returnsControllerProvider.notifier).applyFilters(<String>{
        'status:CONFIRMED',
        'inventory:FAILED',
      });
      await Future<void>.delayed(Duration.zero);

      expect(source.lastStatus, ReturnStatus.confirmed);
      expect(source.lastInventory, ReturnInventoryStatus.failed);
    });

    test('an invoice scope narrows the query', () async {
      final _FakeReturns source = _FakeReturns();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[returnsRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(returnsControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      container
          .read(returnsControllerProvider.notifier)
          .applyScope(invoiceId: 'inv-1', customerId: 'c-1');
      await Future<void>.delayed(Duration.zero);

      expect(source.lastInvoiceId, 'inv-1');
      expect(source.lastCustomerId, 'c-1');
      expect(container.read(returnsControllerProvider).query.invoiceId, 'inv-1');
    });

    test('loadMore appends the next page', () async {
      final _FakeReturns source = _FakeReturns()..listTotal = 2;
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[returnsRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(returnsControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      await container.read(returnsControllerProvider.notifier).loadMore();

      expect(container.read(returnsControllerProvider).items, hasLength(2));
      expect(container.read(returnsControllerProvider).items.last.returnNo, 'RET-2');
      expect(source.listCalls, 2);
    });

    test('a failed next page keeps the first page', () async {
      final _FakeReturns source = _FakeReturns()
        ..listTotal = 2
        ..listMoreFailure = const NetworkFailure(message: 'offline');
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[returnsRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(returnsControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      await container.read(returnsControllerProvider.notifier).loadMore();

      expect(container.read(returnsControllerProvider).items, hasLength(1));
      expect(container.read(returnsControllerProvider).footerErrorMessage, 'offline');
    });

    test('a forbidden answer sets the forbidden state', () async {
      final _FakeReturns source = _FakeReturns()..listFailure = const ForbiddenFailure();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[returnsRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(returnsControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      expect(container.read(returnsControllerProvider).forbidden, isTrue);
    });
  });

  group('ReturnsScreen', () {
    testWidgets('lists a return with both its chips', (tester) async {
      final _FakeReturns source = _FakeReturns();
      await _pumpList(tester, source);

      expect(find.text('RET-1'), findsOneWidget);
      expect(find.widgetWithText(FilterChip, 'Confirmed'), findsOneWidget);
      expect(find.text('Restocked'), findsWidgets);
    });

    testWidgets('a filter chip sends the stock state', (tester) async {
      final _FakeReturns source = _FakeReturns();
      await _pumpList(tester, source);

      final Finder chip = find.widgetWithText(FilterChip, 'Restock failed');
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pumpAndSettle();

      expect(source.lastInventory, ReturnInventoryStatus.failed);
      expect(source.lastStatus, isNull);
    });

    testWidgets('the new action opens the form for sales:write', (tester) async {
      final _FakeReturns source = _FakeReturns();
      await _pumpList(tester, source);

      await tester.tap(find.byKey(const Key('return_new')));
      await tester.pumpAndSettle();
      expect(find.text('new return'), findsOneWidget);
    });

    testWidgets('without sales:write the new action is hidden', (tester) async {
      final _FakeReturns source = _FakeReturns();
      await _pumpList(tester, source, permissions: const <String>['sales:read']);

      expect(find.byKey(const Key('return_new')), findsNothing);
    });

    testWidgets('an invoice link scopes the list', (tester) async {
      final _FakeReturns source = _FakeReturns();
      await _pumpList(tester, source, initialLocation: '/sales/returns?invoiceId=inv-1');

      expect(source.lastInvoiceId, 'inv-1');
    });

    testWidgets('a list failure shows its message and support code', (tester) async {
      final _FakeReturns source = _FakeReturns()
        ..listFailure = const NetworkFailure(message: 'offline', correlationId: 'corr-9');
      await _pumpList(tester, source);

      expect(find.textContaining('offline'), findsOneWidget);
      expect(find.textContaining('corr-9'), findsOneWidget);
    });
  });

  group('ReturnFormScreen', () {
    testWidgets('a quantity above the invoiced one is refused before the write', (tester) async {
      final _FakeReturns source = _FakeReturns();
      await _pump(tester, source);

      await tester.enterText(find.byKey(const Key('return_qty_l-1')), '13');
      await tester.enterText(find.byKey(const Key('return_reason')), 'damaged');
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.byKey(const Key('return_save')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('return_save')));
      await tester.pumpAndSettle();

      expect(source.lastDraft, isNull);
      expect(find.text('Enter a valid quantity'), findsOneWidget);
    });

    testWidgets('a valid return sends its line and reason', (tester) async {
      final _FakeReturns source = _FakeReturns();
      await _pump(tester, source);

      await tester.enterText(find.byKey(const Key('return_qty_l-1')), '2');
      await tester.enterText(find.byKey(const Key('return_reason')), 'damaged');
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.byKey(const Key('return_save')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('return_save')));
      await tester.pumpAndSettle();

      expect(source.lastDraft?.invoiceId, 'inv-1');
      expect(source.lastDraft?.lines.single.quantity.toApiString(), '2');
      expect(source.keys, hasLength(1));
    });

    testWidgets('a server refusal shows its localised message and support code', (tester) async {
      final _FakeReturns source = _FakeReturns()
        ..createFailure = const BusinessFailure('exceeds_sold_quantity', correlationId: 'corr-1');
      await _pump(tester, source);

      await tester.enterText(find.byKey(const Key('return_qty_l-1')), '2');
      await tester.enterText(find.byKey(const Key('return_reason')), 'damaged');
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.byKey(const Key('return_save')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('return_save')));
      await tester.pumpAndSettle();

      expect(find.textContaining('The return exceeds the sold quantity'), findsOneWidget);
      expect(find.textContaining('corr-1'), findsOneWidget);
      expect(source.keys, hasLength(1));
    });
  });

  group('ReturnDetailScreen', () {
    testWidgets('a failed restock retries with one key', (tester) async {
      final _FakeReturns source = _FakeReturns(row: returnBody(inventory: 'FAILED'));
      await _pump(tester, source, initialLocation: '/sales/returns/ret-1');

      await tester.dragUntilVisible(
        find.byKey(const Key('return_retry')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('return_retry')));
      await tester.pumpAndSettle();

      expect(source.keys, hasLength(1));
    });

    testWidgets('an applied restock offers no retry', (tester) async {
      final _FakeReturns source = _FakeReturns();
      await _pump(tester, source, initialLocation: '/sales/returns/ret-1');

      expect(find.byKey(const Key('return_retry')), findsNothing);
    });
  });
}
