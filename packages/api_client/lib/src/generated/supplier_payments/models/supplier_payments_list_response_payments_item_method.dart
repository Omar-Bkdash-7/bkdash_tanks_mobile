enum SupplierPaymentsListResponsePaymentsItemMethodValue {
  cash("CASH"),
  bankTransfer("BANK_TRANSFER"),
  other("OTHER");

  const SupplierPaymentsListResponsePaymentsItemMethodValue(this.value);
  final String value;
}

sealed class SupplierPaymentsListResponsePaymentsItemMethod {
  const SupplierPaymentsListResponsePaymentsItemMethod();
  static const cash = SupplierPaymentsListResponsePaymentsItemMethodKnown(
    SupplierPaymentsListResponsePaymentsItemMethodValue.cash,
  );
  static const bankTransfer = SupplierPaymentsListResponsePaymentsItemMethodKnown(
    SupplierPaymentsListResponsePaymentsItemMethodValue.bankTransfer,
  );
  static const other = SupplierPaymentsListResponsePaymentsItemMethodKnown(
    SupplierPaymentsListResponsePaymentsItemMethodValue.other,
  );
  factory SupplierPaymentsListResponsePaymentsItemMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SupplierPaymentsListResponsePaymentsItemMethod");
    }
    for (final value in SupplierPaymentsListResponsePaymentsItemMethodValue.values) {
      if (value.value == json) return SupplierPaymentsListResponsePaymentsItemMethodKnown(value);
    }
    return SupplierPaymentsListResponsePaymentsItemMethodUnknown(json);
  }
  String toJson();
}

final class SupplierPaymentsListResponsePaymentsItemMethodKnown
    extends SupplierPaymentsListResponsePaymentsItemMethod {
  const SupplierPaymentsListResponsePaymentsItemMethodKnown(this.value);
  final SupplierPaymentsListResponsePaymentsItemMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SupplierPaymentsListResponsePaymentsItemMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SupplierPaymentsListResponsePaymentsItemMethodKnown, value);
}

final class SupplierPaymentsListResponsePaymentsItemMethodUnknown
    extends SupplierPaymentsListResponsePaymentsItemMethod {
  const SupplierPaymentsListResponsePaymentsItemMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SupplierPaymentsListResponsePaymentsItemMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(SupplierPaymentsListResponsePaymentsItemMethodUnknown, rawValue);
}
