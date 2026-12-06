enum LedgerListResponseMovementsItemSourceTypeValue {
  purchaseInvoice("PURCHASE_INVOICE"),
  productionRun("PRODUCTION_RUN"),
  fuelUsage("FUEL_USAGE"),
  salesInvoice("SALES_INVOICE"),
  salesReturn("SALES_RETURN"),
  stockAdjustment("STOCK_ADJUSTMENT");

  const LedgerListResponseMovementsItemSourceTypeValue(this.value);
  final String value;
}

sealed class LedgerListResponseMovementsItemSourceType {
  const LedgerListResponseMovementsItemSourceType();
  static const purchaseInvoice = LedgerListResponseMovementsItemSourceTypeKnown(
    LedgerListResponseMovementsItemSourceTypeValue.purchaseInvoice,
  );
  static const productionRun = LedgerListResponseMovementsItemSourceTypeKnown(
    LedgerListResponseMovementsItemSourceTypeValue.productionRun,
  );
  static const fuelUsage = LedgerListResponseMovementsItemSourceTypeKnown(
    LedgerListResponseMovementsItemSourceTypeValue.fuelUsage,
  );
  static const salesInvoice = LedgerListResponseMovementsItemSourceTypeKnown(
    LedgerListResponseMovementsItemSourceTypeValue.salesInvoice,
  );
  static const salesReturn = LedgerListResponseMovementsItemSourceTypeKnown(
    LedgerListResponseMovementsItemSourceTypeValue.salesReturn,
  );
  static const stockAdjustment = LedgerListResponseMovementsItemSourceTypeKnown(
    LedgerListResponseMovementsItemSourceTypeValue.stockAdjustment,
  );
  factory LedgerListResponseMovementsItemSourceType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "LedgerListResponseMovementsItemSourceType");
    }
    for (final value in LedgerListResponseMovementsItemSourceTypeValue.values) {
      if (value.value == json) return LedgerListResponseMovementsItemSourceTypeKnown(value);
    }
    return LedgerListResponseMovementsItemSourceTypeUnknown(json);
  }
  String toJson();
}

final class LedgerListResponseMovementsItemSourceTypeKnown
    extends LedgerListResponseMovementsItemSourceType {
  const LedgerListResponseMovementsItemSourceTypeKnown(this.value);
  final LedgerListResponseMovementsItemSourceTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is LedgerListResponseMovementsItemSourceTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(LedgerListResponseMovementsItemSourceTypeKnown, value);
}

final class LedgerListResponseMovementsItemSourceTypeUnknown
    extends LedgerListResponseMovementsItemSourceType {
  const LedgerListResponseMovementsItemSourceTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is LedgerListResponseMovementsItemSourceTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(LedgerListResponseMovementsItemSourceTypeUnknown, rawValue);
}
