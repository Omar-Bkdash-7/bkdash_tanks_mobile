enum SalesReturnsListResponseReturnsItemLinesItemConditionValue {
  restock("RESTOCK"),
  scrap("SCRAP");

  const SalesReturnsListResponseReturnsItemLinesItemConditionValue(this.value);
  final String value;
}

sealed class SalesReturnsListResponseReturnsItemLinesItemCondition {
  const SalesReturnsListResponseReturnsItemLinesItemCondition();
  static const restock = SalesReturnsListResponseReturnsItemLinesItemConditionKnown(
    SalesReturnsListResponseReturnsItemLinesItemConditionValue.restock,
  );
  static const scrap = SalesReturnsListResponseReturnsItemLinesItemConditionKnown(
    SalesReturnsListResponseReturnsItemLinesItemConditionValue.scrap,
  );
  factory SalesReturnsListResponseReturnsItemLinesItemCondition.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SalesReturnsListResponseReturnsItemLinesItemCondition");
    }
    for (final value in SalesReturnsListResponseReturnsItemLinesItemConditionValue.values) {
      if (value.value == json)
        return SalesReturnsListResponseReturnsItemLinesItemConditionKnown(value);
    }
    return SalesReturnsListResponseReturnsItemLinesItemConditionUnknown(json);
  }
  String toJson();
}

final class SalesReturnsListResponseReturnsItemLinesItemConditionKnown
    extends SalesReturnsListResponseReturnsItemLinesItemCondition {
  const SalesReturnsListResponseReturnsItemLinesItemConditionKnown(this.value);
  final SalesReturnsListResponseReturnsItemLinesItemConditionValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SalesReturnsListResponseReturnsItemLinesItemConditionKnown && other.value == value;
  @override
  int get hashCode =>
      Object.hash(SalesReturnsListResponseReturnsItemLinesItemConditionKnown, value);
}

final class SalesReturnsListResponseReturnsItemLinesItemConditionUnknown
    extends SalesReturnsListResponseReturnsItemLinesItemCondition {
  const SalesReturnsListResponseReturnsItemLinesItemConditionUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SalesReturnsListResponseReturnsItemLinesItemConditionUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(SalesReturnsListResponseReturnsItemLinesItemConditionUnknown, rawValue);
}
