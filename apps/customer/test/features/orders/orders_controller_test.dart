import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_customer/features/orders/application/order_providers.dart';
import 'package:bkdash_customer/features/orders/application/orders_controller.dart';
import 'package:bkdash_customer/features/orders/data/order_repository.dart';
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
}
