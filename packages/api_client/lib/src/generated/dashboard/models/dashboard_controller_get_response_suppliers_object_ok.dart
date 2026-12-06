enum DashboardControllerGetResponseSuppliersObjectOkValue {
  true2(true);

  const DashboardControllerGetResponseSuppliersObjectOkValue(this.value);
  final bool value;
}

sealed class DashboardControllerGetResponseSuppliersObjectOk {
  const DashboardControllerGetResponseSuppliersObjectOk();
  static const true2 = DashboardControllerGetResponseSuppliersObjectOkKnown(
    DashboardControllerGetResponseSuppliersObjectOkValue.true2,
  );
  factory DashboardControllerGetResponseSuppliersObjectOk.fromJson(Object? json) {
    if (!(json is bool)) {
      throw ArgumentError.value(json, "DashboardControllerGetResponseSuppliersObjectOk");
    }
    for (final value in DashboardControllerGetResponseSuppliersObjectOkValue.values) {
      if (value.value == json) return DashboardControllerGetResponseSuppliersObjectOkKnown(value);
    }
    return DashboardControllerGetResponseSuppliersObjectOkUnknown(json);
  }
  bool toJson();
}

final class DashboardControllerGetResponseSuppliersObjectOkKnown
    extends DashboardControllerGetResponseSuppliersObjectOk {
  const DashboardControllerGetResponseSuppliersObjectOkKnown(this.value);
  final DashboardControllerGetResponseSuppliersObjectOkValue value;
  @override
  bool toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseSuppliersObjectOkKnown && other.value == value;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseSuppliersObjectOkKnown, value);
}

final class DashboardControllerGetResponseSuppliersObjectOkUnknown
    extends DashboardControllerGetResponseSuppliersObjectOk {
  const DashboardControllerGetResponseSuppliersObjectOkUnknown(this.rawValue);
  final bool rawValue;
  @override
  bool toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseSuppliersObjectOkUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseSuppliersObjectOkUnknown, rawValue);
}
