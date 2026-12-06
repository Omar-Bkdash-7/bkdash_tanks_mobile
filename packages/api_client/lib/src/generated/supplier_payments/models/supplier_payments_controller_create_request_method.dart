enum SupplierPaymentsControllerCreateRequestMethodValue {
  cash("CASH"),
  bankTransfer("BANK_TRANSFER"),
  other("OTHER");

  const SupplierPaymentsControllerCreateRequestMethodValue(this.value);
  final String value;
}

sealed class SupplierPaymentsControllerCreateRequestMethod {
  const SupplierPaymentsControllerCreateRequestMethod();
  static const cash = SupplierPaymentsControllerCreateRequestMethodKnown(
    SupplierPaymentsControllerCreateRequestMethodValue.cash,
  );
  static const bankTransfer = SupplierPaymentsControllerCreateRequestMethodKnown(
    SupplierPaymentsControllerCreateRequestMethodValue.bankTransfer,
  );
  static const other = SupplierPaymentsControllerCreateRequestMethodKnown(
    SupplierPaymentsControllerCreateRequestMethodValue.other,
  );
  factory SupplierPaymentsControllerCreateRequestMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SupplierPaymentsControllerCreateRequestMethod");
    }
    for (final value in SupplierPaymentsControllerCreateRequestMethodValue.values) {
      if (value.value == json) return SupplierPaymentsControllerCreateRequestMethodKnown(value);
    }
    return SupplierPaymentsControllerCreateRequestMethodUnknown(json);
  }
  String toJson();
}

final class SupplierPaymentsControllerCreateRequestMethodKnown
    extends SupplierPaymentsControllerCreateRequestMethod {
  const SupplierPaymentsControllerCreateRequestMethodKnown(this.value);
  final SupplierPaymentsControllerCreateRequestMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SupplierPaymentsControllerCreateRequestMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SupplierPaymentsControllerCreateRequestMethodKnown, value);
}

final class SupplierPaymentsControllerCreateRequestMethodUnknown
    extends SupplierPaymentsControllerCreateRequestMethod {
  const SupplierPaymentsControllerCreateRequestMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SupplierPaymentsControllerCreateRequestMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(SupplierPaymentsControllerCreateRequestMethodUnknown, rawValue);
}
