import 'suppliers_list_response_suppliers_item.dart';

class SuppliersListResponse {
  const SuppliersListResponse({
    required this.suppliers,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory SuppliersListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SuppliersListResponse(
      suppliers: (json["suppliers"] as List<Object?>)
          .map((item) => SuppliersListResponseSuppliersItem.fromJson(item as Map<String, Object?>))
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
    );
  }

  final List<SuppliersListResponseSuppliersItem> suppliers;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"suppliers", "total", "limit", "offset"};

  Map<String, Object?> toJson() => {
    "suppliers": this.suppliers.map((item) => item.toJson()).toList(),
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
