enum DashboardControllerGetResponseCustomersObjectOkValue {
  true2(true);

  const DashboardControllerGetResponseCustomersObjectOkValue(this.value);
  final bool value;
}

sealed class DashboardControllerGetResponseCustomersObjectOk {
  const DashboardControllerGetResponseCustomersObjectOk();
  static const true2 = DashboardControllerGetResponseCustomersObjectOkKnown(
    DashboardControllerGetResponseCustomersObjectOkValue.true2,
  );
  factory DashboardControllerGetResponseCustomersObjectOk.fromJson(Object? json) {
    if (!(json is bool)) {
      throw ArgumentError.value(json, "DashboardControllerGetResponseCustomersObjectOk");
    }
    for (final value in DashboardControllerGetResponseCustomersObjectOkValue.values) {
      if (value.value == json) return DashboardControllerGetResponseCustomersObjectOkKnown(value);
    }
    return DashboardControllerGetResponseCustomersObjectOkUnknown(json);
  }
  bool toJson();
}

final class DashboardControllerGetResponseCustomersObjectOkKnown
    extends DashboardControllerGetResponseCustomersObjectOk {
  const DashboardControllerGetResponseCustomersObjectOkKnown(this.value);
  final DashboardControllerGetResponseCustomersObjectOkValue value;
  @override
  bool toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseCustomersObjectOkKnown && other.value == value;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseCustomersObjectOkKnown, value);
}

final class DashboardControllerGetResponseCustomersObjectOkUnknown
    extends DashboardControllerGetResponseCustomersObjectOk {
  const DashboardControllerGetResponseCustomersObjectOkUnknown(this.rawValue);
  final bool rawValue;
  @override
  bool toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseCustomersObjectOkUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseCustomersObjectOkUnknown, rawValue);
}
