enum UnitsListResponseUnitsItemKindValue {
  weight("WEIGHT"),
  volume("VOLUME"),
  count("COUNT"),
  length("LENGTH");

  const UnitsListResponseUnitsItemKindValue(this.value);
  final String value;
}

sealed class UnitsListResponseUnitsItemKind {
  const UnitsListResponseUnitsItemKind();
  static const weight = UnitsListResponseUnitsItemKindKnown(
    UnitsListResponseUnitsItemKindValue.weight,
  );
  static const volume = UnitsListResponseUnitsItemKindKnown(
    UnitsListResponseUnitsItemKindValue.volume,
  );
  static const count = UnitsListResponseUnitsItemKindKnown(
    UnitsListResponseUnitsItemKindValue.count,
  );
  static const length = UnitsListResponseUnitsItemKindKnown(
    UnitsListResponseUnitsItemKindValue.length,
  );
  factory UnitsListResponseUnitsItemKind.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "UnitsListResponseUnitsItemKind");
    }
    for (final value in UnitsListResponseUnitsItemKindValue.values) {
      if (value.value == json) return UnitsListResponseUnitsItemKindKnown(value);
    }
    return UnitsListResponseUnitsItemKindUnknown(json);
  }
  String toJson();
}

final class UnitsListResponseUnitsItemKindKnown extends UnitsListResponseUnitsItemKind {
  const UnitsListResponseUnitsItemKindKnown(this.value);
  final UnitsListResponseUnitsItemKindValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is UnitsListResponseUnitsItemKindKnown && other.value == value;
  @override
  int get hashCode => Object.hash(UnitsListResponseUnitsItemKindKnown, value);
}

final class UnitsListResponseUnitsItemKindUnknown extends UnitsListResponseUnitsItemKind {
  const UnitsListResponseUnitsItemKindUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is UnitsListResponseUnitsItemKindUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(UnitsListResponseUnitsItemKindUnknown, rawValue);
}
