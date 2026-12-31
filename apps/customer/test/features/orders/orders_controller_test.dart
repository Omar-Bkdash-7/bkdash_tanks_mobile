import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_customer/features/orders/application/order_providers.dart';
import 'package:bkdash_customer/features/orders/application/orders_controller.dart';
import 'package:bkdash_customer/features/orders/data/order_repository.dart';
import 'package:bkdash_customer/features/orders/domain/customer_order.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/order_fixture.dart';

void main() {
  late MockDioAdapter adapter;

  ProviderContainer makeContainer(DioResponder responder) {
    adapter = MockDioAdapter(responder);
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = adapter;
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        orderRepositoryProvider.overrideWithValue(OrderRepository(MeClient(dio))),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Map<String, Object?> page(List<Map<String, Object?>> orders, {int total = 3, int offset = 0}) {
    return <String, Object?>{
      'orders': orders,
      'total': total,
      'limit': OrdersController.pageSize,
      'offset': offset,
    };
  }

  test('loadMore sends the offset and drops a repeated row', () async {
    final ProviderContainer container = makeContainer((request) async {
      final int offset = int.parse('${request.queryParameters['offset'] ?? 0}');
      if (offset == 0) {
        return jsonResponse(
          page(<Map<String, Object?>>[
            orderJson(orderId: 'order-1', orderNo: 'SO-0001'),
            orderJson(orderId: 'order-2', orderNo: 'SO-0002'),
          ]),
        );
      }
      return jsonResponse(
        page(<Map<String, Object?>>[
          // The gateway may repeat a row when another order lands between the
          // two pages; the list must not show it twice.
          orderJson(orderId: 'order-2', orderNo: 'SO-0002'),
          orderJson(orderId: 'order-3', orderNo: 'SO-0003'),
        ], offset: offset),
      );
    });

    container.read(ordersControllerProvider);
    await pumpEventQueue();
    expect(container.read(ordersControllerProvider).orders, hasLength(2));

    await container.read(ordersControllerProvider.notifier).loadMore();

    final OrdersState state = container.read(ordersControllerProvider);
    expect(state.orders.map((order) => order.orderId), <String>['order-1', 'order-2', 'order-3']);
    expect(state.hasMore, isFalse);
    expect('${adapter.requests.last.queryParameters['offset']}', '2');
  });

  test('a status chip is part of the request', () async {
    final ProviderContainer container = makeContainer(
      (request) async =>
          jsonResponse(page(<Map<String, Object?>>[orderJson(status: 'CONFIRMED')], total: 1)),
    );

    container.read(ordersControllerProvider);
    await pumpEventQueue();
    expect(adapter.requests.single.queryParameters.containsKey('status'), isFalse);

    container.read(ordersStatusFilterProvider.notifier).select('CONFIRMED');
    container.read(ordersControllerProvider);
    await pumpEventQueue();

    expect(adapter.requests.last.queryParameters['status'], 'CONFIRMED');
    expect(container.read(ordersControllerProvider).status, 'CONFIRMED');
  });

  test('multiple statuses read past unfiltered pages to reach matching rows', () async {
    final ProviderContainer container = makeContainer((request) async {
      final int offset = int.parse('${request.queryParameters['offset'] ?? 0}');
      if (offset == 0) {
        return jsonResponse(
          page(
            <Map<String, Object?>>[
              for (var index = 0; index < 20; index++)
                orderJson(
                  orderId: 'other-$index',
                  orderNo: 'SO-${index.toString().padLeft(4, '0')}',
                  status: 'CONFIRMED',
                ),
            ],
            total: 22,
            offset: 0,
          ),
        );
      }
      return jsonResponse(
        page(
          <Map<String, Object?>>[
            orderJson(orderId: 'match-1', orderNo: 'SO-0021', status: 'CANCELLED'),
            orderJson(orderId: 'match-2', orderNo: 'SO-0022', status: 'REJECTED'),
          ],
          total: 22,
          offset: 20,
        ),
      );
    });

    container.read(ordersStatusFilterProvider.notifier).setAll(<String>{'CANCELLED', 'REJECTED'});
    container.read(ordersControllerProvider);
    await pumpEventQueue();

    final OrdersState state = container.read(ordersControllerProvider);
    expect(state.orders.map((order) => order.orderId), <String>['match-1', 'match-2']);
    expect(state.fetched, 22);
    expect(state.hasMore, isFalse);
    expect(adapter.requests, hasLength(2));
    expect(
      adapter.requests.every((request) => !request.queryParameters.containsKey('status')),
      isTrue,
    );
    expect(adapter.requests.map((request) => '${request.queryParameters['offset']}'), <String>[
      '0',
      '20',
    ]);
  });

  test('loadMore keeps paging past unfiltered pages with no matches', () async {
    final ProviderContainer container = makeContainer((request) async {
      final int offset = int.parse('${request.queryParameters['offset'] ?? 0}');
      if (offset == 0) {
        return jsonResponse(
          page(
            <Map<String, Object?>>[
              orderJson(orderId: 'match-1', orderNo: 'SO-0001', status: 'CANCELLED'),
              for (var index = 1; index < 20; index++)
                orderJson(
                  orderId: 'other-$index',
                  orderNo: 'SO-${index.toString().padLeft(4, '0')}',
                  status: 'CONFIRMED',
                ),
            ],
            total: 43,
            offset: 0,
          ),
        );
      }
      if (offset == 20) {
        return jsonResponse(
          page(
            <Map<String, Object?>>[
              for (var index = 20; index < 40; index++)
                orderJson(
                  orderId: 'other-$index',
                  orderNo: 'SO-${index.toString().padLeft(4, '0')}',
                  status: 'CONFIRMED',
                ),
            ],
            total: 43,
            offset: 20,
          ),
        );
      }
      return jsonResponse(
        page(
          <Map<String, Object?>>[
            orderJson(orderId: 'match-2', orderNo: 'SO-0041', status: 'CANCELLED'),
            orderJson(orderId: 'match-3', orderNo: 'SO-0042', status: 'REJECTED'),
            orderJson(orderId: 'match-4', orderNo: 'SO-0043', status: 'REJECTED'),
          ],
          total: 43,
          offset: 40,
        ),
      );
    });

    container.read(ordersStatusFilterProvider.notifier).setAll(<String>{'CANCELLED', 'REJECTED'});
    container.read(ordersControllerProvider);
    await pumpEventQueue();

    OrdersState state = container.read(ordersControllerProvider);
    expect(state.orders.map((order) => order.orderId), <String>['match-1']);
    expect(state.fetched, 20);
    expect(state.hasMore, isTrue);

    await container.read(ordersControllerProvider.notifier).loadMore();

    state = container.read(ordersControllerProvider);
    expect(state.orders.map((order) => order.orderId), <String>[
      'match-1',
      'match-2',
      'match-3',
      'match-4',
    ]);
    expect(state.fetched, 43);
    expect(state.hasMore, isFalse);
    expect(adapter.requests.map((request) => '${request.queryParameters['offset']}'), <String>[
      '0',
      '20',
      '40',
    ]);
  });

  test('re-sending the same status selection does not re-read the list', () async {
    final ProviderContainer container = makeContainer(
      (request) async =>
          jsonResponse(page(<Map<String, Object?>>[orderJson(status: 'CONFIRMED')], total: 1)),
    );

    container.read(ordersControllerProvider);
    await pumpEventQueue();
    final int before = adapter.requests.length;

    container.read(ordersStatusFilterProvider.notifier).setAll(<String>{'CONFIRMED'});
    container.read(ordersControllerProvider);
    await pumpEventQueue();
    final int afterFirst = adapter.requests.length;
    final OrdersState stateAfterFirst = container.read(ordersControllerProvider);
    expect(afterFirst, before + 1);

    container.read(ordersStatusFilterProvider.notifier).setAll(<String>{'CONFIRMED'});
    container.read(ordersControllerProvider);
    await pumpEventQueue();
    expect(adapter.requests, hasLength(afterFirst));
    expect(identical(container.read(ordersControllerProvider), stateAfterFirst), isTrue);
  });

  test('hasNonTerminal accounts for a selected non-terminal status on later pages', () {
    final CustomerOrder cancelled = CustomerOrder.fromJson(
      orderJson(orderId: 'order-1', status: 'CANCELLED'),
    );

    expect(
      OrdersState(
        orders: <CustomerOrder>[cancelled],
        total: 22,
        fetched: 20,
        statuses: const <String>{'CANCELLED', 'REQUESTED'},
      ).hasNonTerminal,
      isTrue,
    );
    expect(
      OrdersState(
        orders: <CustomerOrder>[cancelled],
        total: 22,
        fetched: 22,
        statuses: const <String>{'CANCELLED', 'REQUESTED'},
      ).hasNonTerminal,
      isFalse,
    );
    expect(
      OrdersState(
        orders: <CustomerOrder>[cancelled],
        total: 22,
        fetched: 20,
        statuses: const <String>{'CANCELLED', 'REJECTED'},
      ).hasNonTerminal,
      isFalse,
    );
    // With no status selected the unfiltered list can still hold a
    // non-terminal order on a page not read yet.
    expect(
      OrdersState(orders: <CustomerOrder>[cancelled], total: 22, fetched: 20).hasNonTerminal,
      isTrue,
    );
    expect(
      OrdersState(orders: <CustomerOrder>[cancelled], total: 22, fetched: 22).hasNonTerminal,
      isFalse,
    );
  });
}
