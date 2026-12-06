enum SalesPaymentsListResponsePaymentsItemMethodValue {
  cash("CASH"),
  bankTransfer("BANK_TRANSFER"),
  other("OTHER");

  const SalesPaymentsListResponsePaymentsItemMethodValue(this.value);
  final String value;
}

sealed class SalesPaymentsListResponsePaymentsItemMethod {
  const SalesPaymentsListResponsePaymentsItemMethod();
  static const cash = SalesPaymentsListResponsePaymentsItemMethodKnown(
    SalesPaymentsListResponsePaymentsItemMethodValue.cash,
  );
  static const bankTransfer = SalesPaymentsListResponsePaymentsItemMethodKnown(
    SalesPaymentsListResponsePaymentsItemMethodValue.bankTransfer,
  );
  static const other = SalesPaymentsListResponsePaymentsItemMethodKnown(
    SalesPaymentsListResponsePaymentsItemMethodValue.other,
  );
  factory SalesPaymentsListResponsePaymentsItemMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SalesPaymentsListResponsePaymentsItemMethod");
    }
    for (final value in SalesPaymentsListResponsePaymentsItemMethodValue.values) {
      if (value.value == json) return SalesPaymentsListResponsePaymentsItemMethodKnown(value);
    }
    return SalesPaymentsListResponsePaymentsItemMethodUnknown(json);
  }
  String toJson();
}

final class SalesPaymentsListResponsePaymentsItemMethodKnown
    extends SalesPaymentsListResponsePaymentsItemMethod {
  const SalesPaymentsListResponsePaymentsItemMethodKnown(this.value);
  final SalesPaymentsListResponsePaymentsItemMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SalesPaymentsListResponsePaymentsItemMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SalesPaymentsListResponsePaymentsItemMethodKnown, value);
}

final class SalesPaymentsListResponsePaymentsItemMethodUnknown
    extends SalesPaymentsListResponsePaymentsItemMethod {
  const SalesPaymentsListResponsePaymentsItemMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SalesPaymentsListResponsePaymentsItemMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(SalesPaymentsListResponsePaymentsItemMethodUnknown, rawValue);
}
