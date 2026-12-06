enum WageAdjustmentCreateRequestKindValue {
  advance("ADVANCE"),
  deduction("DEDUCTION"),
  bonus("BONUS"),
  overtimePay("OVERTIME_PAY");

  const WageAdjustmentCreateRequestKindValue(this.value);
  final String value;
}

sealed class WageAdjustmentCreateRequestKind {
  const WageAdjustmentCreateRequestKind();
  static const advance = WageAdjustmentCreateRequestKindKnown(
    WageAdjustmentCreateRequestKindValue.advance,
  );
  static const deduction = WageAdjustmentCreateRequestKindKnown(
    WageAdjustmentCreateRequestKindValue.deduction,
  );
  static const bonus = WageAdjustmentCreateRequestKindKnown(
    WageAdjustmentCreateRequestKindValue.bonus,
  );
  static const overtimePay = WageAdjustmentCreateRequestKindKnown(
    WageAdjustmentCreateRequestKindValue.overtimePay,
  );
  factory WageAdjustmentCreateRequestKind.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "WageAdjustmentCreateRequestKind");
    }
    for (final value in WageAdjustmentCreateRequestKindValue.values) {
      if (value.value == json) return WageAdjustmentCreateRequestKindKnown(value);
    }
    return WageAdjustmentCreateRequestKindUnknown(json);
  }
  String toJson();
}

final class WageAdjustmentCreateRequestKindKnown extends WageAdjustmentCreateRequestKind {
  const WageAdjustmentCreateRequestKindKnown(this.value);
  final WageAdjustmentCreateRequestKindValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is WageAdjustmentCreateRequestKindKnown && other.value == value;
  @override
  int get hashCode => Object.hash(WageAdjustmentCreateRequestKindKnown, value);
}

final class WageAdjustmentCreateRequestKindUnknown extends WageAdjustmentCreateRequestKind {
  const WageAdjustmentCreateRequestKindUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is WageAdjustmentCreateRequestKindUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(WageAdjustmentCreateRequestKindUnknown, rawValue);
}
