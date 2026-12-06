enum ConfigControllerGetResponseApiVersionValue {
  v1("v1");

  const ConfigControllerGetResponseApiVersionValue(this.value);
  final String value;
}

sealed class ConfigControllerGetResponseApiVersion {
  const ConfigControllerGetResponseApiVersion();
  static const v1 = ConfigControllerGetResponseApiVersionKnown(
    ConfigControllerGetResponseApiVersionValue.v1,
  );
  factory ConfigControllerGetResponseApiVersion.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "ConfigControllerGetResponseApiVersion");
    }
    for (final value in ConfigControllerGetResponseApiVersionValue.values) {
      if (value.value == json) return ConfigControllerGetResponseApiVersionKnown(value);
    }
    return ConfigControllerGetResponseApiVersionUnknown(json);
  }
  String toJson();
}

final class ConfigControllerGetResponseApiVersionKnown
    extends ConfigControllerGetResponseApiVersion {
  const ConfigControllerGetResponseApiVersionKnown(this.value);
  final ConfigControllerGetResponseApiVersionValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is ConfigControllerGetResponseApiVersionKnown && other.value == value;
  @override
  int get hashCode => Object.hash(ConfigControllerGetResponseApiVersionKnown, value);
}

final class ConfigControllerGetResponseApiVersionUnknown
    extends ConfigControllerGetResponseApiVersion {
  const ConfigControllerGetResponseApiVersionUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is ConfigControllerGetResponseApiVersionUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(ConfigControllerGetResponseApiVersionUnknown, rawValue);
}
