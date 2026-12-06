enum StockAdjustmentsControllerCreateRequestTypeValue {
  opening("OPENING"),
  stocktake("STOCKTAKE"),
  manual("MANUAL");

  const StockAdjustmentsControllerCreateRequestTypeValue(this.value);
  final String value;
}

sealed class StockAdjustmentsControllerCreateRequestType {
  const StockAdjustmentsControllerCreateRequestType();
  static const opening = StockAdjustmentsControllerCreateRequestTypeKnown(
    StockAdjustmentsControllerCreateRequestTypeValue.opening,
  );
  static const stocktake = StockAdjustmentsControllerCreateRequestTypeKnown(
    StockAdjustmentsControllerCreateRequestTypeValue.stocktake,
  );
  static const manual = StockAdjustmentsControllerCreateRequestTypeKnown(
    StockAdjustmentsControllerCreateRequestTypeValue.manual,
  );
  factory StockAdjustmentsControllerCreateRequestType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "StockAdjustmentsControllerCreateRequestType");
    }
    for (final value in StockAdjustmentsControllerCreateRequestTypeValue.values) {
      if (value.value == json) return StockAdjustmentsControllerCreateRequestTypeKnown(value);
    }
    return StockAdjustmentsControllerCreateRequestTypeUnknown(json);
  }
  String toJson();
}

final class StockAdjustmentsControllerCreateRequestTypeKnown
    extends StockAdjustmentsControllerCreateRequestType {
  const StockAdjustmentsControllerCreateRequestTypeKnown(this.value);
  final StockAdjustmentsControllerCreateRequestTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is StockAdjustmentsControllerCreateRequestTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(StockAdjustmentsControllerCreateRequestTypeKnown, value);
}

final class StockAdjustmentsControllerCreateRequestTypeUnknown
    extends StockAdjustmentsControllerCreateRequestType {
  const StockAdjustmentsControllerCreateRequestTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is StockAdjustmentsControllerCreateRequestTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(StockAdjustmentsControllerCreateRequestTypeUnknown, rawValue);
}
