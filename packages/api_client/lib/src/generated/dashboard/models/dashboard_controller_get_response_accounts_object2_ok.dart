enum DashboardControllerGetResponseAccountsObject2OkValue {
  false2(false);

  const DashboardControllerGetResponseAccountsObject2OkValue(this.value);
  final bool value;
}

sealed class DashboardControllerGetResponseAccountsObject2Ok {
  const DashboardControllerGetResponseAccountsObject2Ok();
  static const false2 = DashboardControllerGetResponseAccountsObject2OkKnown(
    DashboardControllerGetResponseAccountsObject2OkValue.false2,
  );
  factory DashboardControllerGetResponseAccountsObject2Ok.fromJson(Object? json) {
    if (!(json is bool)) {
      throw ArgumentError.value(json, "DashboardControllerGetResponseAccountsObject2Ok");
    }
    for (final value in DashboardControllerGetResponseAccountsObject2OkValue.values) {
      if (value.value == json) return DashboardControllerGetResponseAccountsObject2OkKnown(value);
    }
    return DashboardControllerGetResponseAccountsObject2OkUnknown(json);
  }
  bool toJson();
}

final class DashboardControllerGetResponseAccountsObject2OkKnown
    extends DashboardControllerGetResponseAccountsObject2Ok {
  const DashboardControllerGetResponseAccountsObject2OkKnown(this.value);
  final DashboardControllerGetResponseAccountsObject2OkValue value;
  @override
  bool toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseAccountsObject2OkKnown && other.value == value;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseAccountsObject2OkKnown, value);
}

final class DashboardControllerGetResponseAccountsObject2OkUnknown
    extends DashboardControllerGetResponseAccountsObject2Ok {
  const DashboardControllerGetResponseAccountsObject2OkUnknown(this.rawValue);
  final bool rawValue;
  @override
  bool toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseAccountsObject2OkUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseAccountsObject2OkUnknown, rawValue);
}
