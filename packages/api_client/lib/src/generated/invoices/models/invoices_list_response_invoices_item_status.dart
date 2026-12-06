enum InvoicesListResponseInvoicesItemStatusValue {
  draft("DRAFT"),
  confirming("CONFIRMING"),
  confirmed("CONFIRMED"),
  rejected("REJECTED"),
  cancelled("CANCELLED");

  const InvoicesListResponseInvoicesItemStatusValue(this.value);
  final String value;
}

sealed class InvoicesListResponseInvoicesItemStatus {
  const InvoicesListResponseInvoicesItemStatus();
  static const draft = InvoicesListResponseInvoicesItemStatusKnown(
    InvoicesListResponseInvoicesItemStatusValue.draft,
  );
  static const confirming = InvoicesListResponseInvoicesItemStatusKnown(
    InvoicesListResponseInvoicesItemStatusValue.confirming,
  );
  static const confirmed = InvoicesListResponseInvoicesItemStatusKnown(
    InvoicesListResponseInvoicesItemStatusValue.confirmed,
  );
  static const rejected = InvoicesListResponseInvoicesItemStatusKnown(
    InvoicesListResponseInvoicesItemStatusValue.rejected,
  );
  static const cancelled = InvoicesListResponseInvoicesItemStatusKnown(
    InvoicesListResponseInvoicesItemStatusValue.cancelled,
  );
  factory InvoicesListResponseInvoicesItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "InvoicesListResponseInvoicesItemStatus");
    }
    for (final value in InvoicesListResponseInvoicesItemStatusValue.values) {
      if (value.value == json) return InvoicesListResponseInvoicesItemStatusKnown(value);
    }
    return InvoicesListResponseInvoicesItemStatusUnknown(json);
  }
  String toJson();
}

final class InvoicesListResponseInvoicesItemStatusKnown
    extends InvoicesListResponseInvoicesItemStatus {
  const InvoicesListResponseInvoicesItemStatusKnown(this.value);
  final InvoicesListResponseInvoicesItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is InvoicesListResponseInvoicesItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(InvoicesListResponseInvoicesItemStatusKnown, value);
}

final class InvoicesListResponseInvoicesItemStatusUnknown
    extends InvoicesListResponseInvoicesItemStatus {
  const InvoicesListResponseInvoicesItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is InvoicesListResponseInvoicesItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(InvoicesListResponseInvoicesItemStatusUnknown, rawValue);
}
