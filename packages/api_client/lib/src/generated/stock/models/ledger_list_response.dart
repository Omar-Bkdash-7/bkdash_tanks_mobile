import 'ledger_list_response_movements_item.dart';

class LedgerListResponse {
  const LedgerListResponse({
    required this.movements,
    required this.total,
    required this.limit,
    required this.offset,
    this.nextCursor,
    required this.costsVisible,
  });

  factory LedgerListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return LedgerListResponse(
      movements: (json["movements"] as List<Object?>)
          .map((item) => LedgerListResponseMovementsItem.fromJson(item as Map<String, Object?>))
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
      nextCursor: json.containsKey("nextCursor") ? json["nextCursor"] as String? : null,
      costsVisible: json["costsVisible"] as bool,
    );
  }

  final List<LedgerListResponseMovementsItem> movements;

  final int total;

  final int limit;

  final int offset;

  final String? nextCursor;

  final bool costsVisible;

  static const _knownKeys = <String>{
    "movements",
    "total",
    "limit",
    "offset",
    "nextCursor",
    "costsVisible",
  };

  Map<String, Object?> toJson() => {
    "movements": this.movements.map((item) => item.toJson()).toList(),
    "total": this.total,
    "limit": this.limit,
    "offset": this.offset,
    if (this.nextCursor != null) "nextCursor": this.nextCursor,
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
