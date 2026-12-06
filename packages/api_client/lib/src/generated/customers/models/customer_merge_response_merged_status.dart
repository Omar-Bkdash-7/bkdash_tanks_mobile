enum CustomerMergeResponseMergedStatusValue {
  pendingApproval("PENDING_APPROVAL"),
  active("ACTIVE"),
  blocked("BLOCKED"),
  merged("MERGED");

  const CustomerMergeResponseMergedStatusValue(this.value);
  final String value;
}

sealed class CustomerMergeResponseMergedStatus {
  const CustomerMergeResponseMergedStatus();
  static const pendingApproval = CustomerMergeResponseMergedStatusKnown(
    CustomerMergeResponseMergedStatusValue.pendingApproval,
  );
  static const active = CustomerMergeResponseMergedStatusKnown(
    CustomerMergeResponseMergedStatusValue.active,
  );
  static const blocked = CustomerMergeResponseMergedStatusKnown(
    CustomerMergeResponseMergedStatusValue.blocked,
  );
  static const merged = CustomerMergeResponseMergedStatusKnown(
    CustomerMergeResponseMergedStatusValue.merged,
  );
  factory CustomerMergeResponseMergedStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CustomerMergeResponseMergedStatus");
    }
    for (final value in CustomerMergeResponseMergedStatusValue.values) {
      if (value.value == json) return CustomerMergeResponseMergedStatusKnown(value);
    }
    return CustomerMergeResponseMergedStatusUnknown(json);
  }
  String toJson();
}

final class CustomerMergeResponseMergedStatusKnown extends CustomerMergeResponseMergedStatus {
  const CustomerMergeResponseMergedStatusKnown(this.value);
  final CustomerMergeResponseMergedStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CustomerMergeResponseMergedStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CustomerMergeResponseMergedStatusKnown, value);
}

final class CustomerMergeResponseMergedStatusUnknown extends CustomerMergeResponseMergedStatus {
  const CustomerMergeResponseMergedStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CustomerMergeResponseMergedStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CustomerMergeResponseMergedStatusUnknown, rawValue);
}
