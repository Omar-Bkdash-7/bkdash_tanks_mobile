enum SalesStatementResponseEntriesItemEntryTypeValue {
  openingBalance("OPENING_BALANCE"),
  invoice("INVOICE"),
  invoiceCancel("INVOICE_CANCEL"),
  payment("PAYMENT"),
  paymentVoid("PAYMENT_VOID"),
  returnCredit("RETURN_CREDIT"),
  adjustment("ADJUSTMENT"),
  writeOff("WRITE_OFF");

  const SalesStatementResponseEntriesItemEntryTypeValue(this.value);
  final String value;
}

sealed class SalesStatementResponseEntriesItemEntryType {
  const SalesStatementResponseEntriesItemEntryType();
  static const openingBalance = SalesStatementResponseEntriesItemEntryTypeKnown(
    SalesStatementResponseEntriesItemEntryTypeValue.openingBalance,
  );
  static const invoice = SalesStatementResponseEntriesItemEntryTypeKnown(
    SalesStatementResponseEntriesItemEntryTypeValue.invoice,
  );
  static const invoiceCancel = SalesStatementResponseEntriesItemEntryTypeKnown(
    SalesStatementResponseEntriesItemEntryTypeValue.invoiceCancel,
  );
  static const payment = SalesStatementResponseEntriesItemEntryTypeKnown(
    SalesStatementResponseEntriesItemEntryTypeValue.payment,
  );
  static const paymentVoid = SalesStatementResponseEntriesItemEntryTypeKnown(
    SalesStatementResponseEntriesItemEntryTypeValue.paymentVoid,
  );
  static const returnCredit = SalesStatementResponseEntriesItemEntryTypeKnown(
    SalesStatementResponseEntriesItemEntryTypeValue.returnCredit,
  );
  static const adjustment = SalesStatementResponseEntriesItemEntryTypeKnown(
    SalesStatementResponseEntriesItemEntryTypeValue.adjustment,
  );
  static const writeOff = SalesStatementResponseEntriesItemEntryTypeKnown(
    SalesStatementResponseEntriesItemEntryTypeValue.writeOff,
  );
  factory SalesStatementResponseEntriesItemEntryType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SalesStatementResponseEntriesItemEntryType");
    }
    for (final value in SalesStatementResponseEntriesItemEntryTypeValue.values) {
      if (value.value == json) return SalesStatementResponseEntriesItemEntryTypeKnown(value);
    }
    return SalesStatementResponseEntriesItemEntryTypeUnknown(json);
  }
  String toJson();
}

final class SalesStatementResponseEntriesItemEntryTypeKnown
    extends SalesStatementResponseEntriesItemEntryType {
  const SalesStatementResponseEntriesItemEntryTypeKnown(this.value);
  final SalesStatementResponseEntriesItemEntryTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SalesStatementResponseEntriesItemEntryTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SalesStatementResponseEntriesItemEntryTypeKnown, value);
}

final class SalesStatementResponseEntriesItemEntryTypeUnknown
    extends SalesStatementResponseEntriesItemEntryType {
  const SalesStatementResponseEntriesItemEntryTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SalesStatementResponseEntriesItemEntryTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(SalesStatementResponseEntriesItemEntryTypeUnknown, rawValue);
}
