enum ConfigControllerGetResponseOrderStatesValueCustomerItemValue {
  confirm("confirm"),
  cancel("cancel"),
  reject("reject");

  const ConfigControllerGetResponseOrderStatesValueCustomerItemValue(this.value);
  final String value;
}

sealed class ConfigControllerGetResponseOrderStatesValueCustomerItem {
  const ConfigControllerGetResponseOrderStatesValueCustomerItem();
  static const confirm = ConfigControllerGetResponseOrderStatesValueCustomerItemKnown(
    ConfigControllerGetResponseOrderStatesValueCustomerItemValue.confirm,
  );
  static const cancel = ConfigControllerGetResponseOrderStatesValueCustomerItemKnown(
    ConfigControllerGetResponseOrderStatesValueCustomerItemValue.cancel,
  );
  static const reject = ConfigControllerGetResponseOrderStatesValueCustomerItemKnown(
    ConfigControllerGetResponseOrderStatesValueCustomerItemValue.reject,
  );
  factory ConfigControllerGetResponseOrderStatesValueCustomerItem.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "ConfigControllerGetResponseOrderStatesValueCustomerItem");
    }
    for (final value in ConfigControllerGetResponseOrderStatesValueCustomerItemValue.values) {
      if (value.value == json)
        return ConfigControllerGetResponseOrderStatesValueCustomerItemKnown(value);
    }
    return ConfigControllerGetResponseOrderStatesValueCustomerItemUnknown(json);
  }
  String toJson();
}

final class ConfigControllerGetResponseOrderStatesValueCustomerItemKnown
    extends ConfigControllerGetResponseOrderStatesValueCustomerItem {
  const ConfigControllerGetResponseOrderStatesValueCustomerItemKnown(this.value);
  final ConfigControllerGetResponseOrderStatesValueCustomerItemValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is ConfigControllerGetResponseOrderStatesValueCustomerItemKnown && other.value == value;
  @override
  int get hashCode =>
      Object.hash(ConfigControllerGetResponseOrderStatesValueCustomerItemKnown, value);
}

final class ConfigControllerGetResponseOrderStatesValueCustomerItemUnknown
    extends ConfigControllerGetResponseOrderStatesValueCustomerItem {
  const ConfigControllerGetResponseOrderStatesValueCustomerItemUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is ConfigControllerGetResponseOrderStatesValueCustomerItemUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(ConfigControllerGetResponseOrderStatesValueCustomerItemUnknown, rawValue);
}
