enum WageAdjustmentCreateResponseAdjustmentKindValue {
  advance("ADVANCE"),
  deduction("DEDUCTION"),
  bonus("BONUS"),
  overtimePay("OVERTIME_PAY");

  const WageAdjustmentCreateResponseAdjustmentKindValue(this.value);
  final String value;
}

sealed class WageAdjustmentCreateResponseAdjustmentKind {
  const WageAdjustmentCreateResponseAdjustmentKind();
  static const advance = WageAdjustmentCreateResponseAdjustmentKindKnown(
    WageAdjustmentCreateResponseAdjustmentKindValue.advance,
  );
  static const deduction = WageAdjustmentCreateResponseAdjustmentKindKnown(
    WageAdjustmentCreateResponseAdjustmentKindValue.deduction,
  );
  static const bonus = WageAdjustmentCreateResponseAdjustmentKindKnown(
    WageAdjustmentCreateResponseAdjustmentKindValue.bonus,
  );
  static const overtimePay = WageAdjustmentCreateResponseAdjustmentKindKnown(
    WageAdjustmentCreateResponseAdjustmentKindValue.overtimePay,
  );
  factory WageAdjustmentCreateResponseAdjustmentKind.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "WageAdjustmentCreateResponseAdjustmentKind");
    }
    for (final value in WageAdjustmentCreateResponseAdjustmentKindValue.values) {
      if (value.value == json) return WageAdjustmentCreateResponseAdjustmentKindKnown(value);
    }
    return WageAdjustmentCreateResponseAdjustmentKindUnknown(json);
  }
  String toJson();
}

final class WageAdjustmentCreateResponseAdjustmentKindKnown
    extends WageAdjustmentCreateResponseAdjustmentKind {
  const WageAdjustmentCreateResponseAdjustmentKindKnown(this.value);
  final WageAdjustmentCreateResponseAdjustmentKindValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is WageAdjustmentCreateResponseAdjustmentKindKnown && other.value == value;
  @override
  int get hashCode => Object.hash(WageAdjustmentCreateResponseAdjustmentKindKnown, value);
}

final class WageAdjustmentCreateResponseAdjustmentKindUnknown
    extends WageAdjustmentCreateResponseAdjustmentKind {
  const WageAdjustmentCreateResponseAdjustmentKindUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is WageAdjustmentCreateResponseAdjustmentKindUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(WageAdjustmentCreateResponseAdjustmentKindUnknown, rawValue);
}
