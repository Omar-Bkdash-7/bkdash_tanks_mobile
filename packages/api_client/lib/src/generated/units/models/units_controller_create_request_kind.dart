enum UnitsControllerCreateRequestKindValue {
  weight("WEIGHT"),
  volume("VOLUME"),
  count("COUNT"),
  length("LENGTH");

  const UnitsControllerCreateRequestKindValue(this.value);
  final String value;
}

sealed class UnitsControllerCreateRequestKind {
  const UnitsControllerCreateRequestKind();
  static const weight = UnitsControllerCreateRequestKindKnown(
    UnitsControllerCreateRequestKindValue.weight,
  );
  static const volume = UnitsControllerCreateRequestKindKnown(
    UnitsControllerCreateRequestKindValue.volume,
  );
  static const count = UnitsControllerCreateRequestKindKnown(
    UnitsControllerCreateRequestKindValue.count,
  );
  static const length = UnitsControllerCreateRequestKindKnown(
    UnitsControllerCreateRequestKindValue.length,
  );
  factory UnitsControllerCreateRequestKind.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "UnitsControllerCreateRequestKind");
    }
    for (final value in UnitsControllerCreateRequestKindValue.values) {
      if (value.value == json) return UnitsControllerCreateRequestKindKnown(value);
    }
    return UnitsControllerCreateRequestKindUnknown(json);
  }
  String toJson();
}

final class UnitsControllerCreateRequestKindKnown extends UnitsControllerCreateRequestKind {
  const UnitsControllerCreateRequestKindKnown(this.value);
  final UnitsControllerCreateRequestKindValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is UnitsControllerCreateRequestKindKnown && other.value == value;
  @override
  int get hashCode => Object.hash(UnitsControllerCreateRequestKindKnown, value);
}

final class UnitsControllerCreateRequestKindUnknown extends UnitsControllerCreateRequestKind {
  const UnitsControllerCreateRequestKindUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is UnitsControllerCreateRequestKindUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(UnitsControllerCreateRequestKindUnknown, rawValue);
}
