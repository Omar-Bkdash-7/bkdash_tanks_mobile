import 'attendance_bulk_request_records_item_status.dart';

class AttendanceBulkRequestRecordsItem {
  const AttendanceBulkRequestRecordsItem({
    required this.workerId,
    required this.status,
    this.overtimeHours,
    this.note,
  });

  factory AttendanceBulkRequestRecordsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return AttendanceBulkRequestRecordsItem(
      workerId: json["workerId"] as String,
      status: AttendanceBulkRequestRecordsItemStatus.fromJson(json["status"]),
      overtimeHours: json.containsKey("overtimeHours") ? json["overtimeHours"] as String : null,
      note: json.containsKey("note") ? json["note"] as String : null,
    );
  }

  final String workerId;

  final AttendanceBulkRequestRecordsItemStatus status;

  final String? overtimeHours;

  final String? note;

  static const _knownKeys = <String>{"workerId", "status", "overtimeHours", "note"};

  Map<String, Object?> toJson() => {
    "workerId": this.workerId,
    "status": this.status.toJson(),
    if (this.overtimeHours != null) "overtimeHours": this.overtimeHours,
    if (this.note != null) "note": this.note,
  };
}
