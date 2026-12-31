enum UnitUpdateRequestKindValue {
  weight("WEIGHT"),
  volume("VOLUME"),
  count("COUNT"),
  length("LENGTH");

  const UnitUpdateRequestKindValue(this.value);
  final String value;
}

sealed class UnitUpdateRequestKind {
  const UnitUpdateRequestKind();
  static const weight = UnitUpdateRequestKindKnown(UnitUpdateRequestKindValue.weight);
  static const volume = UnitUpdateRequestKindKnown(UnitUpdateRequestKindValue.volume);
  static const count = UnitUpdateRequestKindKnown(UnitUpdateRequestKindValue.count);
  static const length = UnitUpdateRequestKindKnown(UnitUpdateRequestKindValue.length);
  factory UnitUpdateRequestKind.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "UnitUpdateRequestKind");
    }
    for (final value in UnitUpdateRequestKindValue.values) {
      if (value.value == json) return UnitUpdateRequestKindKnown(value);
    }
    return UnitUpdateRequestKindUnknown(json);
  }
  String toJson();
}

final class UnitUpdateRequestKindKnown extends UnitUpdateRequestKind {
  const UnitUpdateRequestKindKnown(this.value);
  final UnitUpdateRequestKindValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) => other is UnitUpdateRequestKindKnown && other.value == value;
  @override
  int get hashCode => Object.hash(UnitUpdateRequestKindKnown, value);
}

final class UnitUpdateRequestKindUnknown extends UnitUpdateRequestKind {
  const UnitUpdateRequestKindUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is UnitUpdateRequestKindUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(UnitUpdateRequestKindUnknown, rawValue);
}
