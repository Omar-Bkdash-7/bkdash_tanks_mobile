import 'price_lists_list_response_price_lists_item.dart';

class PriceListsListResponse {
  const PriceListsListResponse({
    required this.priceLists,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory PriceListsListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PriceListsListResponse(
      priceLists: (json["priceLists"] as List<Object?>)
          .map(
            (item) => PriceListsListResponsePriceListsItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
    );
  }

  final List<PriceListsListResponsePriceListsItem> priceLists;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"priceLists", "total", "limit", "offset"};

  Map<String, Object?> toJson() => {
    "priceLists": this.priceLists.map((item) => item.toJson()).toList(),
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
