import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/features/sales/application/customers_controller.dart';
import 'package:bkdash_staff/features/sales/application/orders_controller.dart';
import 'package:bkdash_staff/features/sales/application/price_lists_controller.dart';
import 'package:bkdash_staff/features/sales/data/catalogue_repository.dart';
import 'package:bkdash_staff/features/sales/data/customers_repository.dart';
import 'package:bkdash_staff/features/sales/data/orders_repository.dart';
import 'package:bkdash_staff/features/sales/domain/catalogue_item.dart';
import 'package:bkdash_staff/features/sales/domain/customer.dart';
import 'package:bkdash_staff/features/sales/domain/sales_order.dart';
import 'package:bkdash_staff/features/sales/domain/statement.dart';
import 'package:bkdash_staff/features/sales/presentation/order_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/staff_harness.dart';

Map<String, Object?> _customerBody() => <String, Object?>{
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

final class _Customers implements CustomersSource {
  int calls = 0;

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
    return CustomerPage.fromJson(<String, Object?>{
      'customers': <Object?>[_customerBody()],
      'total': 1,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<Customer> get(String customerId) async => Customer.fromJson(_customerBody());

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

final class _Catalogue implements CatalogueSource {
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

final class _Orders implements OrdersSource {
  SalesDocumentDraft? lastDraft;
  final List<String> keys = <String>[];

  @override
  Future<OrderPage> list({
    String? search,
    OrderStatus? status,
    OrderSource? source,
    String? customerId,
    int limit = 20,
    int offset = 0,
  }) async => throw UnimplementedError();

  @override
  Future<SalesOrder> get(String orderId) async => throw UnimplementedError();

  @override
  Future<SalesOrder> create(SalesDocumentDraft draft, {required String idempotencyKey}) async {
    lastDraft = draft;
    keys.add(idempotencyKey);
    return SalesOrder.fromJson(<String, Object?>{
      'orderId': 'o-9',
      'orderNo': 'SO-9',
      'customerId': draft.customerId,
      'status': 'DRAFT',
      'source': 'STAFF',
      'reservationStatus': 'PENDING',
      'currency': draft.currency,
      'fxRate': '1',
      'orderDate': '2026-01-02',
      'requestedDeliveryDate': null,
      'deliveryMethod': draft.deliveryMethod.wireName,
      'deliveryAddress': null,
      'deliveryContactName': null,
      'deliveryContactPhone': null,
      'deliveryFee': '0',
      'subtotal': '72000',
      'discountAmount': '0',
      'taxAmount': '0',
      'total': '72000',
      'totalBase': '72000',
      'customerNote': draft.customerNote,
      'internalNote': null,
      'rejectReason': null,
      'version': 1,
      'lines': <Object?>[],
    });
  }

  @override
  Future<SalesOrder> confirm(String orderId, {required String idempotencyKey}) =>
      throw UnimplementedError();

  @override
  Future<SalesOrder> reject(
    String orderId, {
    required String reason,
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<SalesOrder> cancel(
    String orderId, {
    required String reason,
    required String idempotencyKey,
  }) => throw UnimplementedError();
}

Future<void> _pump(WidgetTester tester, _Orders orders, {List<String>? permissions}) async {
  final AuthModule module = staffAuthModule(
    session: staffSession(permissions: permissions ?? const <String>['sales:read', 'sales:write']),
  );
  addTearDown(module.dispose);
  await module.controller.restore();

  final GoRouter router = GoRouter(
    initialLocation: '/sales/orders/new',
    routes: <RouteBase>[
      GoRoute(path: '/sales/orders/new', builder: (context, state) => const OrderFormScreen()),
      GoRoute(
        path: '/sales/orders/:orderId',
        builder: (context, state) =>
            Scaffold(body: Text('order ${state.pathParameters['orderId']}')),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        authModuleProvider.overrideWithValue(module),
        ordersRepositoryProvider.overrideWithValue(orders),
        customersRepositoryProvider.overrideWithValue(_Customers()),
        catalogueRepositoryProvider.overrideWithValue(_Catalogue()),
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
  testWidgets('an empty form refuses to post a draft', (tester) async {
    final _Orders orders = _Orders();
    await _pump(tester, orders);

    await tester.scrollUntilVisible(
      find.byKey(const Key('order_save')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('order_save')));
    await tester.pumpAndSettle();

    expect(orders.keys, isEmpty);
    expect(find.textContaining('customer'), findsWidgets);
  });

  testWidgets('a customer, a line and a currency make one draft', (tester) async {
    final _Orders orders = _Orders();
    await _pump(tester, orders);

    await tester.enterText(find.byKey(const Key('order_customer_search')), 'ACM');
    await tester.tap(find.text('Search').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('order_customer_c-1')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('order_add_line')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('order_add_line')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('order_item_search')), 'CEM');
    await tester.tap(find.text('Search').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('order_item_i-1')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('order_note')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byKey(const Key('order_note')), 'call before delivery');
    await tester.scrollUntilVisible(
      find.byKey(const Key('order_save')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('order_save')));
    await tester.pumpAndSettle();

    expect(orders.keys, hasLength(1));
    expect(orders.lastDraft?.customerId, 'c-1');
    expect(orders.lastDraft?.lines.single.itemId, 'i-1');
    expect(orders.lastDraft?.customerNote, 'call before delivery');
    expect(find.text('order o-9'), findsOneWidget);
  });
}
