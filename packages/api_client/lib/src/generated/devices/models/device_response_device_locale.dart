enum DeviceResponseDeviceLocaleValue {
  ar("ar"),
  en("en");

  const DeviceResponseDeviceLocaleValue(this.value);
  final String value;
}

sealed class DeviceResponseDeviceLocale {
  const DeviceResponseDeviceLocale();
  static const ar = DeviceResponseDeviceLocaleKnown(DeviceResponseDeviceLocaleValue.ar);
  static const en = DeviceResponseDeviceLocaleKnown(DeviceResponseDeviceLocaleValue.en);
  factory DeviceResponseDeviceLocale.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "DeviceResponseDeviceLocale");
    }
    for (final value in DeviceResponseDeviceLocaleValue.values) {
      if (value.value == json) return DeviceResponseDeviceLocaleKnown(value);
    }
    return DeviceResponseDeviceLocaleUnknown(json);
  }
  String toJson();
}

final class DeviceResponseDeviceLocaleKnown extends DeviceResponseDeviceLocale {
  const DeviceResponseDeviceLocaleKnown(this.value);
  final DeviceResponseDeviceLocaleValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is DeviceResponseDeviceLocaleKnown && other.value == value;
  @override
  int get hashCode => Object.hash(DeviceResponseDeviceLocaleKnown, value);
}

final class DeviceResponseDeviceLocaleUnknown extends DeviceResponseDeviceLocale {
  const DeviceResponseDeviceLocaleUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is DeviceResponseDeviceLocaleUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(DeviceResponseDeviceLocaleUnknown, rawValue);
}
