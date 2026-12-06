enum CustomerCreateResponseCustomerStatusValue {
  pendingApproval("PENDING_APPROVAL"),
  active("ACTIVE"),
  blocked("BLOCKED"),
  merged("MERGED");

  const CustomerCreateResponseCustomerStatusValue(this.value);
  final String value;
}

sealed class CustomerCreateResponseCustomerStatus {
  const CustomerCreateResponseCustomerStatus();
  static const pendingApproval = CustomerCreateResponseCustomerStatusKnown(
    CustomerCreateResponseCustomerStatusValue.pendingApproval,
  );
  static const active = CustomerCreateResponseCustomerStatusKnown(
    CustomerCreateResponseCustomerStatusValue.active,
  );
  static const blocked = CustomerCreateResponseCustomerStatusKnown(
    CustomerCreateResponseCustomerStatusValue.blocked,
  );
  static const merged = CustomerCreateResponseCustomerStatusKnown(
    CustomerCreateResponseCustomerStatusValue.merged,
  );
  factory CustomerCreateResponseCustomerStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CustomerCreateResponseCustomerStatus");
    }
    for (final value in CustomerCreateResponseCustomerStatusValue.values) {
      if (value.value == json) return CustomerCreateResponseCustomerStatusKnown(value);
    }
    return CustomerCreateResponseCustomerStatusUnknown(json);
  }
  String toJson();
}

final class CustomerCreateResponseCustomerStatusKnown extends CustomerCreateResponseCustomerStatus {
  const CustomerCreateResponseCustomerStatusKnown(this.value);
  final CustomerCreateResponseCustomerStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CustomerCreateResponseCustomerStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CustomerCreateResponseCustomerStatusKnown, value);
}

final class CustomerCreateResponseCustomerStatusUnknown
    extends CustomerCreateResponseCustomerStatus {
  const CustomerCreateResponseCustomerStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CustomerCreateResponseCustomerStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CustomerCreateResponseCustomerStatusUnknown, rawValue);
}
