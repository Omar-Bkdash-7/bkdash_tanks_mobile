enum WageAdjustmentsListResponseAdjustmentsItemKindValue {
  advance("ADVANCE"),
  deduction("DEDUCTION"),
  bonus("BONUS"),
  overtimePay("OVERTIME_PAY");

  const WageAdjustmentsListResponseAdjustmentsItemKindValue(this.value);
  final String value;
}

sealed class WageAdjustmentsListResponseAdjustmentsItemKind {
  const WageAdjustmentsListResponseAdjustmentsItemKind();
  static const advance = WageAdjustmentsListResponseAdjustmentsItemKindKnown(
    WageAdjustmentsListResponseAdjustmentsItemKindValue.advance,
  );
  static const deduction = WageAdjustmentsListResponseAdjustmentsItemKindKnown(
    WageAdjustmentsListResponseAdjustmentsItemKindValue.deduction,
  );
  static const bonus = WageAdjustmentsListResponseAdjustmentsItemKindKnown(
    WageAdjustmentsListResponseAdjustmentsItemKindValue.bonus,
  );
  static const overtimePay = WageAdjustmentsListResponseAdjustmentsItemKindKnown(
    WageAdjustmentsListResponseAdjustmentsItemKindValue.overtimePay,
  );
  factory WageAdjustmentsListResponseAdjustmentsItemKind.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "WageAdjustmentsListResponseAdjustmentsItemKind");
    }
    for (final value in WageAdjustmentsListResponseAdjustmentsItemKindValue.values) {
      if (value.value == json) return WageAdjustmentsListResponseAdjustmentsItemKindKnown(value);
    }
    return WageAdjustmentsListResponseAdjustmentsItemKindUnknown(json);
  }
  String toJson();
}

final class WageAdjustmentsListResponseAdjustmentsItemKindKnown
    extends WageAdjustmentsListResponseAdjustmentsItemKind {
  const WageAdjustmentsListResponseAdjustmentsItemKindKnown(this.value);
  final WageAdjustmentsListResponseAdjustmentsItemKindValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is WageAdjustmentsListResponseAdjustmentsItemKindKnown && other.value == value;
  @override
  int get hashCode => Object.hash(WageAdjustmentsListResponseAdjustmentsItemKindKnown, value);
}

final class WageAdjustmentsListResponseAdjustmentsItemKindUnknown
    extends WageAdjustmentsListResponseAdjustmentsItemKind {
  const WageAdjustmentsListResponseAdjustmentsItemKindUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is WageAdjustmentsListResponseAdjustmentsItemKindUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(WageAdjustmentsListResponseAdjustmentsItemKindUnknown, rawValue);
}
