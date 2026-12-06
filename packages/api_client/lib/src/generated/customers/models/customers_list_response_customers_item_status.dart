enum CustomersListResponseCustomersItemStatusValue {
  pendingApproval("PENDING_APPROVAL"),
  active("ACTIVE"),
  blocked("BLOCKED"),
  merged("MERGED");

  const CustomersListResponseCustomersItemStatusValue(this.value);
  final String value;
}

sealed class CustomersListResponseCustomersItemStatus {
  const CustomersListResponseCustomersItemStatus();
  static const pendingApproval = CustomersListResponseCustomersItemStatusKnown(
    CustomersListResponseCustomersItemStatusValue.pendingApproval,
  );
  static const active = CustomersListResponseCustomersItemStatusKnown(
    CustomersListResponseCustomersItemStatusValue.active,
  );
  static const blocked = CustomersListResponseCustomersItemStatusKnown(
    CustomersListResponseCustomersItemStatusValue.blocked,
  );
  static const merged = CustomersListResponseCustomersItemStatusKnown(
    CustomersListResponseCustomersItemStatusValue.merged,
  );
  factory CustomersListResponseCustomersItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CustomersListResponseCustomersItemStatus");
    }
    for (final value in CustomersListResponseCustomersItemStatusValue.values) {
      if (value.value == json) return CustomersListResponseCustomersItemStatusKnown(value);
    }
    return CustomersListResponseCustomersItemStatusUnknown(json);
  }
  String toJson();
}

final class CustomersListResponseCustomersItemStatusKnown
    extends CustomersListResponseCustomersItemStatus {
  const CustomersListResponseCustomersItemStatusKnown(this.value);
  final CustomersListResponseCustomersItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CustomersListResponseCustomersItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CustomersListResponseCustomersItemStatusKnown, value);
}

final class CustomersListResponseCustomersItemStatusUnknown
    extends CustomersListResponseCustomersItemStatus {
  const CustomersListResponseCustomersItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CustomersListResponseCustomersItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CustomersListResponseCustomersItemStatusUnknown, rawValue);
}
