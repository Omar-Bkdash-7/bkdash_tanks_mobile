enum WorkerUpdateRequestPayTypeValue {
  daily("DAILY"),
  monthly("MONTHLY");

  const WorkerUpdateRequestPayTypeValue(this.value);
  final String value;
}

sealed class WorkerUpdateRequestPayType {
  const WorkerUpdateRequestPayType();
  static const daily = WorkerUpdateRequestPayTypeKnown(WorkerUpdateRequestPayTypeValue.daily);
  static const monthly = WorkerUpdateRequestPayTypeKnown(WorkerUpdateRequestPayTypeValue.monthly);
  factory WorkerUpdateRequestPayType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "WorkerUpdateRequestPayType");
    }
    for (final value in WorkerUpdateRequestPayTypeValue.values) {
      if (value.value == json) return WorkerUpdateRequestPayTypeKnown(value);
    }
    return WorkerUpdateRequestPayTypeUnknown(json);
  }
  String toJson();
}

final class WorkerUpdateRequestPayTypeKnown extends WorkerUpdateRequestPayType {
  const WorkerUpdateRequestPayTypeKnown(this.value);
  final WorkerUpdateRequestPayTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is WorkerUpdateRequestPayTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(WorkerUpdateRequestPayTypeKnown, value);
}

final class WorkerUpdateRequestPayTypeUnknown extends WorkerUpdateRequestPayType {
  const WorkerUpdateRequestPayTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is WorkerUpdateRequestPayTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(WorkerUpdateRequestPayTypeUnknown, rawValue);
}
