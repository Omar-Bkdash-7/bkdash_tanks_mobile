enum RegisterDeviceBodyPlatformValue {
  android("ANDROID"),
  ios("IOS"),
  web("WEB");

  const RegisterDeviceBodyPlatformValue(this.value);
  final String value;
}

sealed class RegisterDeviceBodyPlatform {
  const RegisterDeviceBodyPlatform();
  static const android = RegisterDeviceBodyPlatformKnown(RegisterDeviceBodyPlatformValue.android);
  static const ios = RegisterDeviceBodyPlatformKnown(RegisterDeviceBodyPlatformValue.ios);
  static const web = RegisterDeviceBodyPlatformKnown(RegisterDeviceBodyPlatformValue.web);
  factory RegisterDeviceBodyPlatform.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "RegisterDeviceBodyPlatform");
    }
    for (final value in RegisterDeviceBodyPlatformValue.values) {
      if (value.value == json) return RegisterDeviceBodyPlatformKnown(value);
    }
    return RegisterDeviceBodyPlatformUnknown(json);
  }
  String toJson();
}

final class RegisterDeviceBodyPlatformKnown extends RegisterDeviceBodyPlatform {
  const RegisterDeviceBodyPlatformKnown(this.value);
  final RegisterDeviceBodyPlatformValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is RegisterDeviceBodyPlatformKnown && other.value == value;
  @override
  int get hashCode => Object.hash(RegisterDeviceBodyPlatformKnown, value);
}

final class RegisterDeviceBodyPlatformUnknown extends RegisterDeviceBodyPlatform {
  const RegisterDeviceBodyPlatformUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is RegisterDeviceBodyPlatformUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(RegisterDeviceBodyPlatformUnknown, rawValue);
}
