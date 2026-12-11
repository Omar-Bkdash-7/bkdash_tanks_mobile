import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/features/sales/application/orders_controller.dart';
import 'package:bkdash_staff/features/sales/data/orders_repository.dart';
import 'package:bkdash_staff/features/sales/domain/sales_order.dart';
import 'package:bkdash_staff/features/sales/presentation/order_detail_screen.dart';
import 'package:bkdash_staff/features/sales/presentation/orders_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/staff_harness.dart';

/// One order in the contract's shape.
Map<String, Object?> orderBody({
  String id = 'o-1',
  String no = 'SO-1',
  String status = 'REQUESTED',
  String source = 'CUSTOMER_APP',
  String reservation = 'PENDING',
}) => <String, Object?>{
  'orderId': id,
  'orderNo': no,
  'customerId': 'c-1',
  'status': status,
  'source': source,
  'reservationStatus': reservation,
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

final class _FakeOrders implements OrdersSource {
  _FakeOrders({List<Map<String, Object?>>? rows})
    : rows = rows ?? <Map<String, Object?>>[orderBody()];

  final List<Map<String, Object?>> rows;

  final List<String> keys = <String>[];
  String? lastRejectReason;
  String? lastCancelReason;
  OrderStatus? lastStatus;
  OrderSource? lastSource;
  String? lastCustomerId;
  int calls = 0;

  @override
  Future<OrderPage> list({
    String? search,
    OrderStatus? status,
    OrderSource? source,
    String? customerId,
    int limit = 20,
    int offset = 0,
  }) async {
    calls++;
    lastStatus = status;
    lastSource = source;
    lastCustomerId = customerId;
    return OrderPage.fromJson(<String, Object?>{
      'orders': rows.skip(offset).take(limit).toList(),
      'total': rows.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<SalesOrder> get(String orderId) async => SalesOrder.fromJson(rows.first);

  @override
  Future<SalesOrder> create(SalesDocumentDraft draft, {required String idempotencyKey}) async {
    keys.add(idempotencyKey);
    return SalesOrder.fromJson(<String, Object?>{
      ...rows.first,
      'status': 'DRAFT',
      'source': 'STAFF',
    });
  }

  @override
  Future<SalesOrder> confirm(String orderId, {required String idempotencyKey}) async {
    keys.add(idempotencyKey);
    final Map<String, Object?> confirmed = <String, Object?>{...rows.first, 'status': 'CONFIRMED'};
    rows[0] = confirmed;
    return SalesOrder.fromJson(confirmed);
  }

  @override
  Future<SalesOrder> reject(
    String orderId, {
    required String reason,
    required String idempotencyKey,
  }) async {
    lastRejectReason = reason;
    keys.add(idempotencyKey);
    return SalesOrder.fromJson(<String, Object?>{
      ...rows.first,
      'status': 'REJECTED',
      'rejectReason': reason,
    });
  }

  @override
  Future<SalesOrder> cancel(
    String orderId, {
    required String reason,
    required String idempotencyKey,
  }) async {
    lastCancelReason = reason;
    keys.add(idempotencyKey);
    return SalesOrder.fromJson(<String, Object?>{...rows.first, 'status': 'CANCELLED'});
  }
}

ProviderContainer _container(_FakeOrders source) {
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[ordersRepositoryProvider.overrideWithValue(source)],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> _pumpOrders(
  WidgetTester tester,
  _FakeOrders source, {
  String initialLocation = '/sales/orders',
  List<String> permissions = const <String>['sales:read', 'sales:write'],
}) async {
  final AuthModule module = staffAuthModule(session: staffSession(permissions: permissions));
  addTearDown(module.dispose);
  await module.controller.restore();

  final GoRouter router = GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: '/sales/orders',
        builder: (context, state) =>
            OrdersScreen(customerId: state.uri.queryParameters['customerId']),
        routes: <RouteBase>[
          GoRoute(
            path: ':orderId',
            builder: (context, state) =>
                OrderDetailScreen(orderId: state.pathParameters['orderId']!),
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
        ordersRepositoryProvider.overrideWithValue(source),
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
  group('SalesOrder', () {
    test('the state matrix decides which actions render', () {
      final SalesOrder requested = SalesOrder.fromJson(orderBody());
      final SalesOrder draft = SalesOrder.fromJson(orderBody(status: 'DRAFT', source: 'STAFF'));
      final SalesOrder confirmed = SalesOrder.fromJson(orderBody(status: 'CONFIRMED'));
      final SalesOrder invoiced = SalesOrder.fromJson(orderBody(status: 'INVOICED'));

      expect(requested.availableActions, <OrderAction>[
        OrderAction.confirm,
        OrderAction.cancel,
        OrderAction.reject,
      ]);
      expect(requested.isCustomerApp, isTrue);
      expect(draft.availableActions, <OrderAction>[OrderAction.confirm, OrderAction.cancel]);
      expect(confirmed.availableActions, <OrderAction>[OrderAction.cancel]);
      expect(invoiced.availableActions, isEmpty);
    });

    test('an unknown status fails loudly', () {
      expect(() => SalesOrder.fromJson(orderBody(status: 'SHIPPED')), throwsFormatException);
    });
  });

  group('OrdersController', () {
    test('the chips become one request with the status and the source', () async {
      final _FakeOrders source = _FakeOrders();
      final ProviderContainer container = _container(source);
      container.listen(ordersControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      container.read(ordersControllerProvider.notifier).applyFilters(<String>{
        'status:REQUESTED',
        'source:CUSTOMER_APP',
      });
      await Future<void>.delayed(Duration.zero);

      expect(source.lastStatus, OrderStatus.requested);
      expect(source.lastSource, OrderSource.customerApp);
    });

    test('entering without a customer clears the scope a previous visit left', () async {
      final _FakeOrders source = _FakeOrders();
      final ProviderContainer container = _container(source);
      container.listen(ordersControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      container.read(ordersControllerProvider.notifier).applyCustomer('c-7');
      await Future<void>.delayed(Duration.zero);
      expect(source.lastCustomerId, 'c-7');

      container.read(ordersControllerProvider.notifier).applyCustomer(null);
      await Future<void>.delayed(Duration.zero);

      expect(source.lastCustomerId, isNull);
    });
  });

  group('OrderDetailScreen', () {
    testWidgets('confirm sends one key and shows the new status', (tester) async {
      final _FakeOrders source = _FakeOrders();
      await _pumpOrders(tester, source, initialLocation: '/sales/orders/o-1');

      await tester.dragUntilVisible(
        find.byKey(const Key('order_confirm')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('order_confirm')));
      await tester.pumpAndSettle();

      expect(source.keys, hasLength(1));
      expect(find.text('Order confirmed'), findsOneWidget);

      // The status chip is at the top of the list, which the drag scrolled away.
      await tester.drag(find.byType(ListView), const Offset(0, 900));
      await tester.pumpAndSettle();
      expect(find.text('Confirmed'), findsOneWidget);
    });

    testWidgets('reject needs a reason before it is sent', (tester) async {
      final _FakeOrders source = _FakeOrders();
      await _pumpOrders(tester, source, initialLocation: '/sales/orders/o-1');

      await tester.dragUntilVisible(
        find.byKey(const Key('order_reject')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('order_reject')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'no stock today');
      await tester.tap(find.text('Reject').last);
      await tester.pumpAndSettle();

      expect(source.lastRejectReason, 'no stock today');
      expect(source.keys, hasLength(1));
    });

    testWidgets('a customer-app order is flagged in the list', (tester) async {
      await _pumpOrders(tester, _FakeOrders());

      expect(find.text('SO-1'), findsOneWidget);
      expect(find.text('Requested'), findsWidgets);
      expect(find.textContaining('From the customer app'), findsOneWidget);
    });
  });
}
