enum DeviceResponseDevicePlatformValue {
  android("ANDROID"),
  ios("IOS"),
  web("WEB");

  const DeviceResponseDevicePlatformValue(this.value);
  final String value;
}

sealed class DeviceResponseDevicePlatform {
  const DeviceResponseDevicePlatform();
  static const android = DeviceResponseDevicePlatformKnown(
    DeviceResponseDevicePlatformValue.android,
  );
  static const ios = DeviceResponseDevicePlatformKnown(DeviceResponseDevicePlatformValue.ios);
  static const web = DeviceResponseDevicePlatformKnown(DeviceResponseDevicePlatformValue.web);
  factory DeviceResponseDevicePlatform.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "DeviceResponseDevicePlatform");
    }
    for (final value in DeviceResponseDevicePlatformValue.values) {
      if (value.value == json) return DeviceResponseDevicePlatformKnown(value);
    }
    return DeviceResponseDevicePlatformUnknown(json);
  }
  String toJson();
}

final class DeviceResponseDevicePlatformKnown extends DeviceResponseDevicePlatform {
  const DeviceResponseDevicePlatformKnown(this.value);
  final DeviceResponseDevicePlatformValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is DeviceResponseDevicePlatformKnown && other.value == value;
  @override
  int get hashCode => Object.hash(DeviceResponseDevicePlatformKnown, value);
}

final class DeviceResponseDevicePlatformUnknown extends DeviceResponseDevicePlatform {
  const DeviceResponseDevicePlatformUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is DeviceResponseDevicePlatformUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(DeviceResponseDevicePlatformUnknown, rawValue);
}
