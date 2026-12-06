import 'boms_list_response_boms_item.dart';

class BomsListResponse {
  const BomsListResponse({
    required this.boms,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory BomsListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return BomsListResponse(
      boms: (json["boms"] as List<Object?>)
          .map((item) => BomsListResponseBomsItem.fromJson(item as Map<String, Object?>))
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
    );
  }

  final List<BomsListResponseBomsItem> boms;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"boms", "total", "limit", "offset"};

  Map<String, Object?> toJson() => {
    "boms": this.boms.map((item) => item.toJson()).toList(),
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
