enum FinanceAccountsListResponseAccountsItemTypeValue {
  cash("CASH"),
  bank("BANK");

  const FinanceAccountsListResponseAccountsItemTypeValue(this.value);
  final String value;
}

sealed class FinanceAccountsListResponseAccountsItemType {
  const FinanceAccountsListResponseAccountsItemType();
  static const cash = FinanceAccountsListResponseAccountsItemTypeKnown(
    FinanceAccountsListResponseAccountsItemTypeValue.cash,
  );
  static const bank = FinanceAccountsListResponseAccountsItemTypeKnown(
    FinanceAccountsListResponseAccountsItemTypeValue.bank,
  );
  factory FinanceAccountsListResponseAccountsItemType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "FinanceAccountsListResponseAccountsItemType");
    }
    for (final value in FinanceAccountsListResponseAccountsItemTypeValue.values) {
      if (value.value == json) return FinanceAccountsListResponseAccountsItemTypeKnown(value);
    }
    return FinanceAccountsListResponseAccountsItemTypeUnknown(json);
  }
  String toJson();
}

final class FinanceAccountsListResponseAccountsItemTypeKnown
    extends FinanceAccountsListResponseAccountsItemType {
  const FinanceAccountsListResponseAccountsItemTypeKnown(this.value);
  final FinanceAccountsListResponseAccountsItemTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is FinanceAccountsListResponseAccountsItemTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(FinanceAccountsListResponseAccountsItemTypeKnown, value);
}

final class FinanceAccountsListResponseAccountsItemTypeUnknown
    extends FinanceAccountsListResponseAccountsItemType {
  const FinanceAccountsListResponseAccountsItemTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is FinanceAccountsListResponseAccountsItemTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(FinanceAccountsListResponseAccountsItemTypeUnknown, rawValue);
}
