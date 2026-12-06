enum MeControllerMeResponseUserRoleValue {
  admin("ADMIN"),
  staff("STAFF"),
  customer("CUSTOMER");

  const MeControllerMeResponseUserRoleValue(this.value);
  final String value;
}

sealed class MeControllerMeResponseUserRole {
  const MeControllerMeResponseUserRole();
  static const admin = MeControllerMeResponseUserRoleKnown(
    MeControllerMeResponseUserRoleValue.admin,
  );
  static const staff = MeControllerMeResponseUserRoleKnown(
    MeControllerMeResponseUserRoleValue.staff,
  );
  static const customer = MeControllerMeResponseUserRoleKnown(
    MeControllerMeResponseUserRoleValue.customer,
  );
  factory MeControllerMeResponseUserRole.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "MeControllerMeResponseUserRole");
    }
    for (final value in MeControllerMeResponseUserRoleValue.values) {
      if (value.value == json) return MeControllerMeResponseUserRoleKnown(value);
    }
    return MeControllerMeResponseUserRoleUnknown(json);
  }
  String toJson();
}

final class MeControllerMeResponseUserRoleKnown extends MeControllerMeResponseUserRole {
  const MeControllerMeResponseUserRoleKnown(this.value);
  final MeControllerMeResponseUserRoleValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is MeControllerMeResponseUserRoleKnown && other.value == value;
  @override
  int get hashCode => Object.hash(MeControllerMeResponseUserRoleKnown, value);
}

final class MeControllerMeResponseUserRoleUnknown extends MeControllerMeResponseUserRole {
  const MeControllerMeResponseUserRoleUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is MeControllerMeResponseUserRoleUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(MeControllerMeResponseUserRoleUnknown, rawValue);
}
