enum SalesPaymentsControllerCreateRequestMethodValue {
  cash("CASH"),
  bankTransfer("BANK_TRANSFER"),
  other("OTHER");

  const SalesPaymentsControllerCreateRequestMethodValue(this.value);
  final String value;
}

sealed class SalesPaymentsControllerCreateRequestMethod {
  const SalesPaymentsControllerCreateRequestMethod();
  static const cash = SalesPaymentsControllerCreateRequestMethodKnown(
    SalesPaymentsControllerCreateRequestMethodValue.cash,
  );
  static const bankTransfer = SalesPaymentsControllerCreateRequestMethodKnown(
    SalesPaymentsControllerCreateRequestMethodValue.bankTransfer,
  );
  static const other = SalesPaymentsControllerCreateRequestMethodKnown(
    SalesPaymentsControllerCreateRequestMethodValue.other,
  );
  factory SalesPaymentsControllerCreateRequestMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SalesPaymentsControllerCreateRequestMethod");
    }
    for (final value in SalesPaymentsControllerCreateRequestMethodValue.values) {
      if (value.value == json) return SalesPaymentsControllerCreateRequestMethodKnown(value);
    }
    return SalesPaymentsControllerCreateRequestMethodUnknown(json);
  }
  String toJson();
}

final class SalesPaymentsControllerCreateRequestMethodKnown
    extends SalesPaymentsControllerCreateRequestMethod {
  const SalesPaymentsControllerCreateRequestMethodKnown(this.value);
  final SalesPaymentsControllerCreateRequestMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SalesPaymentsControllerCreateRequestMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SalesPaymentsControllerCreateRequestMethodKnown, value);
}

final class SalesPaymentsControllerCreateRequestMethodUnknown
    extends SalesPaymentsControllerCreateRequestMethod {
  const SalesPaymentsControllerCreateRequestMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SalesPaymentsControllerCreateRequestMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(SalesPaymentsControllerCreateRequestMethodUnknown, rawValue);
}
