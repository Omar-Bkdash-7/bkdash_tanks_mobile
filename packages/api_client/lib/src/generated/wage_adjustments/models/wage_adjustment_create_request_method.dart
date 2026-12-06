enum WageAdjustmentCreateRequestMethodValue {
  cash("CASH"),
  bankTransfer("BANK_TRANSFER"),
  other("OTHER");

  const WageAdjustmentCreateRequestMethodValue(this.value);
  final String value;
}

sealed class WageAdjustmentCreateRequestMethod {
  const WageAdjustmentCreateRequestMethod();
  static const cash = WageAdjustmentCreateRequestMethodKnown(
    WageAdjustmentCreateRequestMethodValue.cash,
  );
  static const bankTransfer = WageAdjustmentCreateRequestMethodKnown(
    WageAdjustmentCreateRequestMethodValue.bankTransfer,
  );
  static const other = WageAdjustmentCreateRequestMethodKnown(
    WageAdjustmentCreateRequestMethodValue.other,
  );
  factory WageAdjustmentCreateRequestMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "WageAdjustmentCreateRequestMethod");
    }
    for (final value in WageAdjustmentCreateRequestMethodValue.values) {
      if (value.value == json) return WageAdjustmentCreateRequestMethodKnown(value);
    }
    return WageAdjustmentCreateRequestMethodUnknown(json);
  }
  String toJson();
}

final class WageAdjustmentCreateRequestMethodKnown extends WageAdjustmentCreateRequestMethod {
  const WageAdjustmentCreateRequestMethodKnown(this.value);
  final WageAdjustmentCreateRequestMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is WageAdjustmentCreateRequestMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(WageAdjustmentCreateRequestMethodKnown, value);
}

final class WageAdjustmentCreateRequestMethodUnknown extends WageAdjustmentCreateRequestMethod {
  const WageAdjustmentCreateRequestMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is WageAdjustmentCreateRequestMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(WageAdjustmentCreateRequestMethodUnknown, rawValue);
}
