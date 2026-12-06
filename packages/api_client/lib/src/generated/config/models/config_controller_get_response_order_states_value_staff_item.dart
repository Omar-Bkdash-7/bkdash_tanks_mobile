enum ConfigControllerGetResponseOrderStatesValueStaffItemValue {
  confirm("confirm"),
  cancel("cancel"),
  reject("reject");

  const ConfigControllerGetResponseOrderStatesValueStaffItemValue(this.value);
  final String value;
}

sealed class ConfigControllerGetResponseOrderStatesValueStaffItem {
  const ConfigControllerGetResponseOrderStatesValueStaffItem();
  static const confirm = ConfigControllerGetResponseOrderStatesValueStaffItemKnown(
    ConfigControllerGetResponseOrderStatesValueStaffItemValue.confirm,
  );
  static const cancel = ConfigControllerGetResponseOrderStatesValueStaffItemKnown(
    ConfigControllerGetResponseOrderStatesValueStaffItemValue.cancel,
  );
  static const reject = ConfigControllerGetResponseOrderStatesValueStaffItemKnown(
    ConfigControllerGetResponseOrderStatesValueStaffItemValue.reject,
  );
  factory ConfigControllerGetResponseOrderStatesValueStaffItem.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "ConfigControllerGetResponseOrderStatesValueStaffItem");
    }
    for (final value in ConfigControllerGetResponseOrderStatesValueStaffItemValue.values) {
      if (value.value == json)
        return ConfigControllerGetResponseOrderStatesValueStaffItemKnown(value);
    }
    return ConfigControllerGetResponseOrderStatesValueStaffItemUnknown(json);
  }
  String toJson();
}

final class ConfigControllerGetResponseOrderStatesValueStaffItemKnown
    extends ConfigControllerGetResponseOrderStatesValueStaffItem {
  const ConfigControllerGetResponseOrderStatesValueStaffItemKnown(this.value);
  final ConfigControllerGetResponseOrderStatesValueStaffItemValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is ConfigControllerGetResponseOrderStatesValueStaffItemKnown && other.value == value;
  @override
  int get hashCode => Object.hash(ConfigControllerGetResponseOrderStatesValueStaffItemKnown, value);
}

final class ConfigControllerGetResponseOrderStatesValueStaffItemUnknown
    extends ConfigControllerGetResponseOrderStatesValueStaffItem {
  const ConfigControllerGetResponseOrderStatesValueStaffItemUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is ConfigControllerGetResponseOrderStatesValueStaffItemUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(ConfigControllerGetResponseOrderStatesValueStaffItemUnknown, rawValue);
}
