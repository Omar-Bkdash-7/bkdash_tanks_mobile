import 'customers_list_response_customers_item.dart';

class CustomersListResponse {
  const CustomersListResponse({
    required this.customers,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory CustomersListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return CustomersListResponse(
      customers: (json["customers"] as List<Object?>)
          .map((item) => CustomersListResponseCustomersItem.fromJson(item as Map<String, Object?>))
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
    );
  }

  final List<CustomersListResponseCustomersItem> customers;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"customers", "total", "limit", "offset"};

  Map<String, Object?> toJson() => {
    "customers": this.customers.map((item) => item.toJson()).toList(),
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
