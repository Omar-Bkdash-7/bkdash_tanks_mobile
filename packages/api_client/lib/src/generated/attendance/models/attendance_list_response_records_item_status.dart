enum AttendanceListResponseRecordsItemStatusValue {
  present("PRESENT"),
  absent("ABSENT"),
  halfDay("HALF_DAY"),
  paidLeave("PAID_LEAVE"),
  unpaidLeave("UNPAID_LEAVE"),
  holiday("HOLIDAY");

  const AttendanceListResponseRecordsItemStatusValue(this.value);
  final String value;
}

sealed class AttendanceListResponseRecordsItemStatus {
  const AttendanceListResponseRecordsItemStatus();
  static const present = AttendanceListResponseRecordsItemStatusKnown(
    AttendanceListResponseRecordsItemStatusValue.present,
  );
  static const absent = AttendanceListResponseRecordsItemStatusKnown(
    AttendanceListResponseRecordsItemStatusValue.absent,
  );
  static const halfDay = AttendanceListResponseRecordsItemStatusKnown(
    AttendanceListResponseRecordsItemStatusValue.halfDay,
  );
  static const paidLeave = AttendanceListResponseRecordsItemStatusKnown(
    AttendanceListResponseRecordsItemStatusValue.paidLeave,
  );
  static const unpaidLeave = AttendanceListResponseRecordsItemStatusKnown(
    AttendanceListResponseRecordsItemStatusValue.unpaidLeave,
  );
  static const holiday = AttendanceListResponseRecordsItemStatusKnown(
    AttendanceListResponseRecordsItemStatusValue.holiday,
  );
  factory AttendanceListResponseRecordsItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "AttendanceListResponseRecordsItemStatus");
    }
    for (final value in AttendanceListResponseRecordsItemStatusValue.values) {
      if (value.value == json) return AttendanceListResponseRecordsItemStatusKnown(value);
    }
    return AttendanceListResponseRecordsItemStatusUnknown(json);
  }
  String toJson();
}

final class AttendanceListResponseRecordsItemStatusKnown
    extends AttendanceListResponseRecordsItemStatus {
  const AttendanceListResponseRecordsItemStatusKnown(this.value);
  final AttendanceListResponseRecordsItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is AttendanceListResponseRecordsItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(AttendanceListResponseRecordsItemStatusKnown, value);
}

final class AttendanceListResponseRecordsItemStatusUnknown
    extends AttendanceListResponseRecordsItemStatus {
  const AttendanceListResponseRecordsItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is AttendanceListResponseRecordsItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(AttendanceListResponseRecordsItemStatusUnknown, rawValue);
}
