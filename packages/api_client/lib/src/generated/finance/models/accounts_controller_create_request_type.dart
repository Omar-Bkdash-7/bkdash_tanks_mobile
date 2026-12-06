enum AccountsControllerCreateRequestTypeValue {
  cash("CASH"),
  bank("BANK");

  const AccountsControllerCreateRequestTypeValue(this.value);
  final String value;
}

sealed class AccountsControllerCreateRequestType {
  const AccountsControllerCreateRequestType();
  static const cash = AccountsControllerCreateRequestTypeKnown(
    AccountsControllerCreateRequestTypeValue.cash,
  );
  static const bank = AccountsControllerCreateRequestTypeKnown(
    AccountsControllerCreateRequestTypeValue.bank,
  );
  factory AccountsControllerCreateRequestType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "AccountsControllerCreateRequestType");
    }
    for (final value in AccountsControllerCreateRequestTypeValue.values) {
      if (value.value == json) return AccountsControllerCreateRequestTypeKnown(value);
    }
    return AccountsControllerCreateRequestTypeUnknown(json);
  }
  String toJson();
}

final class AccountsControllerCreateRequestTypeKnown extends AccountsControllerCreateRequestType {
  const AccountsControllerCreateRequestTypeKnown(this.value);
  final AccountsControllerCreateRequestTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is AccountsControllerCreateRequestTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(AccountsControllerCreateRequestTypeKnown, value);
}

final class AccountsControllerCreateRequestTypeUnknown extends AccountsControllerCreateRequestType {
  const AccountsControllerCreateRequestTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is AccountsControllerCreateRequestTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(AccountsControllerCreateRequestTypeUnknown, rawValue);
}
