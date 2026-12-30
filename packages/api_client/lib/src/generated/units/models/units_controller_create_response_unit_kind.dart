enum UnitsControllerCreateResponseUnitKindValue {
  weight("WEIGHT"),
  volume("VOLUME"),
  count("COUNT"),
  length("LENGTH");

  const UnitsControllerCreateResponseUnitKindValue(this.value);
  final String value;
}

sealed class UnitsControllerCreateResponseUnitKind {
  const UnitsControllerCreateResponseUnitKind();
  static const weight = UnitsControllerCreateResponseUnitKindKnown(
    UnitsControllerCreateResponseUnitKindValue.weight,
  );
  static const volume = UnitsControllerCreateResponseUnitKindKnown(
    UnitsControllerCreateResponseUnitKindValue.volume,
  );
  static const count = UnitsControllerCreateResponseUnitKindKnown(
    UnitsControllerCreateResponseUnitKindValue.count,
  );
  static const length = UnitsControllerCreateResponseUnitKindKnown(
    UnitsControllerCreateResponseUnitKindValue.length,
  );
  factory UnitsControllerCreateResponseUnitKind.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "UnitsControllerCreateResponseUnitKind");
    }
    for (final value in UnitsControllerCreateResponseUnitKindValue.values) {
      if (value.value == json) return UnitsControllerCreateResponseUnitKindKnown(value);
    }
    return UnitsControllerCreateResponseUnitKindUnknown(json);
  }
  String toJson();
}

final class UnitsControllerCreateResponseUnitKindKnown
    extends UnitsControllerCreateResponseUnitKind {
  const UnitsControllerCreateResponseUnitKindKnown(this.value);
  final UnitsControllerCreateResponseUnitKindValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is UnitsControllerCreateResponseUnitKindKnown && other.value == value;
  @override
  int get hashCode => Object.hash(UnitsControllerCreateResponseUnitKindKnown, value);
}

final class UnitsControllerCreateResponseUnitKindUnknown
    extends UnitsControllerCreateResponseUnitKind {
  const UnitsControllerCreateResponseUnitKindUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is UnitsControllerCreateResponseUnitKindUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(UnitsControllerCreateResponseUnitKindUnknown, rawValue);
}
