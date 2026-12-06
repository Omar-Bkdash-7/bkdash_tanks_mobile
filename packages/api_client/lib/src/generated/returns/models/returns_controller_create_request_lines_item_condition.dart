enum ReturnsControllerCreateRequestLinesItemConditionValue {
  restock("RESTOCK"),
  scrap("SCRAP");

  const ReturnsControllerCreateRequestLinesItemConditionValue(this.value);
  final String value;
}

sealed class ReturnsControllerCreateRequestLinesItemCondition {
  const ReturnsControllerCreateRequestLinesItemCondition();
  static const restock = ReturnsControllerCreateRequestLinesItemConditionKnown(
    ReturnsControllerCreateRequestLinesItemConditionValue.restock,
  );
  static const scrap = ReturnsControllerCreateRequestLinesItemConditionKnown(
    ReturnsControllerCreateRequestLinesItemConditionValue.scrap,
  );
  factory ReturnsControllerCreateRequestLinesItemCondition.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "ReturnsControllerCreateRequestLinesItemCondition");
    }
    for (final value in ReturnsControllerCreateRequestLinesItemConditionValue.values) {
      if (value.value == json) return ReturnsControllerCreateRequestLinesItemConditionKnown(value);
    }
    return ReturnsControllerCreateRequestLinesItemConditionUnknown(json);
  }
  String toJson();
}

final class ReturnsControllerCreateRequestLinesItemConditionKnown
    extends ReturnsControllerCreateRequestLinesItemCondition {
  const ReturnsControllerCreateRequestLinesItemConditionKnown(this.value);
  final ReturnsControllerCreateRequestLinesItemConditionValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is ReturnsControllerCreateRequestLinesItemConditionKnown && other.value == value;
  @override
  int get hashCode => Object.hash(ReturnsControllerCreateRequestLinesItemConditionKnown, value);
}

final class ReturnsControllerCreateRequestLinesItemConditionUnknown
    extends ReturnsControllerCreateRequestLinesItemCondition {
  const ReturnsControllerCreateRequestLinesItemConditionUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is ReturnsControllerCreateRequestLinesItemConditionUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(ReturnsControllerCreateRequestLinesItemConditionUnknown, rawValue);
}
