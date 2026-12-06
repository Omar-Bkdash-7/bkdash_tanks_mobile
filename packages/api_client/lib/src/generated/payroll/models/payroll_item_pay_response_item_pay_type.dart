enum PayrollItemPayResponseItemPayTypeValue {
  daily("DAILY"),
  monthly("MONTHLY");

  const PayrollItemPayResponseItemPayTypeValue(this.value);
  final String value;
}

sealed class PayrollItemPayResponseItemPayType {
  const PayrollItemPayResponseItemPayType();
  static const daily = PayrollItemPayResponseItemPayTypeKnown(
    PayrollItemPayResponseItemPayTypeValue.daily,
  );
  static const monthly = PayrollItemPayResponseItemPayTypeKnown(
    PayrollItemPayResponseItemPayTypeValue.monthly,
  );
  factory PayrollItemPayResponseItemPayType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "PayrollItemPayResponseItemPayType");
    }
    for (final value in PayrollItemPayResponseItemPayTypeValue.values) {
      if (value.value == json) return PayrollItemPayResponseItemPayTypeKnown(value);
    }
    return PayrollItemPayResponseItemPayTypeUnknown(json);
  }
  String toJson();
}

final class PayrollItemPayResponseItemPayTypeKnown extends PayrollItemPayResponseItemPayType {
  const PayrollItemPayResponseItemPayTypeKnown(this.value);
  final PayrollItemPayResponseItemPayTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is PayrollItemPayResponseItemPayTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(PayrollItemPayResponseItemPayTypeKnown, value);
}

final class PayrollItemPayResponseItemPayTypeUnknown extends PayrollItemPayResponseItemPayType {
  const PayrollItemPayResponseItemPayTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is PayrollItemPayResponseItemPayTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(PayrollItemPayResponseItemPayTypeUnknown, rawValue);
}
