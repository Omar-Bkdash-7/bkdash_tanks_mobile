import 'sales_returns_list_response_returns_item.dart';

class SalesReturnsListResponse {
  const SalesReturnsListResponse({
    required this.returns,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory SalesReturnsListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SalesReturnsListResponse(
      returns: (json["returns"] as List<Object?>)
          .map((item) => SalesReturnsListResponseReturnsItem.fromJson(item as Map<String, Object?>))
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
    );
  }

  final List<SalesReturnsListResponseReturnsItem> returns;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"returns", "total", "limit", "offset"};

  Map<String, Object?> toJson() => {
    "returns": this.returns.map((item) => item.toJson()).toList(),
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
