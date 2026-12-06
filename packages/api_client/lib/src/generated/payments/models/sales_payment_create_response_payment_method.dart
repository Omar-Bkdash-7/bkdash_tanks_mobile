enum SalesPaymentCreateResponsePaymentMethodValue {
  cash("CASH"),
  bankTransfer("BANK_TRANSFER"),
  other("OTHER");

  const SalesPaymentCreateResponsePaymentMethodValue(this.value);
  final String value;
}

sealed class SalesPaymentCreateResponsePaymentMethod {
  const SalesPaymentCreateResponsePaymentMethod();
  static const cash = SalesPaymentCreateResponsePaymentMethodKnown(
    SalesPaymentCreateResponsePaymentMethodValue.cash,
  );
  static const bankTransfer = SalesPaymentCreateResponsePaymentMethodKnown(
    SalesPaymentCreateResponsePaymentMethodValue.bankTransfer,
  );
  static const other = SalesPaymentCreateResponsePaymentMethodKnown(
    SalesPaymentCreateResponsePaymentMethodValue.other,
  );
  factory SalesPaymentCreateResponsePaymentMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SalesPaymentCreateResponsePaymentMethod");
    }
    for (final value in SalesPaymentCreateResponsePaymentMethodValue.values) {
      if (value.value == json) return SalesPaymentCreateResponsePaymentMethodKnown(value);
    }
    return SalesPaymentCreateResponsePaymentMethodUnknown(json);
  }
  String toJson();
}

final class SalesPaymentCreateResponsePaymentMethodKnown
    extends SalesPaymentCreateResponsePaymentMethod {
  const SalesPaymentCreateResponsePaymentMethodKnown(this.value);
  final SalesPaymentCreateResponsePaymentMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SalesPaymentCreateResponsePaymentMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SalesPaymentCreateResponsePaymentMethodKnown, value);
}

final class SalesPaymentCreateResponsePaymentMethodUnknown
    extends SalesPaymentCreateResponsePaymentMethod {
  const SalesPaymentCreateResponsePaymentMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SalesPaymentCreateResponsePaymentMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(SalesPaymentCreateResponsePaymentMethodUnknown, rawValue);
}
