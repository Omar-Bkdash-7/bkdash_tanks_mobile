enum WageAdjustmentsListResponseAdjustmentsItemMethodValue {
  cash("CASH"),
  bankTransfer("BANK_TRANSFER"),
  other("OTHER");

  const WageAdjustmentsListResponseAdjustmentsItemMethodValue(this.value);
  final String value;
}

sealed class WageAdjustmentsListResponseAdjustmentsItemMethod {
  const WageAdjustmentsListResponseAdjustmentsItemMethod();
  static const cash = WageAdjustmentsListResponseAdjustmentsItemMethodKnown(
    WageAdjustmentsListResponseAdjustmentsItemMethodValue.cash,
  );
  static const bankTransfer = WageAdjustmentsListResponseAdjustmentsItemMethodKnown(
    WageAdjustmentsListResponseAdjustmentsItemMethodValue.bankTransfer,
  );
  static const other = WageAdjustmentsListResponseAdjustmentsItemMethodKnown(
    WageAdjustmentsListResponseAdjustmentsItemMethodValue.other,
  );
  factory WageAdjustmentsListResponseAdjustmentsItemMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "WageAdjustmentsListResponseAdjustmentsItemMethod");
    }
    for (final value in WageAdjustmentsListResponseAdjustmentsItemMethodValue.values) {
      if (value.value == json) return WageAdjustmentsListResponseAdjustmentsItemMethodKnown(value);
    }
    return WageAdjustmentsListResponseAdjustmentsItemMethodUnknown(json);
  }
  String toJson();
}

final class WageAdjustmentsListResponseAdjustmentsItemMethodKnown
    extends WageAdjustmentsListResponseAdjustmentsItemMethod {
  const WageAdjustmentsListResponseAdjustmentsItemMethodKnown(this.value);
  final WageAdjustmentsListResponseAdjustmentsItemMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is WageAdjustmentsListResponseAdjustmentsItemMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(WageAdjustmentsListResponseAdjustmentsItemMethodKnown, value);
}

final class WageAdjustmentsListResponseAdjustmentsItemMethodUnknown
    extends WageAdjustmentsListResponseAdjustmentsItemMethod {
  const WageAdjustmentsListResponseAdjustmentsItemMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is WageAdjustmentsListResponseAdjustmentsItemMethodUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(WageAdjustmentsListResponseAdjustmentsItemMethodUnknown, rawValue);
}
