enum AttendanceRecordRequestStatusValue {
  present("PRESENT"),
  absent("ABSENT"),
  halfDay("HALF_DAY"),
  paidLeave("PAID_LEAVE"),
  unpaidLeave("UNPAID_LEAVE"),
  holiday("HOLIDAY");

  const AttendanceRecordRequestStatusValue(this.value);
  final String value;
}

sealed class AttendanceRecordRequestStatus {
  const AttendanceRecordRequestStatus();
  static const present = AttendanceRecordRequestStatusKnown(
    AttendanceRecordRequestStatusValue.present,
  );
  static const absent = AttendanceRecordRequestStatusKnown(
    AttendanceRecordRequestStatusValue.absent,
  );
  static const halfDay = AttendanceRecordRequestStatusKnown(
    AttendanceRecordRequestStatusValue.halfDay,
  );
  static const paidLeave = AttendanceRecordRequestStatusKnown(
    AttendanceRecordRequestStatusValue.paidLeave,
  );
  static const unpaidLeave = AttendanceRecordRequestStatusKnown(
    AttendanceRecordRequestStatusValue.unpaidLeave,
  );
  static const holiday = AttendanceRecordRequestStatusKnown(
    AttendanceRecordRequestStatusValue.holiday,
  );
  factory AttendanceRecordRequestStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "AttendanceRecordRequestStatus");
    }
    for (final value in AttendanceRecordRequestStatusValue.values) {
      if (value.value == json) return AttendanceRecordRequestStatusKnown(value);
    }
    return AttendanceRecordRequestStatusUnknown(json);
  }
  String toJson();
}

final class AttendanceRecordRequestStatusKnown extends AttendanceRecordRequestStatus {
  const AttendanceRecordRequestStatusKnown(this.value);
  final AttendanceRecordRequestStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is AttendanceRecordRequestStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(AttendanceRecordRequestStatusKnown, value);
}

final class AttendanceRecordRequestStatusUnknown extends AttendanceRecordRequestStatus {
  const AttendanceRecordRequestStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is AttendanceRecordRequestStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(AttendanceRecordRequestStatusUnknown, rawValue);
}
