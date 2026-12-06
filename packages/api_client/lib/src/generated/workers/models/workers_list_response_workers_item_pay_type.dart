enum WorkersListResponseWorkersItemPayTypeValue {
  daily("DAILY"),
  monthly("MONTHLY");

  const WorkersListResponseWorkersItemPayTypeValue(this.value);
  final String value;
}

sealed class WorkersListResponseWorkersItemPayType {
  const WorkersListResponseWorkersItemPayType();
  static const daily = WorkersListResponseWorkersItemPayTypeKnown(
    WorkersListResponseWorkersItemPayTypeValue.daily,
  );
  static const monthly = WorkersListResponseWorkersItemPayTypeKnown(
    WorkersListResponseWorkersItemPayTypeValue.monthly,
  );
  factory WorkersListResponseWorkersItemPayType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "WorkersListResponseWorkersItemPayType");
    }
    for (final value in WorkersListResponseWorkersItemPayTypeValue.values) {
      if (value.value == json) return WorkersListResponseWorkersItemPayTypeKnown(value);
    }
    return WorkersListResponseWorkersItemPayTypeUnknown(json);
  }
  String toJson();
}

final class WorkersListResponseWorkersItemPayTypeKnown
    extends WorkersListResponseWorkersItemPayType {
  const WorkersListResponseWorkersItemPayTypeKnown(this.value);
  final WorkersListResponseWorkersItemPayTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is WorkersListResponseWorkersItemPayTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(WorkersListResponseWorkersItemPayTypeKnown, value);
}

final class WorkersListResponseWorkersItemPayTypeUnknown
    extends WorkersListResponseWorkersItemPayType {
  const WorkersListResponseWorkersItemPayTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is WorkersListResponseWorkersItemPayTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(WorkersListResponseWorkersItemPayTypeUnknown, rawValue);
}
