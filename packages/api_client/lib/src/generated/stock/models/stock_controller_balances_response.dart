import 'stock_controller_balances_response_balances_item.dart';

class StockControllerBalancesResponse {
  const StockControllerBalancesResponse({
    required this.balances,
    required this.total,
    required this.limit,
    required this.offset,
    required this.costsVisible,
  });

  factory StockControllerBalancesResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return StockControllerBalancesResponse(
      balances: (json["balances"] as List<Object?>)
          .map(
            (item) =>
                StockControllerBalancesResponseBalancesItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
      costsVisible: json["costsVisible"] as bool,
    );
  }

  final List<StockControllerBalancesResponseBalancesItem> balances;

  final int total;

  final int limit;

  final int offset;

  final bool costsVisible;

  static const _knownKeys = <String>{"balances", "total", "limit", "offset", "costsVisible"};

  Map<String, Object?> toJson() => {
    "balances": this.balances.map((item) => item.toJson()).toList(),
    "total": this.total,
    "limit": this.limit,
    "offset": this.offset,
    "costsVisible": this.costsVisible,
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
