enum WageAdjustmentCreateResponseAdjustmentMethodValue {
  cash("CASH"),
  bankTransfer("BANK_TRANSFER"),
  other("OTHER");

  const WageAdjustmentCreateResponseAdjustmentMethodValue(this.value);
  final String value;
}

sealed class WageAdjustmentCreateResponseAdjustmentMethod {
  const WageAdjustmentCreateResponseAdjustmentMethod();
  static const cash = WageAdjustmentCreateResponseAdjustmentMethodKnown(
    WageAdjustmentCreateResponseAdjustmentMethodValue.cash,
  );
  static const bankTransfer = WageAdjustmentCreateResponseAdjustmentMethodKnown(
    WageAdjustmentCreateResponseAdjustmentMethodValue.bankTransfer,
  );
  static const other = WageAdjustmentCreateResponseAdjustmentMethodKnown(
    WageAdjustmentCreateResponseAdjustmentMethodValue.other,
  );
  factory WageAdjustmentCreateResponseAdjustmentMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "WageAdjustmentCreateResponseAdjustmentMethod");
    }
    for (final value in WageAdjustmentCreateResponseAdjustmentMethodValue.values) {
      if (value.value == json) return WageAdjustmentCreateResponseAdjustmentMethodKnown(value);
    }
    return WageAdjustmentCreateResponseAdjustmentMethodUnknown(json);
  }
  String toJson();
}

final class WageAdjustmentCreateResponseAdjustmentMethodKnown
    extends WageAdjustmentCreateResponseAdjustmentMethod {
  const WageAdjustmentCreateResponseAdjustmentMethodKnown(this.value);
  final WageAdjustmentCreateResponseAdjustmentMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is WageAdjustmentCreateResponseAdjustmentMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(WageAdjustmentCreateResponseAdjustmentMethodKnown, value);
}

final class WageAdjustmentCreateResponseAdjustmentMethodUnknown
    extends WageAdjustmentCreateResponseAdjustmentMethod {
  const WageAdjustmentCreateResponseAdjustmentMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is WageAdjustmentCreateResponseAdjustmentMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(WageAdjustmentCreateResponseAdjustmentMethodUnknown, rawValue);
}
