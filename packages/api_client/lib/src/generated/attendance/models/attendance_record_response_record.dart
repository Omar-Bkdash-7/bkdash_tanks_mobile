import 'attendance_record_response_record_status.dart';

class AttendanceRecordResponseRecord {
  const AttendanceRecordResponseRecord({
    required this.attendanceId,
    required this.workerId,
    required this.workDate,
    required this.status,
    required this.overtimeHours,
    required this.note,
    required this.recordedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AttendanceRecordResponseRecord.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("note")) {
      throw ArgumentError("Missing required property: note");
    }
    return AttendanceRecordResponseRecord(
      attendanceId: json["attendanceId"] as String,
      workerId: json["workerId"] as String,
      workDate: json["workDate"] as String,
      status: AttendanceRecordResponseRecordStatus.fromJson(json["status"]),
      overtimeHours: json["overtimeHours"] as String,
      note: json["note"] as String?,
      recordedBy: json["recordedBy"] as String,
      createdAt: DateTime.parse(json["createdAt"] as String).toUtc(),
      updatedAt: DateTime.parse(json["updatedAt"] as String).toUtc(),
    );
  }

  final String attendanceId;

  final String workerId;

  final String workDate;

  final AttendanceRecordResponseRecordStatus status;

  final String overtimeHours;

  final String? note;

  final String recordedBy;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const _knownKeys = <String>{
    "attendanceId",
    "workerId",
    "workDate",
    "status",
    "overtimeHours",
    "note",
    "recordedBy",
    "createdAt",
    "updatedAt",
  };

  Map<String, Object?> toJson() => {
    "attendanceId": this.attendanceId,
    "workerId": this.workerId,
    "workDate": this.workDate,
    "status": this.status.toJson(),
    "overtimeHours": this.overtimeHours,
    "note": this.note,
    "recordedBy": this.recordedBy,
    "createdAt": this.createdAt.toUtc().toIso8601String(),
    "updatedAt": this.updatedAt.toUtc().toIso8601String(),
  };
}
