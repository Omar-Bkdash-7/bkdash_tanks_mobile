enum CustomerMergeResponseCustomerStatusValue {
  pendingApproval("PENDING_APPROVAL"),
  active("ACTIVE"),
  blocked("BLOCKED"),
  merged("MERGED");

  const CustomerMergeResponseCustomerStatusValue(this.value);
  final String value;
}

sealed class CustomerMergeResponseCustomerStatus {
  const CustomerMergeResponseCustomerStatus();
  static const pendingApproval = CustomerMergeResponseCustomerStatusKnown(
    CustomerMergeResponseCustomerStatusValue.pendingApproval,
  );
  static const active = CustomerMergeResponseCustomerStatusKnown(
    CustomerMergeResponseCustomerStatusValue.active,
  );
  static const blocked = CustomerMergeResponseCustomerStatusKnown(
    CustomerMergeResponseCustomerStatusValue.blocked,
  );
  static const merged = CustomerMergeResponseCustomerStatusKnown(
    CustomerMergeResponseCustomerStatusValue.merged,
  );
  factory CustomerMergeResponseCustomerStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CustomerMergeResponseCustomerStatus");
    }
    for (final value in CustomerMergeResponseCustomerStatusValue.values) {
      if (value.value == json) return CustomerMergeResponseCustomerStatusKnown(value);
    }
    return CustomerMergeResponseCustomerStatusUnknown(json);
  }
  String toJson();
}

final class CustomerMergeResponseCustomerStatusKnown extends CustomerMergeResponseCustomerStatus {
  const CustomerMergeResponseCustomerStatusKnown(this.value);
  final CustomerMergeResponseCustomerStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CustomerMergeResponseCustomerStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CustomerMergeResponseCustomerStatusKnown, value);
}

final class CustomerMergeResponseCustomerStatusUnknown extends CustomerMergeResponseCustomerStatus {
  const CustomerMergeResponseCustomerStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CustomerMergeResponseCustomerStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CustomerMergeResponseCustomerStatusUnknown, rawValue);
}
