enum DashboardControllerGetResponseAccountsObjectOkValue {
  true2(true);

  const DashboardControllerGetResponseAccountsObjectOkValue(this.value);
  final bool value;
}

sealed class DashboardControllerGetResponseAccountsObjectOk {
  const DashboardControllerGetResponseAccountsObjectOk();
  static const true2 = DashboardControllerGetResponseAccountsObjectOkKnown(
    DashboardControllerGetResponseAccountsObjectOkValue.true2,
  );
  factory DashboardControllerGetResponseAccountsObjectOk.fromJson(Object? json) {
    if (!(json is bool)) {
      throw ArgumentError.value(json, "DashboardControllerGetResponseAccountsObjectOk");
    }
    for (final value in DashboardControllerGetResponseAccountsObjectOkValue.values) {
      if (value.value == json) return DashboardControllerGetResponseAccountsObjectOkKnown(value);
    }
    return DashboardControllerGetResponseAccountsObjectOkUnknown(json);
  }
  bool toJson();
}

final class DashboardControllerGetResponseAccountsObjectOkKnown
    extends DashboardControllerGetResponseAccountsObjectOk {
  const DashboardControllerGetResponseAccountsObjectOkKnown(this.value);
  final DashboardControllerGetResponseAccountsObjectOkValue value;
  @override
  bool toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseAccountsObjectOkKnown && other.value == value;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseAccountsObjectOkKnown, value);
}

final class DashboardControllerGetResponseAccountsObjectOkUnknown
    extends DashboardControllerGetResponseAccountsObjectOk {
  const DashboardControllerGetResponseAccountsObjectOkUnknown(this.rawValue);
  final bool rawValue;
  @override
  bool toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseAccountsObjectOkUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseAccountsObjectOkUnknown, rawValue);
}
