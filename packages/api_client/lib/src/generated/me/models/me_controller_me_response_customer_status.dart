enum MeControllerMeResponseCustomerStatusValue {
  pendingApproval("PENDING_APPROVAL"),
  active("ACTIVE"),
  blocked("BLOCKED"),
  merged("MERGED");

  const MeControllerMeResponseCustomerStatusValue(this.value);
  final String value;
}

sealed class MeControllerMeResponseCustomerStatus {
  const MeControllerMeResponseCustomerStatus();
  static const pendingApproval = MeControllerMeResponseCustomerStatusKnown(
    MeControllerMeResponseCustomerStatusValue.pendingApproval,
  );
  static const active = MeControllerMeResponseCustomerStatusKnown(
    MeControllerMeResponseCustomerStatusValue.active,
  );
  static const blocked = MeControllerMeResponseCustomerStatusKnown(
    MeControllerMeResponseCustomerStatusValue.blocked,
  );
  static const merged = MeControllerMeResponseCustomerStatusKnown(
    MeControllerMeResponseCustomerStatusValue.merged,
  );
  factory MeControllerMeResponseCustomerStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "MeControllerMeResponseCustomerStatus");
    }
    for (final value in MeControllerMeResponseCustomerStatusValue.values) {
      if (value.value == json) return MeControllerMeResponseCustomerStatusKnown(value);
    }
    return MeControllerMeResponseCustomerStatusUnknown(json);
  }
  String toJson();
}

final class MeControllerMeResponseCustomerStatusKnown extends MeControllerMeResponseCustomerStatus {
  const MeControllerMeResponseCustomerStatusKnown(this.value);
  final MeControllerMeResponseCustomerStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is MeControllerMeResponseCustomerStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(MeControllerMeResponseCustomerStatusKnown, value);
}

final class MeControllerMeResponseCustomerStatusUnknown
    extends MeControllerMeResponseCustomerStatus {
  const MeControllerMeResponseCustomerStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is MeControllerMeResponseCustomerStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(MeControllerMeResponseCustomerStatusUnknown, rawValue);
}
