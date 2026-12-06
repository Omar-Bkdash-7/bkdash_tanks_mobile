enum SupplierPaymentCreateResponsePaymentMethodValue {
  cash("CASH"),
  bankTransfer("BANK_TRANSFER"),
  other("OTHER");

  const SupplierPaymentCreateResponsePaymentMethodValue(this.value);
  final String value;
}

sealed class SupplierPaymentCreateResponsePaymentMethod {
  const SupplierPaymentCreateResponsePaymentMethod();
  static const cash = SupplierPaymentCreateResponsePaymentMethodKnown(
    SupplierPaymentCreateResponsePaymentMethodValue.cash,
  );
  static const bankTransfer = SupplierPaymentCreateResponsePaymentMethodKnown(
    SupplierPaymentCreateResponsePaymentMethodValue.bankTransfer,
  );
  static const other = SupplierPaymentCreateResponsePaymentMethodKnown(
    SupplierPaymentCreateResponsePaymentMethodValue.other,
  );
  factory SupplierPaymentCreateResponsePaymentMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SupplierPaymentCreateResponsePaymentMethod");
    }
    for (final value in SupplierPaymentCreateResponsePaymentMethodValue.values) {
      if (value.value == json) return SupplierPaymentCreateResponsePaymentMethodKnown(value);
    }
    return SupplierPaymentCreateResponsePaymentMethodUnknown(json);
  }
  String toJson();
}

final class SupplierPaymentCreateResponsePaymentMethodKnown
    extends SupplierPaymentCreateResponsePaymentMethod {
  const SupplierPaymentCreateResponsePaymentMethodKnown(this.value);
  final SupplierPaymentCreateResponsePaymentMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SupplierPaymentCreateResponsePaymentMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SupplierPaymentCreateResponsePaymentMethodKnown, value);
}

final class SupplierPaymentCreateResponsePaymentMethodUnknown
    extends SupplierPaymentCreateResponsePaymentMethod {
  const SupplierPaymentCreateResponsePaymentMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SupplierPaymentCreateResponsePaymentMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(SupplierPaymentCreateResponsePaymentMethodUnknown, rawValue);
}
