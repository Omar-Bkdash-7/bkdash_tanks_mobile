enum WorkerCreateRequestPayTypeValue {
  daily("DAILY"),
  monthly("MONTHLY");

  const WorkerCreateRequestPayTypeValue(this.value);
  final String value;
}

sealed class WorkerCreateRequestPayType {
  const WorkerCreateRequestPayType();
  static const daily = WorkerCreateRequestPayTypeKnown(WorkerCreateRequestPayTypeValue.daily);
  static const monthly = WorkerCreateRequestPayTypeKnown(WorkerCreateRequestPayTypeValue.monthly);
  factory WorkerCreateRequestPayType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "WorkerCreateRequestPayType");
    }
    for (final value in WorkerCreateRequestPayTypeValue.values) {
      if (value.value == json) return WorkerCreateRequestPayTypeKnown(value);
    }
    return WorkerCreateRequestPayTypeUnknown(json);
  }
  String toJson();
}

final class WorkerCreateRequestPayTypeKnown extends WorkerCreateRequestPayType {
  const WorkerCreateRequestPayTypeKnown(this.value);
  final WorkerCreateRequestPayTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is WorkerCreateRequestPayTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(WorkerCreateRequestPayTypeKnown, value);
}

final class WorkerCreateRequestPayTypeUnknown extends WorkerCreateRequestPayType {
  const WorkerCreateRequestPayTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is WorkerCreateRequestPayTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(WorkerCreateRequestPayTypeUnknown, rawValue);
}
