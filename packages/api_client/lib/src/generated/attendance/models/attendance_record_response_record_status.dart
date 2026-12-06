enum AttendanceRecordResponseRecordStatusValue {
  present("PRESENT"),
  absent("ABSENT"),
  halfDay("HALF_DAY"),
  paidLeave("PAID_LEAVE"),
  unpaidLeave("UNPAID_LEAVE"),
  holiday("HOLIDAY");

  const AttendanceRecordResponseRecordStatusValue(this.value);
  final String value;
}

sealed class AttendanceRecordResponseRecordStatus {
  const AttendanceRecordResponseRecordStatus();
  static const present = AttendanceRecordResponseRecordStatusKnown(
    AttendanceRecordResponseRecordStatusValue.present,
  );
  static const absent = AttendanceRecordResponseRecordStatusKnown(
    AttendanceRecordResponseRecordStatusValue.absent,
  );
  static const halfDay = AttendanceRecordResponseRecordStatusKnown(
    AttendanceRecordResponseRecordStatusValue.halfDay,
  );
  static const paidLeave = AttendanceRecordResponseRecordStatusKnown(
    AttendanceRecordResponseRecordStatusValue.paidLeave,
  );
  static const unpaidLeave = AttendanceRecordResponseRecordStatusKnown(
    AttendanceRecordResponseRecordStatusValue.unpaidLeave,
  );
  static const holiday = AttendanceRecordResponseRecordStatusKnown(
    AttendanceRecordResponseRecordStatusValue.holiday,
  );
  factory AttendanceRecordResponseRecordStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "AttendanceRecordResponseRecordStatus");
    }
    for (final value in AttendanceRecordResponseRecordStatusValue.values) {
      if (value.value == json) return AttendanceRecordResponseRecordStatusKnown(value);
    }
    return AttendanceRecordResponseRecordStatusUnknown(json);
  }
  String toJson();
}

final class AttendanceRecordResponseRecordStatusKnown extends AttendanceRecordResponseRecordStatus {
  const AttendanceRecordResponseRecordStatusKnown(this.value);
  final AttendanceRecordResponseRecordStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is AttendanceRecordResponseRecordStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(AttendanceRecordResponseRecordStatusKnown, value);
}

final class AttendanceRecordResponseRecordStatusUnknown
    extends AttendanceRecordResponseRecordStatus {
  const AttendanceRecordResponseRecordStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is AttendanceRecordResponseRecordStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(AttendanceRecordResponseRecordStatusUnknown, rawValue);
}
