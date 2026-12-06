enum PayrollItemPayRequestMethodValue {
  cash("CASH"),
  bankTransfer("BANK_TRANSFER"),
  other("OTHER");

  const PayrollItemPayRequestMethodValue(this.value);
  final String value;
}

sealed class PayrollItemPayRequestMethod {
  const PayrollItemPayRequestMethod();
  static const cash = PayrollItemPayRequestMethodKnown(PayrollItemPayRequestMethodValue.cash);
  static const bankTransfer = PayrollItemPayRequestMethodKnown(
    PayrollItemPayRequestMethodValue.bankTransfer,
  );
  static const other = PayrollItemPayRequestMethodKnown(PayrollItemPayRequestMethodValue.other);
  factory PayrollItemPayRequestMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "PayrollItemPayRequestMethod");
    }
    for (final value in PayrollItemPayRequestMethodValue.values) {
      if (value.value == json) return PayrollItemPayRequestMethodKnown(value);
    }
    return PayrollItemPayRequestMethodUnknown(json);
  }
  String toJson();
}

final class PayrollItemPayRequestMethodKnown extends PayrollItemPayRequestMethod {
  const PayrollItemPayRequestMethodKnown(this.value);
  final PayrollItemPayRequestMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is PayrollItemPayRequestMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(PayrollItemPayRequestMethodKnown, value);
}

final class PayrollItemPayRequestMethodUnknown extends PayrollItemPayRequestMethod {
  const PayrollItemPayRequestMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is PayrollItemPayRequestMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(PayrollItemPayRequestMethodUnknown, rawValue);
}
