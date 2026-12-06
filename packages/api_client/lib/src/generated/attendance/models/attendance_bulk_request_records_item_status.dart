enum AttendanceBulkRequestRecordsItemStatusValue {
  present("PRESENT"),
  absent("ABSENT"),
  halfDay("HALF_DAY"),
  paidLeave("PAID_LEAVE"),
  unpaidLeave("UNPAID_LEAVE"),
  holiday("HOLIDAY");

  const AttendanceBulkRequestRecordsItemStatusValue(this.value);
  final String value;
}

sealed class AttendanceBulkRequestRecordsItemStatus {
  const AttendanceBulkRequestRecordsItemStatus();
  static const present = AttendanceBulkRequestRecordsItemStatusKnown(
    AttendanceBulkRequestRecordsItemStatusValue.present,
  );
  static const absent = AttendanceBulkRequestRecordsItemStatusKnown(
    AttendanceBulkRequestRecordsItemStatusValue.absent,
  );
  static const halfDay = AttendanceBulkRequestRecordsItemStatusKnown(
    AttendanceBulkRequestRecordsItemStatusValue.halfDay,
  );
  static const paidLeave = AttendanceBulkRequestRecordsItemStatusKnown(
    AttendanceBulkRequestRecordsItemStatusValue.paidLeave,
  );
  static const unpaidLeave = AttendanceBulkRequestRecordsItemStatusKnown(
    AttendanceBulkRequestRecordsItemStatusValue.unpaidLeave,
  );
  static const holiday = AttendanceBulkRequestRecordsItemStatusKnown(
    AttendanceBulkRequestRecordsItemStatusValue.holiday,
  );
  factory AttendanceBulkRequestRecordsItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "AttendanceBulkRequestRecordsItemStatus");
    }
    for (final value in AttendanceBulkRequestRecordsItemStatusValue.values) {
      if (value.value == json) return AttendanceBulkRequestRecordsItemStatusKnown(value);
    }
    return AttendanceBulkRequestRecordsItemStatusUnknown(json);
  }
  String toJson();
}

final class AttendanceBulkRequestRecordsItemStatusKnown
    extends AttendanceBulkRequestRecordsItemStatus {
  const AttendanceBulkRequestRecordsItemStatusKnown(this.value);
  final AttendanceBulkRequestRecordsItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is AttendanceBulkRequestRecordsItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(AttendanceBulkRequestRecordsItemStatusKnown, value);
}

final class AttendanceBulkRequestRecordsItemStatusUnknown
    extends AttendanceBulkRequestRecordsItemStatus {
  const AttendanceBulkRequestRecordsItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is AttendanceBulkRequestRecordsItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(AttendanceBulkRequestRecordsItemStatusUnknown, rawValue);
}
