enum RegisterDeviceBodyLocaleValue {
  ar("ar"),
  en("en");

  const RegisterDeviceBodyLocaleValue(this.value);
  final String value;
}

sealed class RegisterDeviceBodyLocale {
  const RegisterDeviceBodyLocale();
  static const ar = RegisterDeviceBodyLocaleKnown(RegisterDeviceBodyLocaleValue.ar);
  static const en = RegisterDeviceBodyLocaleKnown(RegisterDeviceBodyLocaleValue.en);
  factory RegisterDeviceBodyLocale.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "RegisterDeviceBodyLocale");
    }
    for (final value in RegisterDeviceBodyLocaleValue.values) {
      if (value.value == json) return RegisterDeviceBodyLocaleKnown(value);
    }
    return RegisterDeviceBodyLocaleUnknown(json);
  }
  String toJson();
}

final class RegisterDeviceBodyLocaleKnown extends RegisterDeviceBodyLocale {
  const RegisterDeviceBodyLocaleKnown(this.value);
  final RegisterDeviceBodyLocaleValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) => other is RegisterDeviceBodyLocaleKnown && other.value == value;
  @override
  int get hashCode => Object.hash(RegisterDeviceBodyLocaleKnown, value);
}

final class RegisterDeviceBodyLocaleUnknown extends RegisterDeviceBodyLocale {
  const RegisterDeviceBodyLocaleUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is RegisterDeviceBodyLocaleUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(RegisterDeviceBodyLocaleUnknown, rawValue);
}
