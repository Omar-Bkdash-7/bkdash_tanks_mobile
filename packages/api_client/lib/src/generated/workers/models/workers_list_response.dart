import 'workers_list_response_workers_item.dart';

class WorkersListResponse {
  const WorkersListResponse({
    required this.workers,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory WorkersListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return WorkersListResponse(
      workers: (json["workers"] as List<Object?>)
          .map((item) => WorkersListResponseWorkersItem.fromJson(item as Map<String, Object?>))
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
    );
  }

  final List<WorkersListResponseWorkersItem> workers;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"workers", "total", "limit", "offset"};

  Map<String, Object?> toJson() => {
    "workers": this.workers.map((item) => item.toJson()).toList(),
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
