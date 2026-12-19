import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/features/pending/application/pending_submissions_controller.dart';
import 'package:bkdash_staff/features/pending/data/pending_submission_store.dart';
import 'package:bkdash_staff/features/sales/application/customers_controller.dart';
import 'package:bkdash_staff/features/sales/application/invoice_transitions.dart';
import 'package:bkdash_staff/features/sales/application/invoices_controller.dart';
import 'package:bkdash_staff/features/sales/application/official_rates.dart';
import 'package:bkdash_staff/features/sales/application/price_lists_controller.dart';
import 'package:bkdash_staff/features/sales/data/catalogue_repository.dart';
import 'package:bkdash_staff/features/sales/data/customers_repository.dart';
import 'package:bkdash_staff/features/sales/data/exchange_rates_repository.dart';
import 'package:bkdash_staff/features/sales/data/invoices_repository.dart';
import 'package:bkdash_staff/features/sales/domain/catalogue_item.dart';
import 'package:bkdash_staff/features/sales/domain/customer.dart';
import 'package:bkdash_staff/features/sales/domain/invoice.dart';
import 'package:bkdash_staff/features/sales/domain/official_rates.dart';
import 'package:bkdash_staff/features/sales/domain/statement.dart';
import 'package:bkdash_staff/features/sales/presentation/invoice_detail_screen.dart';
import 'package:bkdash_staff/features/sales/presentation/invoice_form_screen.dart';
import 'package:bkdash_staff/features/sales/presentation/invoices_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/staff_harness.dart';

Map<String, Object?> invoiceBody({
  String id = 'inv-1',
  String no = 'INV-1',
  String status = 'DRAFT',
  String payment = 'UNPAID',
  String? orderId,
}) => <String, Object?>{
  'invoiceId': id,
  'invoiceNo': no,
  'orderId': orderId,
  'customerId': 'c-1',
  'customerName': 'ACME Trading',
  'customerPhone': '0912345678',
  'status': status,
  'paymentStatus': payment,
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

final class _FakeInvoices implements InvoicesSource {
  _FakeInvoices({List<Map<String, Object?>>? rows})
    : rows = rows ?? <Map<String, Object?>>[invoiceBody()];

  final List<Map<String, Object?>> rows;

  InvoiceDraft? lastDraft;
  final List<String> keys = <String>[];
  InvoiceStatus? lastStatus;
  InvoicePaymentStatus? lastPayment;
  String? lastCustomerId;
  String? lastOrderId;
  int calls = 0;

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
    calls++;
    lastStatus = status;
    lastPayment = paymentStatus;
    lastCustomerId = customerId;
    lastOrderId = orderId;
    return InvoicePage.fromJson(<String, Object?>{
      'invoices': rows.skip(offset).take(limit).toList(),
      'total': rows.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<Invoice> get(String invoiceId) async => Invoice.fromJson(rows.first);

  @override
  Future<Invoice> create(InvoiceDraft draft, {required String idempotencyKey}) async {
    lastDraft = draft;
    keys.add(idempotencyKey);
    return Invoice.fromJson(rows.first);
  }

  bool? lastOverrideCredit;
  int? lastExpectedVersion;
  String? lastCancelReason;
  InvoiceStatus nextStatus = InvoiceStatus.confirming;
  AppFailure? confirmFailure;

  @override
  Future<Invoice> confirm(
    String invoiceId, {
    bool overrideCredit = false,
    int? expectedVersion,
    required String idempotencyKey,
  }) async {
    lastOverrideCredit = overrideCredit;
    lastExpectedVersion = expectedVersion;
    keys.add(idempotencyKey);
    final AppFailure? failure = confirmFailure;
    if (failure != null) throw failure;
    final Map<String, Object?> confirmed = <String, Object?>{
      ...rows.first,
      'status': nextStatus.wireName,
    };
    rows[0] = confirmed;
    return Invoice.fromJson(confirmed);
  }

  @override
  Future<Invoice> cancel(
    String invoiceId, {
    String? reason,
    int? expectedVersion,
    required String idempotencyKey,
  }) async {
    lastCancelReason = reason;
    lastExpectedVersion = expectedVersion;
    keys.add(idempotencyKey);
    final Map<String, Object?> cancelled = <String, Object?>{...rows.first, 'status': 'CANCELLED'};
    rows[0] = cancelled;
    return Invoice.fromJson(cancelled);
  }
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

final class _FakeCustomers implements CustomersSource {
  @override
  Future<Customer> create(CustomerWrite write, {required String idempotencyKey}) =>
      throw UnimplementedError('the invoice tests never write a customer');

  @override
  Future<Customer> update(
    String customerId,
    CustomerWrite write, {
    required String idempotencyKey,
  }) => throw UnimplementedError('the invoice tests never write a customer');

  @override
  Future<Customer> approve(
    String customerId, {
    required CustomerType type,
    String? priceListId,
    String locale = 'ar',
    required String idempotencyKey,
  }) => throw UnimplementedError('the invoice tests never approve a customer');

  @override
  Future<CustomerMergeResult> merge(
    String customerId, {
    required String intoCustomerId,
    required String idempotencyKey,
  }) => throw UnimplementedError('the invoice tests never merge a customer');

  @override
  Future<StatementEntry> openingBalance(
    String customerId,
    OpeningBalanceWrite write, {
    required String idempotencyKey,
  }) => throw UnimplementedError('the invoice tests never write an opening balance');

  @override
  Future<CustomerStatement> statement(
    String customerId, {
    required String currency,
    String? from,
    String? to,
    StatementFormat format = StatementFormat.json,
  }) => throw UnimplementedError('the invoice tests never read a statement');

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
      'customers': <Object?>[
        <String, Object?>{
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
        },
      ],
      'total': 1,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<Customer> get(String customerId) async => throw UnimplementedError();
}

/// The tray's store in memory, so a test never touches the platform channel.
final class _MemoryPendingStore implements PendingSubmissionStore {
  List<BkdPendingSubmission> items = const <BkdPendingSubmission>[];

  @override
  Future<List<BkdPendingSubmission>> read() async => items;

  @override
  Future<void> write(List<BkdPendingSubmission> submissions) async {
    items = List<BkdPendingSubmission>.unmodifiable(submissions);
  }
}

final class _FakeCatalogue implements CatalogueSource {
  @override
  Future<CataloguePage> list({String? search, int limit = 50, int offset = 0}) async {
    return CataloguePage.fromJson(<String, Object?>{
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
      'limit': limit,
      'offset': offset,
    });
  }
}

Future<void> _pump(
  WidgetTester tester,
  _FakeInvoices source, {
  String initialLocation = '/sales/invoices',
  List<String> permissions = const <String>['sales:read', 'sales:write'],
  PendingSubmissionStore? pendingStore,
}) async {
  final AuthModule module = staffAuthModule(session: staffSession(permissions: permissions));
  addTearDown(module.dispose);
  await module.controller.restore();

  final GoRouter router = GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: '/sales/invoices',
        builder: (context, state) => InvoicesScreen(
          customerId: state.uri.queryParameters['customerId'],
          orderId: state.uri.queryParameters['orderId'],
        ),
        routes: <RouteBase>[
          GoRoute(
            path: 'new',
            builder: (context, state) =>
                InvoiceFormScreen(orderId: state.uri.queryParameters['orderId']),
          ),
          GoRoute(
            path: ':invoiceId',
            builder: (context, state) =>
                InvoiceDetailScreen(invoiceId: state.pathParameters['invoiceId']!),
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
        invoicesRepositoryProvider.overrideWithValue(source),
        exchangeRatesRepositoryProvider.overrideWithValue(const _FakeRates()),
        customersRepositoryProvider.overrideWithValue(_FakeCustomers()),
        catalogueRepositoryProvider.overrideWithValue(_FakeCatalogue()),
        pendingSubmissionStoreProvider.overrideWithValue(pendingStore ?? _MemoryPendingStore()),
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
  group('Invoice', () {
    test('reads the contract row and keeps the order link', () {
      final Invoice invoice = Invoice.fromJson(invoiceBody(orderId: 'o-1'));

      expect(invoice.invoiceNo, 'INV-1');
      expect(invoice.status, InvoiceStatus.draft);
      expect(invoice.paymentStatus, InvoicePaymentStatus.unpaid);
      expect(invoice.orderId, 'o-1');
      expect(invoice.lines.single.quantity.toApiString(), '12');
      expect(invoice.isDraft, isTrue);
    });

    test('an unknown status fails loudly', () {
      expect(() => Invoice.fromJson(invoiceBody(status: 'PAID')), throwsFormatException);
    });
  });

  group('InvoicesController', () {
    test('the chips become one request with the status and the payment', () async {
      final _FakeInvoices source = _FakeInvoices();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[invoicesRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(invoicesControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      container.read(invoicesControllerProvider.notifier).applyFilters(<String>{
        'status:CONFIRMED',
        'payment:UNPAID',
      });
      await Future<void>.delayed(Duration.zero);

      expect(source.lastStatus, InvoiceStatus.confirmed);
      expect(source.lastPayment, InvoicePaymentStatus.unpaid);
    });

    test('an order link narrows the first read', () async {
      final _FakeInvoices source = _FakeInvoices();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[invoicesRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(invoicesControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      container.read(invoicesControllerProvider.notifier).applyScope(orderId: 'o-9');
      await Future<void>.delayed(Duration.zero);

      expect(source.lastOrderId, 'o-9');
    });

    test('entering without a link clears the scope a previous visit left', () async {
      final _FakeInvoices source = _FakeInvoices();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[invoicesRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(invoicesControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      container
          .read(invoicesControllerProvider.notifier)
          .applyScope(customerId: 'c-7', orderId: 'o-9');
      await Future<void>.delayed(Duration.zero);
      expect(source.lastCustomerId, 'c-7');
      expect(source.lastOrderId, 'o-9');

      container.read(invoicesControllerProvider.notifier).applyScope();
      await Future<void>.delayed(Duration.zero);

      expect(source.lastCustomerId, isNull);
      expect(source.lastOrderId, isNull);
    });
  });

  group('InvoicesScreen', () {
    testWidgets('lists an invoice and opens its totals', (tester) async {
      await _pump(tester, _FakeInvoices());

      expect(find.text('INV-1'), findsOneWidget);
      expect(find.textContaining('ACME Trading'), findsOneWidget);

      await tester.tap(find.text('INV-1'));
      await tester.pumpAndSettle();

      expect(find.textContaining('72,000.00'), findsWidgets);
      expect(find.text('Draft'), findsWidgets);
    });
  });

  group('InvoiceDetailScreen transitions', () {
    testWidgets('confirm sends one key, the version and no credit override', (tester) async {
      final _FakeInvoices source = _FakeInvoices()..nextStatus = InvoiceStatus.confirmed;
      final _MemoryPendingStore store = _MemoryPendingStore();
      await _pump(tester, source, initialLocation: '/sales/invoices/inv-1', pendingStore: store);

      await tester.dragUntilVisible(
        find.byKey(const Key('invoice_confirm')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('invoice_confirm')));
      await tester.pumpAndSettle();

      expect(source.keys, hasLength(1));
      expect(source.lastExpectedVersion, 1);
      expect(source.lastOverrideCredit, isFalse);
      expect(store.items, isEmpty, reason: 'a resolved posting leaves the tray');
    });

    testWidgets('the credit override needs its claim and travels in the body', (tester) async {
      final _FakeInvoices source = _FakeInvoices()..nextStatus = InvoiceStatus.confirmed;
      await _pump(
        tester,
        source,
        initialLocation: '/sales/invoices/inv-1',
        permissions: const <String>['sales:read', 'sales:write', 'sales:override-credit'],
      );

      await tester.dragUntilVisible(
        find.byKey(const Key('invoice_override_credit')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('invoice_override_credit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('invoice_confirm')));
      await tester.pumpAndSettle();

      expect(source.lastOverrideCredit, isTrue);
    });

    testWidgets('cancel asks for a reason and sends it', (tester) async {
      final _FakeInvoices source = _FakeInvoices();
      await _pump(tester, source, initialLocation: '/sales/invoices/inv-1');

      await tester.dragUntilVisible(
        find.byKey(const Key('invoice_cancel')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('invoice_cancel')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'wrong customer');
      await tester.tap(find.text('Cancel the invoice').last);
      await tester.pumpAndSettle();

      expect(source.lastCancelReason, 'wrong customer');
      expect(source.keys, hasLength(1));
    });

    testWidgets('a rejected invoice explains the fix', (tester) async {
      final _FakeInvoices source = _FakeInvoices(
        rows: <Map<String, Object?>>[
          <String, Object?>{...invoiceBody(status: 'REJECTED'), 'stockError': 'insufficient_stock'},
        ],
      );
      await _pump(tester, source, initialLocation: '/sales/invoices/inv-1');

      await tester.dragUntilVisible(
        find.text('The stock check refused this invoice.'),
        find.byType(ListView),
        const Offset(0, -300),
      );

      expect(find.text('The stock check refused this invoice.'), findsOneWidget);
      expect(find.byKey(const Key('invoice_confirm')), findsNothing);
    });
  });

  group('pending tray seams', () {
    // The seams take a Ref, so a test reads them through a provider, exactly as
    // `staffAppOverrides` hands them to the tray.
    final statusCheck = Provider<Future<bool> Function(BkdPendingSubmission)>(
      (ref) =>
          (submission) => invoicePendingStatusCheck(ref, submission),
    );
    final retry = Provider<Future<void> Function(BkdPendingSubmission)>(
      (ref) =>
          (submission) => invoicePendingRetry(ref, submission),
    );

    test('the status check waits for a terminal state', () async {
      final _FakeInvoices source = _FakeInvoices(
        rows: <Map<String, Object?>>[invoiceBody(status: 'CONFIRMING')],
      );
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[invoicesRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      final BkdPendingSubmission submission = BkdPendingSubmission(
        id: 'invoice-confirm:inv-1',
        idempotencyKey: 'key-1',
        title: 'Invoice INV-1',
        createdAt: DateTime.utc(2026),
      );

      expect(await container.read(statusCheck)(submission), isFalse);

      // A posting that never reached the server stays a draft; the tray must
      // keep its retry instead of claiming the confirm was verified.
      source.rows[0] = <String, Object?>{...source.rows.first, 'status': 'DRAFT'};
      expect(await container.read(statusCheck)(submission), isFalse);

      source.rows[0] = <String, Object?>{...source.rows.first, 'status': 'CONFIRMED'};
      expect(await container.read(statusCheck)(submission), isTrue);

      source.rows[0] = <String, Object?>{...source.rows.first, 'status': 'REJECTED'};
      expect(await container.read(statusCheck)(submission), isTrue);
    });

    test('the retry replays the confirm with the stored key', () async {
      final _FakeInvoices source = _FakeInvoices();
      final _MemoryPendingStore store = _MemoryPendingStore();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          invoicesRepositoryProvider.overrideWithValue(source),
          pendingSubmissionStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(container.dispose);

      await container.read(retry)(
        BkdPendingSubmission(
          id: 'invoice-confirm:inv-1',
          idempotencyKey: 'key-9',
          title: 'Invoice INV-1',
          createdAt: DateTime.utc(2026),
        ),
      );

      expect(source.keys, <String>['key-9']);
      expect(store.items, isEmpty, reason: 'the replay answered, so the tray record goes');
    });

    test('a timeout keeps the tray record for a later check', () async {
      final _FakeInvoices source = _FakeInvoices()..confirmFailure = const TimeoutFailure();
      final _MemoryPendingStore store = _MemoryPendingStore();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          invoicesRepositoryProvider.overrideWithValue(source),
          pendingSubmissionStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container
            .read(invoiceTransitionsProvider)
            .confirm('inv-1', title: 'Invoice INV-1', idempotencyKey: 'key-2'),
        throwsA(isA<TimeoutFailure>()),
      );

      expect(store.items, hasLength(1));
    });

    test('a definitive refusal drops the tray record', () async {
      final _FakeInvoices source = _FakeInvoices()
        ..confirmFailure = const ValidationFailure(<String, List<String>>{});
      final _MemoryPendingStore store = _MemoryPendingStore();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          invoicesRepositoryProvider.overrideWithValue(source),
          pendingSubmissionStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container
            .read(invoiceTransitionsProvider)
            .confirm('inv-1', title: 'Invoice INV-1', idempotencyKey: 'key-2'),
        throwsA(isA<ValidationFailure>()),
      );

      expect(store.items, isEmpty, reason: 'the server refused, nothing can still be in flight');
    });

    test('a record of another document is left alone', () async {
      final _FakeInvoices source = _FakeInvoices();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[invoicesRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);

      final bool resolved = await container.read(statusCheck)(
        BkdPendingSubmission(
          id: 'payment:1',
          idempotencyKey: 'key-1',
          title: 'Payment',
          createdAt: DateTime.utc(2026),
        ),
      );

      expect(resolved, isFalse);
      expect(source.calls, 0);
    });
  });

  group('InvoiceFormScreen', () {
    testWidgets('a direct invoice sends the lines without a price', (tester) async {
      final _FakeInvoices source = _FakeInvoices();
      await _pump(tester, source, initialLocation: '/sales/invoices/new');

      await tester.enterText(find.byKey(const Key('invoice_customer_search')), 'ACME');
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('invoice_customer_c-1')));
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        find.byKey(const Key('invoice_add_line')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(find.byKey(const Key('invoice_add_line')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('order_item_search')), 'CEM');
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('order_item_i-1')));
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        find.byKey(const Key('invoice_save')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('invoice_save')));
      await tester.pumpAndSettle();

      expect(source.lastDraft?.customerId, 'c-1');
      expect(source.lastDraft?.lines.single.itemId, 'i-1');
      expect(source.lastDraft?.lines.single.unitPrice, isNull);
      expect(source.keys, hasLength(1));
    });

    testWidgets('a manual price without a reason is not sent', (tester) async {
      final _FakeInvoices source = _FakeInvoices();
      await _pump(
        tester,
        source,
        initialLocation: '/sales/invoices/new',
        permissions: const <String>['sales:read', 'sales:write', 'sales:override-price'],
      );

      await tester.enterText(find.byKey(const Key('invoice_customer_search')), 'ACME');
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('invoice_customer_c-1')));
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        find.byKey(const Key('invoice_add_line')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(find.byKey(const Key('invoice_add_line')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('order_item_search')), 'CEM');
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('order_item_i-1')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('invoice_price_i-1')), '5500');
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.byKey(const Key('invoice_save')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('invoice_save')));
      await tester.pumpAndSettle();

      expect(source.lastDraft, isNull);
      expect(find.text('Write the reason for the manual price'), findsOneWidget);
    });

    testWidgets('switching currency clears the old rate and prefills the official one', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(900, 2200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final _FakeInvoices source = _FakeInvoices();
      await _pump(tester, source, initialLocation: '/sales/invoices/new');
      String rateText() => tester
          .widget<EditableText>(
            find.descendant(
              of: find.byKey(const Key('invoice_fx_rate')),
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .text;
      Finder currency(String code) => find.descendant(
        of: find.byKey(const Key('invoice_currency_switch')),
        matching: find.text(code),
      );

      expect(rateText(), isEmpty, reason: 'the base currency keeps no rate');

      await tester.tap(currency('USD'));
      await tester.pumpAndSettle();
      expect(rateText(), '12500');

      // The old USD rate must not survive a switch back to the base currency.
      await tester.tap(currency('SYP'));
      await tester.pumpAndSettle();
      expect(rateText(), isEmpty);

      await tester.tap(currency('USD'));
      await tester.pumpAndSettle();
      expect(rateText(), '12500');
    });
  });
}
