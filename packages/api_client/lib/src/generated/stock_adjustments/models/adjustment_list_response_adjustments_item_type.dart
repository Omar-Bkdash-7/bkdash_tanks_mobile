enum AdjustmentListResponseAdjustmentsItemTypeValue {
  opening("OPENING"),
  stocktake("STOCKTAKE"),
  manual("MANUAL");

  const AdjustmentListResponseAdjustmentsItemTypeValue(this.value);
  final String value;
}

sealed class AdjustmentListResponseAdjustmentsItemType {
  const AdjustmentListResponseAdjustmentsItemType();
  static const opening = AdjustmentListResponseAdjustmentsItemTypeKnown(
    AdjustmentListResponseAdjustmentsItemTypeValue.opening,
  );
  static const stocktake = AdjustmentListResponseAdjustmentsItemTypeKnown(
    AdjustmentListResponseAdjustmentsItemTypeValue.stocktake,
  );
  static const manual = AdjustmentListResponseAdjustmentsItemTypeKnown(
    AdjustmentListResponseAdjustmentsItemTypeValue.manual,
  );
  factory AdjustmentListResponseAdjustmentsItemType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "AdjustmentListResponseAdjustmentsItemType");
    }
    for (final value in AdjustmentListResponseAdjustmentsItemTypeValue.values) {
      if (value.value == json) return AdjustmentListResponseAdjustmentsItemTypeKnown(value);
    }
    return AdjustmentListResponseAdjustmentsItemTypeUnknown(json);
  }
  String toJson();
}

final class AdjustmentListResponseAdjustmentsItemTypeKnown
    extends AdjustmentListResponseAdjustmentsItemType {
  const AdjustmentListResponseAdjustmentsItemTypeKnown(this.value);
  final AdjustmentListResponseAdjustmentsItemTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is AdjustmentListResponseAdjustmentsItemTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(AdjustmentListResponseAdjustmentsItemTypeKnown, value);
}

final class AdjustmentListResponseAdjustmentsItemTypeUnknown
    extends AdjustmentListResponseAdjustmentsItemType {
  const AdjustmentListResponseAdjustmentsItemTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is AdjustmentListResponseAdjustmentsItemTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(AdjustmentListResponseAdjustmentsItemTypeUnknown, rawValue);
}
