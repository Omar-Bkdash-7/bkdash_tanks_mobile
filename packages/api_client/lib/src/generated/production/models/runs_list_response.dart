import 'runs_list_response_runs_item.dart';

class RunsListResponse {
  const RunsListResponse({
    required this.runs,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory RunsListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return RunsListResponse(
      runs: (json["runs"] as List<Object?>)
          .map((item) => RunsListResponseRunsItem.fromJson(item as Map<String, Object?>))
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
    );
  }

  final List<RunsListResponseRunsItem> runs;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"runs", "total", "limit", "offset"};

  Map<String, Object?> toJson() => {
    "runs": this.runs.map((item) => item.toJson()).toList(),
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
