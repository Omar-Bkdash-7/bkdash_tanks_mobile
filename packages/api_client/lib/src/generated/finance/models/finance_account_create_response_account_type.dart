enum FinanceAccountCreateResponseAccountTypeValue {
  cash("CASH"),
  bank("BANK");

  const FinanceAccountCreateResponseAccountTypeValue(this.value);
  final String value;
}

sealed class FinanceAccountCreateResponseAccountType {
  const FinanceAccountCreateResponseAccountType();
  static const cash = FinanceAccountCreateResponseAccountTypeKnown(
    FinanceAccountCreateResponseAccountTypeValue.cash,
  );
  static const bank = FinanceAccountCreateResponseAccountTypeKnown(
    FinanceAccountCreateResponseAccountTypeValue.bank,
  );
  factory FinanceAccountCreateResponseAccountType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "FinanceAccountCreateResponseAccountType");
    }
    for (final value in FinanceAccountCreateResponseAccountTypeValue.values) {
      if (value.value == json) return FinanceAccountCreateResponseAccountTypeKnown(value);
    }
    return FinanceAccountCreateResponseAccountTypeUnknown(json);
  }
  String toJson();
}

final class FinanceAccountCreateResponseAccountTypeKnown
    extends FinanceAccountCreateResponseAccountType {
  const FinanceAccountCreateResponseAccountTypeKnown(this.value);
  final FinanceAccountCreateResponseAccountTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is FinanceAccountCreateResponseAccountTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(FinanceAccountCreateResponseAccountTypeKnown, value);
}

final class FinanceAccountCreateResponseAccountTypeUnknown
    extends FinanceAccountCreateResponseAccountType {
  const FinanceAccountCreateResponseAccountTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is FinanceAccountCreateResponseAccountTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(FinanceAccountCreateResponseAccountTypeUnknown, rawValue);
}
