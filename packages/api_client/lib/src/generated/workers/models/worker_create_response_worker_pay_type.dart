enum WorkerCreateResponseWorkerPayTypeValue {
  daily("DAILY"),
  monthly("MONTHLY");

  const WorkerCreateResponseWorkerPayTypeValue(this.value);
  final String value;
}

sealed class WorkerCreateResponseWorkerPayType {
  const WorkerCreateResponseWorkerPayType();
  static const daily = WorkerCreateResponseWorkerPayTypeKnown(
    WorkerCreateResponseWorkerPayTypeValue.daily,
  );
  static const monthly = WorkerCreateResponseWorkerPayTypeKnown(
    WorkerCreateResponseWorkerPayTypeValue.monthly,
  );
  factory WorkerCreateResponseWorkerPayType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "WorkerCreateResponseWorkerPayType");
    }
    for (final value in WorkerCreateResponseWorkerPayTypeValue.values) {
      if (value.value == json) return WorkerCreateResponseWorkerPayTypeKnown(value);
    }
    return WorkerCreateResponseWorkerPayTypeUnknown(json);
  }
  String toJson();
}

final class WorkerCreateResponseWorkerPayTypeKnown extends WorkerCreateResponseWorkerPayType {
  const WorkerCreateResponseWorkerPayTypeKnown(this.value);
  final WorkerCreateResponseWorkerPayTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is WorkerCreateResponseWorkerPayTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(WorkerCreateResponseWorkerPayTypeKnown, value);
}

final class WorkerCreateResponseWorkerPayTypeUnknown extends WorkerCreateResponseWorkerPayType {
  const WorkerCreateResponseWorkerPayTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is WorkerCreateResponseWorkerPayTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(WorkerCreateResponseWorkerPayTypeUnknown, rawValue);
}
