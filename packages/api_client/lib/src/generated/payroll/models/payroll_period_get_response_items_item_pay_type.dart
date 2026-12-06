enum PayrollPeriodGetResponseItemsItemPayTypeValue {
  daily("DAILY"),
  monthly("MONTHLY");

  const PayrollPeriodGetResponseItemsItemPayTypeValue(this.value);
  final String value;
}

sealed class PayrollPeriodGetResponseItemsItemPayType {
  const PayrollPeriodGetResponseItemsItemPayType();
  static const daily = PayrollPeriodGetResponseItemsItemPayTypeKnown(
    PayrollPeriodGetResponseItemsItemPayTypeValue.daily,
  );
  static const monthly = PayrollPeriodGetResponseItemsItemPayTypeKnown(
    PayrollPeriodGetResponseItemsItemPayTypeValue.monthly,
  );
  factory PayrollPeriodGetResponseItemsItemPayType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "PayrollPeriodGetResponseItemsItemPayType");
    }
    for (final value in PayrollPeriodGetResponseItemsItemPayTypeValue.values) {
      if (value.value == json) return PayrollPeriodGetResponseItemsItemPayTypeKnown(value);
    }
    return PayrollPeriodGetResponseItemsItemPayTypeUnknown(json);
  }
  String toJson();
}

final class PayrollPeriodGetResponseItemsItemPayTypeKnown
    extends PayrollPeriodGetResponseItemsItemPayType {
  const PayrollPeriodGetResponseItemsItemPayTypeKnown(this.value);
  final PayrollPeriodGetResponseItemsItemPayTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is PayrollPeriodGetResponseItemsItemPayTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(PayrollPeriodGetResponseItemsItemPayTypeKnown, value);
}

final class PayrollPeriodGetResponseItemsItemPayTypeUnknown
    extends PayrollPeriodGetResponseItemsItemPayType {
  const PayrollPeriodGetResponseItemsItemPayTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is PayrollPeriodGetResponseItemsItemPayTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(PayrollPeriodGetResponseItemsItemPayTypeUnknown, rawValue);
}
