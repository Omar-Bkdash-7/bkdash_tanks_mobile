enum SalesOpeningBalanceResponseEntryEntryTypeValue {
  openingBalance("OPENING_BALANCE"),
  invoice("INVOICE"),
  invoiceCancel("INVOICE_CANCEL"),
  payment("PAYMENT"),
  paymentVoid("PAYMENT_VOID"),
  returnCredit("RETURN_CREDIT"),
  adjustment("ADJUSTMENT"),
  writeOff("WRITE_OFF");

  const SalesOpeningBalanceResponseEntryEntryTypeValue(this.value);
  final String value;
}

sealed class SalesOpeningBalanceResponseEntryEntryType {
  const SalesOpeningBalanceResponseEntryEntryType();
  static const openingBalance = SalesOpeningBalanceResponseEntryEntryTypeKnown(
    SalesOpeningBalanceResponseEntryEntryTypeValue.openingBalance,
  );
  static const invoice = SalesOpeningBalanceResponseEntryEntryTypeKnown(
    SalesOpeningBalanceResponseEntryEntryTypeValue.invoice,
  );
  static const invoiceCancel = SalesOpeningBalanceResponseEntryEntryTypeKnown(
    SalesOpeningBalanceResponseEntryEntryTypeValue.invoiceCancel,
  );
  static const payment = SalesOpeningBalanceResponseEntryEntryTypeKnown(
    SalesOpeningBalanceResponseEntryEntryTypeValue.payment,
  );
  static const paymentVoid = SalesOpeningBalanceResponseEntryEntryTypeKnown(
    SalesOpeningBalanceResponseEntryEntryTypeValue.paymentVoid,
  );
  static const returnCredit = SalesOpeningBalanceResponseEntryEntryTypeKnown(
    SalesOpeningBalanceResponseEntryEntryTypeValue.returnCredit,
  );
  static const adjustment = SalesOpeningBalanceResponseEntryEntryTypeKnown(
    SalesOpeningBalanceResponseEntryEntryTypeValue.adjustment,
  );
  static const writeOff = SalesOpeningBalanceResponseEntryEntryTypeKnown(
    SalesOpeningBalanceResponseEntryEntryTypeValue.writeOff,
  );
  factory SalesOpeningBalanceResponseEntryEntryType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SalesOpeningBalanceResponseEntryEntryType");
    }
    for (final value in SalesOpeningBalanceResponseEntryEntryTypeValue.values) {
      if (value.value == json) return SalesOpeningBalanceResponseEntryEntryTypeKnown(value);
    }
    return SalesOpeningBalanceResponseEntryEntryTypeUnknown(json);
  }
  String toJson();
}

final class SalesOpeningBalanceResponseEntryEntryTypeKnown
    extends SalesOpeningBalanceResponseEntryEntryType {
  const SalesOpeningBalanceResponseEntryEntryTypeKnown(this.value);
  final SalesOpeningBalanceResponseEntryEntryTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SalesOpeningBalanceResponseEntryEntryTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SalesOpeningBalanceResponseEntryEntryTypeKnown, value);
}

final class SalesOpeningBalanceResponseEntryEntryTypeUnknown
    extends SalesOpeningBalanceResponseEntryEntryType {
  const SalesOpeningBalanceResponseEntryEntryTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SalesOpeningBalanceResponseEntryEntryTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(SalesOpeningBalanceResponseEntryEntryTypeUnknown, rawValue);
}
