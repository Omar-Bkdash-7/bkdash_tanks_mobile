enum CustomersControllerCreateRequestStatusValue {
  pendingApproval("PENDING_APPROVAL"),
  active("ACTIVE"),
  blocked("BLOCKED"),
  merged("MERGED");

  const CustomersControllerCreateRequestStatusValue(this.value);
  final String value;
}

sealed class CustomersControllerCreateRequestStatus {
  const CustomersControllerCreateRequestStatus();
  static const pendingApproval = CustomersControllerCreateRequestStatusKnown(
    CustomersControllerCreateRequestStatusValue.pendingApproval,
  );
  static const active = CustomersControllerCreateRequestStatusKnown(
    CustomersControllerCreateRequestStatusValue.active,
  );
  static const blocked = CustomersControllerCreateRequestStatusKnown(
    CustomersControllerCreateRequestStatusValue.blocked,
  );
  static const merged = CustomersControllerCreateRequestStatusKnown(
    CustomersControllerCreateRequestStatusValue.merged,
  );
  factory CustomersControllerCreateRequestStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CustomersControllerCreateRequestStatus");
    }
    for (final value in CustomersControllerCreateRequestStatusValue.values) {
      if (value.value == json) return CustomersControllerCreateRequestStatusKnown(value);
    }
    return CustomersControllerCreateRequestStatusUnknown(json);
  }
  String toJson();
}

final class CustomersControllerCreateRequestStatusKnown
    extends CustomersControllerCreateRequestStatus {
  const CustomersControllerCreateRequestStatusKnown(this.value);
  final CustomersControllerCreateRequestStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CustomersControllerCreateRequestStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CustomersControllerCreateRequestStatusKnown, value);
}

final class CustomersControllerCreateRequestStatusUnknown
    extends CustomersControllerCreateRequestStatus {
  const CustomersControllerCreateRequestStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CustomersControllerCreateRequestStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CustomersControllerCreateRequestStatusUnknown, rawValue);
}
