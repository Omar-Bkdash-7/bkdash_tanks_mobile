import 'attendance_bulk_request_records_item.dart';

class AttendanceBulkRequest {
  const AttendanceBulkRequest({required this.workDate, required this.records});

  factory AttendanceBulkRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return AttendanceBulkRequest(
      workDate: json["workDate"] as String,
      records: (json["records"] as List<Object?>)
          .map((item) => AttendanceBulkRequestRecordsItem.fromJson(item as Map<String, Object?>))
          .toList(),
    );
  }

  final String workDate;

  final List<AttendanceBulkRequestRecordsItem> records;

  static const _knownKeys = <String>{"workDate", "records"};

  Map<String, Object?> toJson() => {
    "workDate": this.workDate,
    "records": this.records.map((item) => item.toJson()).toList(),
  };
}
