enum CustomerUpdateRequestStatusValue {
  pendingApproval("PENDING_APPROVAL"),
  active("ACTIVE"),
  blocked("BLOCKED"),
  merged("MERGED");

  const CustomerUpdateRequestStatusValue(this.value);
  final String value;
}

sealed class CustomerUpdateRequestStatus {
  const CustomerUpdateRequestStatus();
  static const pendingApproval = CustomerUpdateRequestStatusKnown(
    CustomerUpdateRequestStatusValue.pendingApproval,
  );
  static const active = CustomerUpdateRequestStatusKnown(CustomerUpdateRequestStatusValue.active);
  static const blocked = CustomerUpdateRequestStatusKnown(CustomerUpdateRequestStatusValue.blocked);
  static const merged = CustomerUpdateRequestStatusKnown(CustomerUpdateRequestStatusValue.merged);
  factory CustomerUpdateRequestStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CustomerUpdateRequestStatus");
    }
    for (final value in CustomerUpdateRequestStatusValue.values) {
      if (value.value == json) return CustomerUpdateRequestStatusKnown(value);
    }
    return CustomerUpdateRequestStatusUnknown(json);
  }
  String toJson();
}

final class CustomerUpdateRequestStatusKnown extends CustomerUpdateRequestStatus {
  const CustomerUpdateRequestStatusKnown(this.value);
  final CustomerUpdateRequestStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CustomerUpdateRequestStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CustomerUpdateRequestStatusKnown, value);
}

final class CustomerUpdateRequestStatusUnknown extends CustomerUpdateRequestStatus {
  const CustomerUpdateRequestStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CustomerUpdateRequestStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CustomerUpdateRequestStatusUnknown, rawValue);
}
