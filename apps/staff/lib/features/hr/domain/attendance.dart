import 'package:bkdash_core/bkdash_core.dart';

/// The attendance statuses the contract defines.
enum AttendanceStatus {
  present('PRESENT'),
  absent('ABSENT'),
  halfDay('HALF_DAY'),
  paidLeave('PAID_LEAVE'),
  unpaidLeave('UNPAID_LEAVE'),
  holiday('HOLIDAY');

  const AttendanceStatus(this.wireName);

  final String wireName;

  static AttendanceStatus parse(Object? value) {
    for (final status in AttendanceStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown attendance status: $value');
  }

  static AttendanceStatus? tryParse(Object? value) {
    for (final status in AttendanceStatus.values) {
      if (status.wireName == value) return status;
    }
    return null;
  }
}

/// One worker-day already recorded on the server.
final class AttendanceRecord {
  const AttendanceRecord({
    required this.attendanceId,
    required this.workerId,
    required this.workDate,
    required this.status,
    required this.overtimeHours,
    required this.recordedBy,
    required this.createdAt,
    required this.updatedAt,
    this.note,
  });

  factory AttendanceRecord.fromJson(Map<String, Object?> json) {
    return AttendanceRecord(
      attendanceId: _string(json, 'attendanceId'),
      workerId: _string(json, 'workerId'),
      workDate: BusinessDate.parse(_string(json, 'workDate')),
      status: AttendanceStatus.parse(json['status']),
      overtimeHours: _string(json, 'overtimeHours'),
      note: _optionalString(json, 'note'),
      recordedBy: _string(json, 'recordedBy'),
      createdAt: _string(json, 'createdAt'),
      updatedAt: _string(json, 'updatedAt'),
    );
  }

  final String attendanceId;
  final String workerId;
  final BusinessDate workDate;
  final AttendanceStatus status;
  final String overtimeHours;
  final String? note;
  final String recordedBy;
  final String createdAt;
  final String updatedAt;
}

/// One page of attendance records.
final class AttendancePage {
  const AttendancePage({
    required this.records,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory AttendancePage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['records'];
    if (rows is! List<Object?>) {
      throw const FormatException('attendance records must be a list');
    }
    return AttendancePage(
      records: <AttendanceRecord>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            AttendanceRecord.fromJson(row)
          else
            throw const FormatException('an attendance record must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<AttendanceRecord> records;
  final int total;
  final int limit;
  final int offset;
}

/// What one worker's roll-call entry holds on the device before submission.
final class AttendanceDraftEntry {
  const AttendanceDraftEntry({required this.status, this.overtimeHours, this.note});

  factory AttendanceDraftEntry.fromJson(Map<String, Object?> json) {
    final Object? status = json['status'];
    final Object? overtime = json['overtimeHours'];
    final Object? note = json['note'];
    if (overtime != null && overtime is! String) {
      throw const FormatException('an attendance draft overtimeHours must be a string');
    }
    if (note != null && note is! String) {
      throw const FormatException('an attendance draft note must be a string');
    }
    return AttendanceDraftEntry(
      status: AttendanceStatus.parse(status),
      overtimeHours: overtime as String?,
      note: note as String?,
    );
  }

  final AttendanceStatus status;
  final String? overtimeHours;
  final String? note;

  Map<String, Object?> toJson() {
    final String? overtime = overtimeHours?.trim();
    final String? trimmedNote = note?.trim();
    return <String, Object?>{
      'status': status.wireName,
      if (overtime != null && overtime.isNotEmpty) 'overtimeHours': overtime,
      if (trimmedNote != null && trimmedNote.isNotEmpty) 'note': trimmedNote,
    };
  }
}

/// `POST /v1/attendance` — one worker-day.
///
/// A second record for the same worker and day answers 409 `duplicate_record`;
/// the backend never overwrites (ADR-059).
final class AttendanceRecordWrite {
  const AttendanceRecordWrite({
    required this.workerId,
    required this.workDate,
    required this.status,
    this.overtimeHours,
    this.note,
  });

  final String workerId;
  final BusinessDate workDate;
  final AttendanceStatus status;
  final String? overtimeHours;
  final String? note;

  Map<String, Object?> toJson() {
    final String? overtime = overtimeHours?.trim();
    final String? trimmedNote = note?.trim();
    return <String, Object?>{
      'workerId': workerId,
      'workDate': workDate.iso8601,
      'status': status.wireName,
      if (overtime != null && overtime.isNotEmpty) 'overtimeHours': overtime,
      if (trimmedNote != null && trimmedNote.isNotEmpty) 'note': trimmedNote,
    };
  }
}

/// `POST /v1/attendance/bulk` — the whole day at once, all or nothing.
final class AttendanceBulkWrite {
  const AttendanceBulkWrite({required this.workDate, required this.records});

  final BusinessDate workDate;
  final List<AttendanceRecordWrite> records;

  Map<String, Object?> toJson() => <String, Object?>{
    'workDate': workDate.iso8601,
    'records': <Map<String, Object?>>[
      for (final record in records)
        <String, Object?>{
          'workerId': record.workerId,
          'status': record.status.wireName,
          if (record.overtimeHours != null && record.overtimeHours!.trim().isNotEmpty)
            'overtimeHours': record.overtimeHours!.trim(),
          if (record.note != null && record.note!.trim().isNotEmpty) 'note': record.note!.trim(),
        },
    ],
  };
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('attendance.$key must be a non-empty string, got $value');
}

String? _optionalString(Map<String, Object?> map, String key) {
  if (!map.containsKey(key)) {
    throw FormatException('attendance.$key must be present, even when null');
  }
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('attendance.$key must be a string or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('attendance.$key must be an integer, got $value');
}
