import 'fuel_logs_list_response_logs_item.dart';

class FuelLogsListResponse {
  const FuelLogsListResponse({
    required this.logs,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory FuelLogsListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FuelLogsListResponse(
      logs: (json["logs"] as List<Object?>)
          .map((item) => FuelLogsListResponseLogsItem.fromJson(item as Map<String, Object?>))
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
    );
  }

  final List<FuelLogsListResponseLogsItem> logs;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"logs", "total", "limit", "offset"};

  Map<String, Object?> toJson() => {
    "logs": this.logs.map((item) => item.toJson()).toList(),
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
