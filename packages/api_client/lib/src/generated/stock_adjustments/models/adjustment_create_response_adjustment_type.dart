enum AdjustmentCreateResponseAdjustmentTypeValue {
  opening("OPENING"),
  stocktake("STOCKTAKE"),
  manual("MANUAL");

  const AdjustmentCreateResponseAdjustmentTypeValue(this.value);
  final String value;
}

sealed class AdjustmentCreateResponseAdjustmentType {
  const AdjustmentCreateResponseAdjustmentType();
  static const opening = AdjustmentCreateResponseAdjustmentTypeKnown(
    AdjustmentCreateResponseAdjustmentTypeValue.opening,
  );
  static const stocktake = AdjustmentCreateResponseAdjustmentTypeKnown(
    AdjustmentCreateResponseAdjustmentTypeValue.stocktake,
  );
  static const manual = AdjustmentCreateResponseAdjustmentTypeKnown(
    AdjustmentCreateResponseAdjustmentTypeValue.manual,
  );
  factory AdjustmentCreateResponseAdjustmentType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "AdjustmentCreateResponseAdjustmentType");
    }
    for (final value in AdjustmentCreateResponseAdjustmentTypeValue.values) {
      if (value.value == json) return AdjustmentCreateResponseAdjustmentTypeKnown(value);
    }
    return AdjustmentCreateResponseAdjustmentTypeUnknown(json);
  }
  String toJson();
}

final class AdjustmentCreateResponseAdjustmentTypeKnown
    extends AdjustmentCreateResponseAdjustmentType {
  const AdjustmentCreateResponseAdjustmentTypeKnown(this.value);
  final AdjustmentCreateResponseAdjustmentTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is AdjustmentCreateResponseAdjustmentTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(AdjustmentCreateResponseAdjustmentTypeKnown, value);
}

final class AdjustmentCreateResponseAdjustmentTypeUnknown
    extends AdjustmentCreateResponseAdjustmentType {
  const AdjustmentCreateResponseAdjustmentTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is AdjustmentCreateResponseAdjustmentTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(AdjustmentCreateResponseAdjustmentTypeUnknown, rawValue);
}
