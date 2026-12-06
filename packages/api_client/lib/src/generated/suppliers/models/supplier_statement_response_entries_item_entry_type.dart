enum SupplierStatementResponseEntriesItemEntryTypeValue {
  openingBalance("OPENING_BALANCE"),
  invoice("INVOICE"),
  invoiceCancel("INVOICE_CANCEL"),
  payment("PAYMENT"),
  paymentVoid("PAYMENT_VOID"),
  adjustment("ADJUSTMENT");

  const SupplierStatementResponseEntriesItemEntryTypeValue(this.value);
  final String value;
}

sealed class SupplierStatementResponseEntriesItemEntryType {
  const SupplierStatementResponseEntriesItemEntryType();
  static const openingBalance = SupplierStatementResponseEntriesItemEntryTypeKnown(
    SupplierStatementResponseEntriesItemEntryTypeValue.openingBalance,
  );
  static const invoice = SupplierStatementResponseEntriesItemEntryTypeKnown(
    SupplierStatementResponseEntriesItemEntryTypeValue.invoice,
  );
  static const invoiceCancel = SupplierStatementResponseEntriesItemEntryTypeKnown(
    SupplierStatementResponseEntriesItemEntryTypeValue.invoiceCancel,
  );
  static const payment = SupplierStatementResponseEntriesItemEntryTypeKnown(
    SupplierStatementResponseEntriesItemEntryTypeValue.payment,
  );
  static const paymentVoid = SupplierStatementResponseEntriesItemEntryTypeKnown(
    SupplierStatementResponseEntriesItemEntryTypeValue.paymentVoid,
  );
  static const adjustment = SupplierStatementResponseEntriesItemEntryTypeKnown(
    SupplierStatementResponseEntriesItemEntryTypeValue.adjustment,
  );
  factory SupplierStatementResponseEntriesItemEntryType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SupplierStatementResponseEntriesItemEntryType");
    }
    for (final value in SupplierStatementResponseEntriesItemEntryTypeValue.values) {
      if (value.value == json) return SupplierStatementResponseEntriesItemEntryTypeKnown(value);
    }
    return SupplierStatementResponseEntriesItemEntryTypeUnknown(json);
  }
  String toJson();
}

final class SupplierStatementResponseEntriesItemEntryTypeKnown
    extends SupplierStatementResponseEntriesItemEntryType {
  const SupplierStatementResponseEntriesItemEntryTypeKnown(this.value);
  final SupplierStatementResponseEntriesItemEntryTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SupplierStatementResponseEntriesItemEntryTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SupplierStatementResponseEntriesItemEntryTypeKnown, value);
}

final class SupplierStatementResponseEntriesItemEntryTypeUnknown
    extends SupplierStatementResponseEntriesItemEntryType {
  const SupplierStatementResponseEntriesItemEntryTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SupplierStatementResponseEntriesItemEntryTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(SupplierStatementResponseEntriesItemEntryTypeUnknown, rawValue);
}
