import 'dart:convert';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_customer/features/cart/application/cart_controller.dart';
import 'package:bkdash_customer/features/cart/domain/cart_line.dart';
import 'package:bkdash_customer/features/catalogue/application/catalogue_providers.dart';
import 'package:bkdash_customer/features/catalogue/domain/catalog_item.dart';
import 'package:bkdash_customer/features/orders/application/checkout_controller.dart';
import 'package:bkdash_customer/features/orders/application/order_providers.dart';
import 'package:bkdash_customer/features/orders/data/order_repository.dart';
import 'package:bkdash_customer/features/orders/domain/checkout_draft.dart';
import 'package:bkdash_customer/features/orders/domain/customer_order.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/memory_cart_store.dart';
import '../../support/order_fixture.dart';
import '../catalogue/catalogue_fixture.dart';

void main() {
  late MockDioAdapter adapter;
  late ProviderContainer container;

  CheckoutDraft draft({String quantity = '2'}) => CheckoutDraft(
    currency: 'SYP',
    method: FulfilmentMethod.pickup,
    requestedDate: null,
    lines: <({String itemId, String quantity})>[(itemId: 'item-1', quantity: quantity)],
  );

  ProviderContainer makeContainer(DioResponder responder) {
    adapter = MockDioAdapter(responder);
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = adapter;
    final ProviderContainer result = ProviderContainer(
      overrides: <Override>[
        orderRepositoryProvider.overrideWithValue(OrderRepository(MeClient(dio))),
        catalogueCacheInvalidatorProvider.overrideWithValue(() async {}),
        cartOwnerProvider.overrideWithValue('user-1'),
        cartStoreProvider.overrideWithValue(MemoryCartStore()),
      ],
    );
    addTearDown(result.dispose);
    return result;
  }

  test('only the whitelisted body reaches the wire', () async {
    container = makeContainer(
      (request) async => jsonResponse(orderResponseJson(), statusCode: 201),
    );
    final cart = container.read(cartControllerProvider.notifier);
    cart.add(catalogItem(), Quantity.parse('2'));

    await container.read(checkoutControllerProvider.notifier).submit(draft());

    final RequestOptions sent = adapter.requests.single;
    expect(sent.path, '/v1/me/orders');
    expect(sent.method, 'POST');
    expect(sent.headers.containsKey('Idempotency-Key'), isTrue);

    final Map<String, Object?> body = jsonDecode(sent.data as String) as Map<String, Object?>;
    expect(body.keys.toSet(), <String>{'currency', 'deliveryMethod', 'lines'});
    expect(body['lines'], <Map<String, Object?>>[
      <String, Object?>{'itemId': 'item-1', 'quantity': '2'},
    ]);
  });

  test('a 201 clears the cart and returns the order', () async {
    container = makeContainer(
      (request) async => jsonResponse(orderResponseJson(), statusCode: 201),
    );
    container.read(cartControllerProvider.notifier).add(catalogItem(), Quantity.parse('2'));

    final CustomerOrder? order = await container
        .read(checkoutControllerProvider.notifier)
        .submit(draft());

    expect(order, isNotNull);
    expect(order!.orderId, 'order-1');
    expect(container.read(cartControllerProvider).lines, isEmpty);
  });

  test('a 201 in the converted currency clears the repriced cart', () async {
    container = makeContainer(
      (request) async =>
          jsonResponse(<String, Object?>{'order': orderJson(currency: 'USD')}, statusCode: 201),
    );
    final cart = container.read(cartControllerProvider.notifier);
    final CatalogItem usd = catalogItem(
      currency: 'USD',
      unitPrice: '1.00',
      tiers: <CatalogTier>[
        CatalogTier(minQty: Quantity.parse('1'), unitPrice: UnitPrice.parse('1.00', 'USD')),
      ],
    );
    cart.add(catalogItem(), Quantity.parse('2'));
    cart.applyRevalidation('USD', <CartLine>[CartLine.of(usd, Quantity.parse('2'))]);

    final CustomerOrder? order = await container
        .read(checkoutControllerProvider.notifier)
        .submit(
          CheckoutDraft(
            currency: 'USD',
            method: FulfilmentMethod.pickup,
            requestedDate: null,
            lines: <({String itemId, String quantity})>[(itemId: 'item-1', quantity: '2')],
          ),
        );

    expect(order, isNotNull);
    expect(container.read(cartControllerProvider).lines, isEmpty);
  });

  test('a failure keeps the cart and a retry reuses the same key', () async {
    var calls = 0;
    container = makeContainer((request) async {
      calls++;
      if (calls == 1) {
        return jsonResponse(<String, Object?>{
          'code': 'internal_error',
          'message': 'the server failed',
        }, statusCode: 500);
      }
      return jsonResponse(orderResponseJson(), statusCode: 201);
    });

    container.read(cartControllerProvider.notifier).add(catalogItem(), Quantity.parse('2'));
    final controller = container.read(checkoutControllerProvider.notifier);

    final CustomerOrder? first = await controller.submit(draft());
    expect(first, isNull);
    expect(container.read(cartControllerProvider).lines, hasLength(1));
    expect(container.read(checkoutControllerProvider).failure, isNotNull);

    final CustomerOrder? second = await controller.submit(draft());
    expect(second, isNotNull);

    final List<RequestOptions> requests = adapter.requests;
    expect(requests, hasLength(2));
    final Object? firstKey = requests[0].headers['Idempotency-Key'];
    final Object? secondKey = requests[1].headers['Idempotency-Key'];
    expect(firstKey, isNotNull);
    expect(secondKey, firstKey, reason: 'a retry of the same intent reuses its key');
  });

  test('a changed draft is a new intent with a new key', () async {
    container = makeContainer((request) async {
      return jsonResponse(<String, Object?>{'code': 'internal_error'}, statusCode: 500);
    });
    final controller = container.read(checkoutControllerProvider.notifier);

    await controller.submit(draft(quantity: '2'));
    await controller.submit(draft(quantity: '3'));

    expect(
      adapter.requests[0].headers['Idempotency-Key'],
      isNot(adapter.requests[1].headers['Idempotency-Key']),
    );
  });
}
