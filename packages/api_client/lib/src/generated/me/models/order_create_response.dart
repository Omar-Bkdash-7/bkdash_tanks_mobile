import 'order_create_response_order.dart';

class OrderCreateResponse {
  const OrderCreateResponse({required this.order});

  factory OrderCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return OrderCreateResponse(
      order: OrderCreateResponseOrder.fromJson(json["order"] as Map<String, Object?>),
    );
  }

  final OrderCreateResponseOrder order;

  static const _knownKeys = <String>{"order"};

  Map<String, Object?> toJson() => {"order": this.order.toJson()};
}
