enum SalesReturnCreateResponseSalesReturnLinesItemConditionValue {
  restock("RESTOCK"),
  scrap("SCRAP");

  const SalesReturnCreateResponseSalesReturnLinesItemConditionValue(this.value);
  final String value;
}

sealed class SalesReturnCreateResponseSalesReturnLinesItemCondition {
  const SalesReturnCreateResponseSalesReturnLinesItemCondition();
  static const restock = SalesReturnCreateResponseSalesReturnLinesItemConditionKnown(
    SalesReturnCreateResponseSalesReturnLinesItemConditionValue.restock,
  );
  static const scrap = SalesReturnCreateResponseSalesReturnLinesItemConditionKnown(
    SalesReturnCreateResponseSalesReturnLinesItemConditionValue.scrap,
  );
  factory SalesReturnCreateResponseSalesReturnLinesItemCondition.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SalesReturnCreateResponseSalesReturnLinesItemCondition");
    }
    for (final value in SalesReturnCreateResponseSalesReturnLinesItemConditionValue.values) {
      if (value.value == json)
        return SalesReturnCreateResponseSalesReturnLinesItemConditionKnown(value);
    }
    return SalesReturnCreateResponseSalesReturnLinesItemConditionUnknown(json);
  }
  String toJson();
}

final class SalesReturnCreateResponseSalesReturnLinesItemConditionKnown
    extends SalesReturnCreateResponseSalesReturnLinesItemCondition {
  const SalesReturnCreateResponseSalesReturnLinesItemConditionKnown(this.value);
  final SalesReturnCreateResponseSalesReturnLinesItemConditionValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SalesReturnCreateResponseSalesReturnLinesItemConditionKnown && other.value == value;
  @override
  int get hashCode =>
      Object.hash(SalesReturnCreateResponseSalesReturnLinesItemConditionKnown, value);
}

final class SalesReturnCreateResponseSalesReturnLinesItemConditionUnknown
    extends SalesReturnCreateResponseSalesReturnLinesItemCondition {
  const SalesReturnCreateResponseSalesReturnLinesItemConditionUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SalesReturnCreateResponseSalesReturnLinesItemConditionUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(SalesReturnCreateResponseSalesReturnLinesItemConditionUnknown, rawValue);
}
