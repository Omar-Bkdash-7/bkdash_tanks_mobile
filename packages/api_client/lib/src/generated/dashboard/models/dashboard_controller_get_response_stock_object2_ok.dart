enum DashboardControllerGetResponseStockObject2OkValue {
  false2(false);

  const DashboardControllerGetResponseStockObject2OkValue(this.value);
  final bool value;
}

sealed class DashboardControllerGetResponseStockObject2Ok {
  const DashboardControllerGetResponseStockObject2Ok();
  static const false2 = DashboardControllerGetResponseStockObject2OkKnown(
    DashboardControllerGetResponseStockObject2OkValue.false2,
  );
  factory DashboardControllerGetResponseStockObject2Ok.fromJson(Object? json) {
    if (!(json is bool)) {
      throw ArgumentError.value(json, "DashboardControllerGetResponseStockObject2Ok");
    }
    for (final value in DashboardControllerGetResponseStockObject2OkValue.values) {
      if (value.value == json) return DashboardControllerGetResponseStockObject2OkKnown(value);
    }
    return DashboardControllerGetResponseStockObject2OkUnknown(json);
  }
  bool toJson();
}

final class DashboardControllerGetResponseStockObject2OkKnown
    extends DashboardControllerGetResponseStockObject2Ok {
  const DashboardControllerGetResponseStockObject2OkKnown(this.value);
  final DashboardControllerGetResponseStockObject2OkValue value;
  @override
  bool toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseStockObject2OkKnown && other.value == value;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseStockObject2OkKnown, value);
}

final class DashboardControllerGetResponseStockObject2OkUnknown
    extends DashboardControllerGetResponseStockObject2Ok {
  const DashboardControllerGetResponseStockObject2OkUnknown(this.rawValue);
  final bool rawValue;
  @override
  bool toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseStockObject2OkUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseStockObject2OkUnknown, rawValue);
}
