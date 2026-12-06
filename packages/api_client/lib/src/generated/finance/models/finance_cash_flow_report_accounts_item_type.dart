enum FinanceCashFlowReportAccountsItemTypeValue {
  cash("CASH"),
  bank("BANK");

  const FinanceCashFlowReportAccountsItemTypeValue(this.value);
  final String value;
}

sealed class FinanceCashFlowReportAccountsItemType {
  const FinanceCashFlowReportAccountsItemType();
  static const cash = FinanceCashFlowReportAccountsItemTypeKnown(
    FinanceCashFlowReportAccountsItemTypeValue.cash,
  );
  static const bank = FinanceCashFlowReportAccountsItemTypeKnown(
    FinanceCashFlowReportAccountsItemTypeValue.bank,
  );
  factory FinanceCashFlowReportAccountsItemType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "FinanceCashFlowReportAccountsItemType");
    }
    for (final value in FinanceCashFlowReportAccountsItemTypeValue.values) {
      if (value.value == json) return FinanceCashFlowReportAccountsItemTypeKnown(value);
    }
    return FinanceCashFlowReportAccountsItemTypeUnknown(json);
  }
  String toJson();
}

final class FinanceCashFlowReportAccountsItemTypeKnown
    extends FinanceCashFlowReportAccountsItemType {
  const FinanceCashFlowReportAccountsItemTypeKnown(this.value);
  final FinanceCashFlowReportAccountsItemTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is FinanceCashFlowReportAccountsItemTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(FinanceCashFlowReportAccountsItemTypeKnown, value);
}

final class FinanceCashFlowReportAccountsItemTypeUnknown
    extends FinanceCashFlowReportAccountsItemType {
  const FinanceCashFlowReportAccountsItemTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is FinanceCashFlowReportAccountsItemTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(FinanceCashFlowReportAccountsItemTypeUnknown, rawValue);
}
