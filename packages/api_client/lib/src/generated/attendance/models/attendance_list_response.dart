import 'attendance_list_response_records_item.dart';

class AttendanceListResponse {
  const AttendanceListResponse({
    required this.records,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory AttendanceListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return AttendanceListResponse(
      records: (json["records"] as List<Object?>)
          .map((item) => AttendanceListResponseRecordsItem.fromJson(item as Map<String, Object?>))
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
    );
  }

  final List<AttendanceListResponseRecordsItem> records;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"records", "total", "limit", "offset"};

  Map<String, Object?> toJson() => {
    "records": this.records.map((item) => item.toJson()).toList(),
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
