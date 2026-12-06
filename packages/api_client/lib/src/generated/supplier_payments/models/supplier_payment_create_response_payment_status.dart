enum SupplierPaymentCreateResponsePaymentStatusValue {
  confirmed("CONFIRMED"),
  voided("VOIDED");

  const SupplierPaymentCreateResponsePaymentStatusValue(this.value);
  final String value;
}

sealed class SupplierPaymentCreateResponsePaymentStatus {
  const SupplierPaymentCreateResponsePaymentStatus();
  static const confirmed = SupplierPaymentCreateResponsePaymentStatusKnown(
    SupplierPaymentCreateResponsePaymentStatusValue.confirmed,
  );
  static const voided = SupplierPaymentCreateResponsePaymentStatusKnown(
    SupplierPaymentCreateResponsePaymentStatusValue.voided,
  );
  factory SupplierPaymentCreateResponsePaymentStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SupplierPaymentCreateResponsePaymentStatus");
    }
    for (final value in SupplierPaymentCreateResponsePaymentStatusValue.values) {
      if (value.value == json) return SupplierPaymentCreateResponsePaymentStatusKnown(value);
    }
    return SupplierPaymentCreateResponsePaymentStatusUnknown(json);
  }
  String toJson();
}

final class SupplierPaymentCreateResponsePaymentStatusKnown
    extends SupplierPaymentCreateResponsePaymentStatus {
  const SupplierPaymentCreateResponsePaymentStatusKnown(this.value);
  final SupplierPaymentCreateResponsePaymentStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SupplierPaymentCreateResponsePaymentStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SupplierPaymentCreateResponsePaymentStatusKnown, value);
}

final class SupplierPaymentCreateResponsePaymentStatusUnknown
    extends SupplierPaymentCreateResponsePaymentStatus {
  const SupplierPaymentCreateResponsePaymentStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SupplierPaymentCreateResponsePaymentStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(SupplierPaymentCreateResponsePaymentStatusUnknown, rawValue);
}
