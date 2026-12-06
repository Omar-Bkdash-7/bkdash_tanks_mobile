import 'attendance_record_response_record.dart';

class AttendanceRecordResponse {
  const AttendanceRecordResponse({required this.record});

  factory AttendanceRecordResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return AttendanceRecordResponse(
      record: AttendanceRecordResponseRecord.fromJson(json["record"] as Map<String, Object?>),
    );
  }

  final AttendanceRecordResponseRecord record;

  static const _knownKeys = <String>{"record"};

  Map<String, Object?> toJson() => {"record": this.record.toJson()};
}
