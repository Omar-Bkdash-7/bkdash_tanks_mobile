enum WorkerUpdateRequestStatusValue {
  active("ACTIVE"),
  inactive("INACTIVE"),
  terminated("TERMINATED");

  const WorkerUpdateRequestStatusValue(this.value);
  final String value;
}

sealed class WorkerUpdateRequestStatus {
  const WorkerUpdateRequestStatus();
  static const active = WorkerUpdateRequestStatusKnown(WorkerUpdateRequestStatusValue.active);
  static const inactive = WorkerUpdateRequestStatusKnown(WorkerUpdateRequestStatusValue.inactive);
  static const terminated = WorkerUpdateRequestStatusKnown(
    WorkerUpdateRequestStatusValue.terminated,
  );
  factory WorkerUpdateRequestStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "WorkerUpdateRequestStatus");
    }
    for (final value in WorkerUpdateRequestStatusValue.values) {
      if (value.value == json) return WorkerUpdateRequestStatusKnown(value);
    }
    return WorkerUpdateRequestStatusUnknown(json);
  }
  String toJson();
}

final class WorkerUpdateRequestStatusKnown extends WorkerUpdateRequestStatus {
  const WorkerUpdateRequestStatusKnown(this.value);
  final WorkerUpdateRequestStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) => other is WorkerUpdateRequestStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(WorkerUpdateRequestStatusKnown, value);
}

final class WorkerUpdateRequestStatusUnknown extends WorkerUpdateRequestStatus {
  const WorkerUpdateRequestStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is WorkerUpdateRequestStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(WorkerUpdateRequestStatusUnknown, rawValue);
}
