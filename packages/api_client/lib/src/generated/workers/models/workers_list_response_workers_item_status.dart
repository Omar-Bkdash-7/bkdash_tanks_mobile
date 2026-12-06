enum WorkersListResponseWorkersItemStatusValue {
  active("ACTIVE"),
  inactive("INACTIVE"),
  terminated("TERMINATED");

  const WorkersListResponseWorkersItemStatusValue(this.value);
  final String value;
}

sealed class WorkersListResponseWorkersItemStatus {
  const WorkersListResponseWorkersItemStatus();
  static const active = WorkersListResponseWorkersItemStatusKnown(
    WorkersListResponseWorkersItemStatusValue.active,
  );
  static const inactive = WorkersListResponseWorkersItemStatusKnown(
    WorkersListResponseWorkersItemStatusValue.inactive,
  );
  static const terminated = WorkersListResponseWorkersItemStatusKnown(
    WorkersListResponseWorkersItemStatusValue.terminated,
  );
  factory WorkersListResponseWorkersItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "WorkersListResponseWorkersItemStatus");
    }
    for (final value in WorkersListResponseWorkersItemStatusValue.values) {
      if (value.value == json) return WorkersListResponseWorkersItemStatusKnown(value);
    }
    return WorkersListResponseWorkersItemStatusUnknown(json);
  }
  String toJson();
}

final class WorkersListResponseWorkersItemStatusKnown extends WorkersListResponseWorkersItemStatus {
  const WorkersListResponseWorkersItemStatusKnown(this.value);
  final WorkersListResponseWorkersItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is WorkersListResponseWorkersItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(WorkersListResponseWorkersItemStatusKnown, value);
}

final class WorkersListResponseWorkersItemStatusUnknown
    extends WorkersListResponseWorkersItemStatus {
  const WorkersListResponseWorkersItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is WorkersListResponseWorkersItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(WorkersListResponseWorkersItemStatusUnknown, rawValue);
}
