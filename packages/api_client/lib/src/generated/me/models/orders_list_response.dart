import 'orders_list_response_orders_item.dart';

class OrdersListResponse {
  const OrdersListResponse({
    required this.orders,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory OrdersListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return OrdersListResponse(
      orders: (json["orders"] as List<Object?>)
          .map((item) => OrdersListResponseOrdersItem.fromJson(item as Map<String, Object?>))
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
    );
  }

  final List<OrdersListResponseOrdersItem> orders;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"orders", "total", "limit", "offset"};

  Map<String, Object?> toJson() => {
    "orders": this.orders.map((item) => item.toJson()).toList(),
    "total": this.total,
    "limit": this.limit,
    "offset": this.offset,
  };
}

int _readJsonInteger(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is double && value.isFinite && value == value.toInt()) {
    return value.toInt();
  }
  throw FormatException('Expected a JSON integer.', value);
}
