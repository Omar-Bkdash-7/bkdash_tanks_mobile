import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/features/sales/application/customers_controller.dart';
import 'package:bkdash_staff/features/sales/data/customers_repository.dart';
import 'package:bkdash_staff/features/sales/domain/customer.dart';
import 'package:bkdash_staff/features/sales/domain/statement.dart';
import 'package:bkdash_staff/features/sales/presentation/customer_detail_screen.dart';
import 'package:bkdash_staff/features/sales/presentation/customer_form_screen.dart';
import 'package:bkdash_staff/features/sales/presentation/customers_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/staff_harness.dart';

/// One customer in the contract's shape.
Map<String, Object?> customerBody({
  String id = 'c-1',
  String code = 'C-1',
  String name = 'ACME Trading',
  String type = 'WHOLESALE',
  String status = 'ACTIVE',
  String? creditLimitBase = '1250000.00',
}) => <String, Object?>{
  'customerId': id,
  'code': code,
  'type': type,
  'status': status,
  'name': name,
  'contactName': 'Layla',
  'phone': '0912345678',
  'email': 'layla@example.com',
  'address': null,
  'city': 'Damascus',
  'userId': null,
  'priceListId': null,
  'creditLimitBase': creditLimitBase,
  'paymentTermsDays': 30,
  'taxNumber': '1234567',
  'mergedIntoId': null,
  'notes': 'pays monthly',
};

/// A source that slices a fixed list and records the last query it received.
final class _FakeCustomers implements CustomersSource {
  _FakeCustomers({List<Map<String, Object?>>? rows, this.failure, this.loadMoreFailure})
    : rows = rows ?? <Map<String, Object?>>[customerBody()];

  final List<Map<String, Object?>> rows;

  /// Fails every first-page read when set.
  AppFailure? failure;

  /// Fails the reads at `offset > 0`, leaving the first page intact.
  AppFailure? loadMoreFailure;

  int calls = 0;
  String? lastSearch;

  @override
  Future<CustomerStatement> statement(
    String customerId, {
    required String currency,
    String? from,
    String? to,
    StatementFormat format = StatementFormat.json,
  }) => throw UnimplementedError('the customers tests never read a statement');
  CustomerStatus? lastStatus;
  CustomerType? lastType;
  bool? lastIncludeMerged;
  int lastOffset = 0;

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
    calls++;
    lastSearch = search;
    lastStatus = status;
    lastType = type;
    lastIncludeMerged = includeMerged;
    lastOffset = offset;
    final AppFailure? failure = offset > 0 ? (loadMoreFailure ?? this.failure) : this.failure;
    if (failure != null) throw failure;
    final List<Map<String, Object?>> slice = rows.skip(offset).take(limit).toList();
    return CustomerPage.fromJson(<String, Object?>{
      'customers': slice,
      'total': rows.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<Customer> get(String customerId) async {
    return Customer.fromJson(rows.first);
  }

  /// The writes of S2.2: they answer the row the test set up and record what
  /// the screen asked for.
  CustomerWrite? lastCreate;
  CustomerWrite? lastUpdate;
  final List<String> keys = <String>[];
  CustomerType? lastApproveType;
  String? lastApproveLocale;
  String? lastMergeInto;
  OpeningBalanceWrite? lastOpening;

  Map<String, Object?> _with(Map<String, Object?> body, Map<String, Object?> changes) =>
      <String, Object?>{...body, ...changes};

  @override
  Future<Customer> create(CustomerWrite write, {required String idempotencyKey}) async {
    lastCreate = write;
    keys.add(idempotencyKey);
    return Customer.fromJson(
      _with(rows.first, <String, Object?>{'code': write.code, 'name': write.name}),
    );
  }

  @override
  Future<Customer> update(
    String customerId,
    CustomerWrite write, {
    required String idempotencyKey,
  }) async {
    lastUpdate = write;
    keys.add(idempotencyKey);
    return Customer.fromJson(_with(rows.first, <String, Object?>{'name': write.name}));
  }

  @override
  Future<Customer> approve(
    String customerId, {
    required CustomerType type,
    String? priceListId,
    String locale = 'ar',
    required String idempotencyKey,
  }) async {
    lastApproveType = type;
    lastApproveLocale = locale;
    keys.add(idempotencyKey);
    return Customer.fromJson(
      _with(rows.first, <String, Object?>{'status': 'ACTIVE', 'type': type.wireName}),
    );
  }

  @override
  Future<CustomerMergeResult> merge(
    String customerId, {
    required String intoCustomerId,
    required String idempotencyKey,
  }) async {
    lastMergeInto = intoCustomerId;
    keys.add(idempotencyKey);
    return CustomerMergeResult(
      customer: Customer.fromJson(
        _with(rows.first, <String, Object?>{'customerId': intoCustomerId}),
      ),
      merged: Customer.fromJson(
        _with(rows.first, <String, Object?>{'status': 'MERGED', 'mergedIntoId': intoCustomerId}),
      ),
    );
  }

  @override
  Future<StatementEntry> openingBalance(
    String customerId,
    OpeningBalanceWrite write, {
    required String idempotencyKey,
  }) async {
    lastOpening = write;
    keys.add(idempotencyKey);
    return StatementEntry.fromJson(<String, Object?>{
      'entryId': 'e-1',
      'entryType': 'OPENING_BALANCE',
      'amount': write.amount,
      'fxRate': '1',
      'baseAmount': write.amount,
      'sourceType': 'MANUAL',
      'sourceId': null,
      'reversalOfId': null,
      'businessDate': write.businessDate.iso8601,
      'occurredAt': '2026-01-01T00:00:00.000Z',
      'note': write.note,
    });
  }

  @override
  Future<CustomerStatement> statement(
    String customerId, {
    required String currency,
    String? from,
    String? to,
    StatementFormat format = StatementFormat.json,
  }) async {
    return CustomerStatement.fromJson(<String, Object?>{
      'customerId': customerId,
      'customerName': 'ACME Trading',
      'currency': currency,
      'openingBalance': '0',
      'entries': <Object?>[],
      'closingBalance': '0',
    });
  }
}

ProviderContainer _container(_FakeCustomers source) {
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[customersRepositoryProvider.overrideWithValue(source)],
  );
  addTearDown(container.dispose);
  return container;
}

/// Mounts one customers screen over the fake source and the real auth session,
/// so the permission gate and the router behave as they do in the app.
Future<GoRouter> _pumpCustomers(
  WidgetTester tester,
  _FakeCustomers source, {
  String initialLocation = '/sales',
  List<String> permissions = const <String>['sales:read'],
}) async {
  final AuthModule module = staffAuthModule(session: staffSession(permissions: permissions));
  addTearDown(module.dispose);
  await module.controller.restore();

  final GoRouter router = GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: '/sales',
        builder: (context, state) => CustomersScreen(
          initialStatus: CustomerStatus.tryParse(state.uri.queryParameters['status']),
          initialType: CustomerType.tryParse(state.uri.queryParameters['type']),
        ),
        routes: <RouteBase>[
          GoRoute(path: 'customers/new', builder: (context, state) => const CustomerFormScreen()),
          GoRoute(
            path: 'customers/:customerId',
            builder: (context, state) =>
                CustomerDetailScreen(customerId: state.pathParameters['customerId']!),
          ),
          GoRoute(
            path: 'customers/:customerId/edit',
            builder: (context, state) =>
                CustomerFormScreen(customerId: state.pathParameters['customerId']!),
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
        customersRepositoryProvider.overrideWithValue(source),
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
  return router;
}

void main() {
  group('Customer', () {
    test('reads the contract row and names the kind on the row line', () {
      final Customer customer = Customer.fromJson(customerBody());

      expect(customer.code, 'C-1');
      expect(customer.type, CustomerType.wholesale);
      expect(customer.status, CustomerStatus.active);
      expect(customer.subtitle, 'C-1 · WHOLESALE');
      expect(customer.creditLimitBase, '1250000.00');
    });

    test('an unknown status fails loudly instead of guessing', () {
      expect(() => Customer.fromJson(customerBody(status: 'ARCHIVED')), throwsFormatException);
    });
  });

  group('CustomersController', () {
    test('pages with the contract limit and appends the next page', () async {
      final _FakeCustomers source = _FakeCustomers(
        rows: <Map<String, Object?>>[
          for (int i = 0; i < 25; i++) customerBody(id: 'c-$i', code: 'C-$i'),
        ],
      );
      final ProviderContainer container = _container(source);
      container.listen(customersControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      expect(container.read(customersControllerProvider).items, hasLength(20));
      expect(container.read(customersControllerProvider).total, 25);
      expect(container.read(customersControllerProvider).hasMore, isTrue);

      await container.read(customersControllerProvider.notifier).loadMore();

      expect(container.read(customersControllerProvider).items, hasLength(25));
      expect(container.read(customersControllerProvider).hasMore, isFalse);
      expect(source.lastOffset, 20);
    });

    test('a new search restarts at the first page and sends the term', () async {
      final _FakeCustomers source = _FakeCustomers();
      final ProviderContainer container = _container(source);
      container.listen(customersControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      container.read(customersControllerProvider.notifier).search('  ACME ');
      await Future<void>.delayed(Duration.zero);

      expect(source.lastSearch, 'ACME');
      expect(source.lastOffset, 0);
      expect(container.read(customersControllerProvider).query.search, 'ACME');
    });

    test('the chips become one request with the status and the type', () async {
      final _FakeCustomers source = _FakeCustomers();
      final ProviderContainer container = _container(source);
      container.listen(customersControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      container.read(customersControllerProvider.notifier).applyFilters(<String>{
        'status:PENDING_APPROVAL',
        'type:RETAIL',
      });

      expect(source.lastStatus, CustomerStatus.pendingApproval);
      expect(source.lastType, CustomerType.retail);
      expect(source.lastIncludeMerged, isFalse);
    });

    test('a 403 is the forbidden state, not an error with a retry', () async {
      final _FakeCustomers source = _FakeCustomers(
        failure: const ForbiddenFailure(message: 'no sales:read'),
      );
      final ProviderContainer container = _container(source);
      container.listen(customersControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      expect(container.read(customersControllerProvider).forbidden, isTrue);
      expect(container.read(customersControllerProvider).errorMessage, isNull);
    });

    test('a failed next page keeps the rows and reports through the footer', () async {
      final _FakeCustomers source = _FakeCustomers(
        rows: <Map<String, Object?>>[
          for (int i = 0; i < 25; i++) customerBody(id: 'c-$i', code: 'C-$i'),
        ],
        loadMoreFailure: const ServerFailure(message: 'The next page did not load.'),
      );
      final ProviderContainer container = _container(source);
      container.listen(customersControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      await container.read(customersControllerProvider.notifier).loadMore();

      final CustomersState state = container.read(customersControllerProvider);
      expect(state.items, hasLength(20));
      expect(state.failure, isNull);
      expect(state.moreFailure, isNotNull);
      expect(state.footerErrorMessage, 'The next page did not load.');
      expect(state.hasMore, isTrue);
    });
  });

  group('CustomersScreen', () {
    testWidgets('renders a row per customer and opens the detail', (tester) async {
      final _FakeCustomers source = _FakeCustomers(
        rows: <Map<String, Object?>>[
          customerBody(id: 'c-1', code: 'C-1', name: 'ACME Trading'),
          customerBody(id: 'c-2', code: 'C-2', name: 'Baraka Market', status: 'PENDING_APPROVAL'),
        ],
      );
      await _pumpCustomers(tester, source);

      expect(find.text('Customers'), findsOneWidget);
      expect(find.text('ACME Trading'), findsOneWidget);
      expect(find.text('Baraka Market'), findsOneWidget);
      expect(find.text('Pending approval'), findsWidgets);

      await tester.tap(find.text('ACME Trading'));
      await tester.pumpAndSettle();

      expect(find.textContaining('1,250,000'), findsOneWidget);
      expect(find.text('30 days'), findsOneWidget);
      expect(find.byKey(const Key('customer_orders')), findsOneWidget);
    });

    testWidgets('a queue deep link applies the status to the first read', (tester) async {
      final _FakeCustomers source = _FakeCustomers();
      await _pumpCustomers(tester, source, initialLocation: '/sales?status=PENDING_APPROVAL');

      expect(source.lastStatus, CustomerStatus.pendingApproval);
      expect(source.calls, 1, reason: 'the route filter must not cause a second read');
    });

    testWidgets('a later deep link re-reads with the new status', (tester) async {
      final _FakeCustomers source = _FakeCustomers();
      final GoRouter router = await _pumpCustomers(tester, source);
      expect(source.lastStatus, isNull);

      router.go('/sales?status=BLOCKED');
      await tester.pumpAndSettle();

      expect(source.lastStatus, CustomerStatus.blocked);
      expect(source.lastOffset, 0);
    });

    testWidgets('an order status in the query is ignored by the customers list', (tester) async {
      final _FakeCustomers source = _FakeCustomers();
      await _pumpCustomers(tester, source, initialLocation: '/sales?status=REQUESTED');

      expect(source.lastStatus, isNull);
      expect(find.text('ACME Trading'), findsOneWidget);
    });

    testWidgets('an empty page explains what to change', (tester) async {
      await _pumpCustomers(tester, _FakeCustomers(rows: <Map<String, Object?>>[]));

      expect(find.text('No customers'), findsOneWidget);
    });

    testWidgets('the list without sales:read says it is not allowed', (tester) async {
      await _pumpCustomers(tester, _FakeCustomers(), permissions: const <String>['inventory:read']);

      expect(find.text('ACME Trading'), findsNothing);
    });
  });

  group('S2.2 customer writes', () {
    test('a create omits an empty field and an update sends null to clear it', () {
      const CustomerWrite write = CustomerWrite(
        code: 'C-9',
        type: CustomerType.retail,
        name: 'Nour',
      );

      expect(write.toJson(includeNulls: false), isNot(contains('phone')));
      expect(write.toJson(includeNulls: true)['phone'], isNull);
    });

    testWidgets('the detail offers the writes only with sales:write', (tester) async {
      final _FakeCustomers source = _FakeCustomers();
      await _pumpCustomers(tester, source, initialLocation: '/sales/customers/c-1');
      expect(find.byKey(const Key('customer_actions')), findsNothing);

      await _pumpCustomers(
        tester,
        source,
        initialLocation: '/sales/customers/c-1',
        permissions: const <String>['sales:read', 'sales:write'],
      );

      expect(find.byKey(const Key('customer_actions')), findsOneWidget);
    });

    testWidgets('an invalid code stops the create before the request', (tester) async {
      final _FakeCustomers source = _FakeCustomers();
      await _pumpCustomers(
        tester,
        source,
        permissions: const <String>['sales:read', 'sales:write'],
      );

      await tester.tap(find.byKey(const Key('customer_new')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('customer_code')), 'bad code!');
      await tester.enterText(find.byKey(const Key('customer_name')), 'Nour Trading');
      await tester.dragUntilVisible(
        find.byKey(const Key('customer_save')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('customer_save')));
      await tester.pumpAndSettle();

      expect(source.lastCreate, isNull);
      expect(find.text('1 to 20 letters, digits, dot, dash or underscore'), findsOneWidget);
    });

    testWidgets('a valid create posts once and carries an idempotency key', (tester) async {
      final _FakeCustomers source = _FakeCustomers();
      await _pumpCustomers(
        tester,
        source,
        permissions: const <String>['sales:read', 'sales:write'],
      );

      await tester.tap(find.byKey(const Key('customer_new')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('customer_code')), 'C-77');
      await tester.enterText(find.byKey(const Key('customer_name')), 'Nour Trading');
      await tester.dragUntilVisible(
        find.byKey(const Key('customer_save')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('customer_save')));
      await tester.pumpAndSettle();

      expect(source.lastCreate?.code, 'C-77');
      expect(source.lastCreate?.name, 'Nour Trading');
      expect(source.keys, hasLength(1));
      expect(source.keys.single, isNotEmpty);
    });

    testWidgets('approve sends the type and the locale', (tester) async {
      final _FakeCustomers source = _FakeCustomers(
        rows: <Map<String, Object?>>[customerBody(status: 'PENDING_APPROVAL')],
      );
      await _pumpCustomers(
        tester,
        source,
        initialLocation: '/sales/customers/c-1',
        permissions: const <String>['sales:read', 'sales:write'],
      );

      await tester.tap(find.byKey(const Key('customer_actions')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Approve'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('customer_approve_confirm')));
      await tester.pumpAndSettle();

      expect(source.lastApproveType, CustomerType.wholesale);
      expect(source.lastApproveLocale, 'ar');
      expect(source.keys, hasLength(1));
    });

    testWidgets('merge needs the survivor and its typed code', (tester) async {
      final _FakeCustomers source = _FakeCustomers(
        rows: <Map<String, Object?>>[
          customerBody(id: 'c-1', code: 'C-1', name: 'ACME Trading'),
          customerBody(id: 'c-2', code: 'C-2', name: 'Baraka Market'),
        ],
      );
      await _pumpCustomers(
        tester,
        source,
        initialLocation: '/sales/customers/c-1',
        permissions: const <String>['sales:read', 'sales:write'],
      );

      await tester.tap(find.byKey(const Key('customer_actions')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Merge'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('customer_merge_search')), 'Baraka');
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Baraka Market'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('customer_merge_confirm')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('customer_merge_code')), 'C-2');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('customer_merge_confirm')));
      await tester.tap(find.byKey(const Key('customer_merge_confirm')));
      await tester.pumpAndSettle();

      expect(source.lastMergeInto, 'c-2');
    });
  });
}
