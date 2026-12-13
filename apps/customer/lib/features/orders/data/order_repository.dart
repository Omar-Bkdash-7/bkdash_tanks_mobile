import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart' show CancelToken;

import '../domain/checkout_draft.dart';
import '../domain/customer_order.dart';

/// The one reader and writer of `/v1/me/orders`.
///
/// The generated client knows the routes and the transport maps failures to
/// [AppFailure]s. This repository builds the request body from the draft's
/// whitelist and turns the wire rows into the app's entities.
final class OrderRepository {
  OrderRepository(this._client);

  final MeClient _client;

  /// Places an order and returns it.
  ///
  /// The body is built by [CheckoutDraft.toRequestBody] and read back through
  /// the generated model's strict `fromJson`, which refuses an unexpected
  /// property: a price or an internal note added to the map would fail here
  /// rather than reach the gateway.
  Future<CustomerOrder> create(CheckoutDraft draft, {required String idempotencyKey}) async {
    final body = MeControllerCreateOrderRequest.fromJson(draft.toRequestBody());
    final response = await _client.meControllerCreateOrder(
      idempotencyKey: idempotencyKey,
      // The generated client puts the key on the header; the app's
      // `IdempotencyInterceptor` validates the intent on `Options.extra` and
      // would reject a POST that carried only the header.
      extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
      body: body,
    );
    return CustomerOrder.fromJson(response.order.toJson());
  }

  /// One page of the customer's own orders.
  Future<OrdersPage> list({
    int offset = 0,
    int limit = 20,
    String? search,
    String? status,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.meControllerOrders(
      offset: offset,
      limit: limit,
      search: search == null || search.trim().isEmpty ? null : search.trim(),
      status: status == null ? null : MeControllerOrdersStatus.fromJson(status),
      cancelToken: cancelToken,
    );
    return OrdersPage.fromJson(response.toJson());
  }

  /// One order; another customer's id is `404 not_found`.
  Future<CustomerOrder> byId(String orderId) async {
    final response = await _client.meControllerOrder(orderId: orderId);
    return CustomerOrder.fromJson(response.order.toJson());
  }
}
