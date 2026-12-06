import 'attendance_record_request_status.dart';

class AttendanceRecordRequest {
  const AttendanceRecordRequest({
    required this.workerId,
    required this.workDate,
    required this.status,
    this.overtimeHours,
    this.note,
  });

  factory AttendanceRecordRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return AttendanceRecordRequest(
      workerId: json["workerId"] as String,
      workDate: json["workDate"] as String,
      status: AttendanceRecordRequestStatus.fromJson(json["status"]),
      overtimeHours: json.containsKey("overtimeHours") ? json["overtimeHours"] as String : null,
      note: json.containsKey("note") ? json["note"] as String : null,
    );
  }

  final String workerId;

  final String workDate;

  final AttendanceRecordRequestStatus status;

  final String? overtimeHours;

  final String? note;

  static const _knownKeys = <String>{"workerId", "workDate", "status", "overtimeHours", "note"};

  Map<String, Object?> toJson() => {
    "workerId": this.workerId,
    "workDate": this.workDate,
    "status": this.status.toJson(),
    if (this.overtimeHours != null) "overtimeHours": this.overtimeHours,
    if (this.note != null) "note": this.note,
  };
}
