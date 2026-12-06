enum WorkerCreateRequestStatusValue {
  active("ACTIVE"),
  inactive("INACTIVE"),
  terminated("TERMINATED");

  const WorkerCreateRequestStatusValue(this.value);
  final String value;
}

sealed class WorkerCreateRequestStatus {
  const WorkerCreateRequestStatus();
  static const active = WorkerCreateRequestStatusKnown(WorkerCreateRequestStatusValue.active);
  static const inactive = WorkerCreateRequestStatusKnown(WorkerCreateRequestStatusValue.inactive);
  static const terminated = WorkerCreateRequestStatusKnown(
    WorkerCreateRequestStatusValue.terminated,
  );
  factory WorkerCreateRequestStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "WorkerCreateRequestStatus");
    }
    for (final value in WorkerCreateRequestStatusValue.values) {
      if (value.value == json) return WorkerCreateRequestStatusKnown(value);
    }
    return WorkerCreateRequestStatusUnknown(json);
  }
  String toJson();
}

final class WorkerCreateRequestStatusKnown extends WorkerCreateRequestStatus {
  const WorkerCreateRequestStatusKnown(this.value);
  final WorkerCreateRequestStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) => other is WorkerCreateRequestStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(WorkerCreateRequestStatusKnown, value);
}

final class WorkerCreateRequestStatusUnknown extends WorkerCreateRequestStatus {
  const WorkerCreateRequestStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is WorkerCreateRequestStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(WorkerCreateRequestStatusUnknown, rawValue);
}
