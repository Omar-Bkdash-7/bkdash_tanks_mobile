enum WorkerCreateResponseWorkerStatusValue {
  active("ACTIVE"),
  inactive("INACTIVE"),
  terminated("TERMINATED");

  const WorkerCreateResponseWorkerStatusValue(this.value);
  final String value;
}

sealed class WorkerCreateResponseWorkerStatus {
  const WorkerCreateResponseWorkerStatus();
  static const active = WorkerCreateResponseWorkerStatusKnown(
    WorkerCreateResponseWorkerStatusValue.active,
  );
  static const inactive = WorkerCreateResponseWorkerStatusKnown(
    WorkerCreateResponseWorkerStatusValue.inactive,
  );
  static const terminated = WorkerCreateResponseWorkerStatusKnown(
    WorkerCreateResponseWorkerStatusValue.terminated,
  );
  factory WorkerCreateResponseWorkerStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "WorkerCreateResponseWorkerStatus");
    }
    for (final value in WorkerCreateResponseWorkerStatusValue.values) {
      if (value.value == json) return WorkerCreateResponseWorkerStatusKnown(value);
    }
    return WorkerCreateResponseWorkerStatusUnknown(json);
  }
  String toJson();
}

final class WorkerCreateResponseWorkerStatusKnown extends WorkerCreateResponseWorkerStatus {
  const WorkerCreateResponseWorkerStatusKnown(this.value);
  final WorkerCreateResponseWorkerStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is WorkerCreateResponseWorkerStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(WorkerCreateResponseWorkerStatusKnown, value);
}

final class WorkerCreateResponseWorkerStatusUnknown extends WorkerCreateResponseWorkerStatus {
  const WorkerCreateResponseWorkerStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is WorkerCreateResponseWorkerStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(WorkerCreateResponseWorkerStatusUnknown, rawValue);
}
