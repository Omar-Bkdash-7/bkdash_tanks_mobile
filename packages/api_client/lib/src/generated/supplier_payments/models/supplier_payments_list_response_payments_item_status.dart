enum SupplierPaymentsListResponsePaymentsItemStatusValue {
  confirmed("CONFIRMED"),
  voided("VOIDED");

  const SupplierPaymentsListResponsePaymentsItemStatusValue(this.value);
  final String value;
}

sealed class SupplierPaymentsListResponsePaymentsItemStatus {
  const SupplierPaymentsListResponsePaymentsItemStatus();
  static const confirmed = SupplierPaymentsListResponsePaymentsItemStatusKnown(
    SupplierPaymentsListResponsePaymentsItemStatusValue.confirmed,
  );
  static const voided = SupplierPaymentsListResponsePaymentsItemStatusKnown(
    SupplierPaymentsListResponsePaymentsItemStatusValue.voided,
  );
  factory SupplierPaymentsListResponsePaymentsItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SupplierPaymentsListResponsePaymentsItemStatus");
    }
    for (final value in SupplierPaymentsListResponsePaymentsItemStatusValue.values) {
      if (value.value == json) return SupplierPaymentsListResponsePaymentsItemStatusKnown(value);
    }
    return SupplierPaymentsListResponsePaymentsItemStatusUnknown(json);
  }
  String toJson();
}

final class SupplierPaymentsListResponsePaymentsItemStatusKnown
    extends SupplierPaymentsListResponsePaymentsItemStatus {
  const SupplierPaymentsListResponsePaymentsItemStatusKnown(this.value);
  final SupplierPaymentsListResponsePaymentsItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SupplierPaymentsListResponsePaymentsItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SupplierPaymentsListResponsePaymentsItemStatusKnown, value);
}

final class SupplierPaymentsListResponsePaymentsItemStatusUnknown
    extends SupplierPaymentsListResponsePaymentsItemStatus {
  const SupplierPaymentsListResponsePaymentsItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SupplierPaymentsListResponsePaymentsItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(SupplierPaymentsListResponsePaymentsItemStatusUnknown, rawValue);
}
