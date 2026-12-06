enum SupplierOpeningBalanceResponseEntryEntryTypeValue {
  openingBalance("OPENING_BALANCE"),
  invoice("INVOICE"),
  invoiceCancel("INVOICE_CANCEL"),
  payment("PAYMENT"),
  paymentVoid("PAYMENT_VOID"),
  adjustment("ADJUSTMENT");

  const SupplierOpeningBalanceResponseEntryEntryTypeValue(this.value);
  final String value;
}

sealed class SupplierOpeningBalanceResponseEntryEntryType {
  const SupplierOpeningBalanceResponseEntryEntryType();
  static const openingBalance = SupplierOpeningBalanceResponseEntryEntryTypeKnown(
    SupplierOpeningBalanceResponseEntryEntryTypeValue.openingBalance,
  );
  static const invoice = SupplierOpeningBalanceResponseEntryEntryTypeKnown(
    SupplierOpeningBalanceResponseEntryEntryTypeValue.invoice,
  );
  static const invoiceCancel = SupplierOpeningBalanceResponseEntryEntryTypeKnown(
    SupplierOpeningBalanceResponseEntryEntryTypeValue.invoiceCancel,
  );
  static const payment = SupplierOpeningBalanceResponseEntryEntryTypeKnown(
    SupplierOpeningBalanceResponseEntryEntryTypeValue.payment,
  );
  static const paymentVoid = SupplierOpeningBalanceResponseEntryEntryTypeKnown(
    SupplierOpeningBalanceResponseEntryEntryTypeValue.paymentVoid,
  );
  static const adjustment = SupplierOpeningBalanceResponseEntryEntryTypeKnown(
    SupplierOpeningBalanceResponseEntryEntryTypeValue.adjustment,
  );
  factory SupplierOpeningBalanceResponseEntryEntryType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SupplierOpeningBalanceResponseEntryEntryType");
    }
    for (final value in SupplierOpeningBalanceResponseEntryEntryTypeValue.values) {
      if (value.value == json) return SupplierOpeningBalanceResponseEntryEntryTypeKnown(value);
    }
    return SupplierOpeningBalanceResponseEntryEntryTypeUnknown(json);
  }
  String toJson();
}

final class SupplierOpeningBalanceResponseEntryEntryTypeKnown
    extends SupplierOpeningBalanceResponseEntryEntryType {
  const SupplierOpeningBalanceResponseEntryEntryTypeKnown(this.value);
  final SupplierOpeningBalanceResponseEntryEntryTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SupplierOpeningBalanceResponseEntryEntryTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SupplierOpeningBalanceResponseEntryEntryTypeKnown, value);
}

final class SupplierOpeningBalanceResponseEntryEntryTypeUnknown
    extends SupplierOpeningBalanceResponseEntryEntryType {
  const SupplierOpeningBalanceResponseEntryEntryTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SupplierOpeningBalanceResponseEntryEntryTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(SupplierOpeningBalanceResponseEntryEntryTypeUnknown, rawValue);
}
