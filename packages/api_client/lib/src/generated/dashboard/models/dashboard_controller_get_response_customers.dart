import 'dashboard_controller_get_response_customers_object.dart';
import 'dashboard_controller_get_response_customers_object2.dart';

class DashboardControllerGetResponseCustomers {
  DashboardControllerGetResponseCustomers._(this._json, this.hasObject, this.hasObject2);

  factory DashboardControllerGetResponseCustomers.fromJson(Object? json) {
    final hasObject = _matches1(json);
    final hasObject2 = _matches8(json);
    if (!(hasObject || hasObject2)) {
      return DashboardControllerGetResponseCustomersUnknown(json);
    }
    return DashboardControllerGetResponseCustomers._(_copyJson(json), hasObject, hasObject2);
  }

  final Object? _json;

  final bool hasObject;

  final bool hasObject2;

  DashboardControllerGetResponseCustomersObject? get asObject {
    if (!hasObject) {
      return null;
    }
    final json = _copyJson(_json);
    return DashboardControllerGetResponseCustomersObject.fromJson(json as Map<String, Object?>);
  }

  DashboardControllerGetResponseCustomersObject2? get asObject2 {
    if (!hasObject2) {
      return null;
    }
    final json = _copyJson(_json);
    return DashboardControllerGetResponseCustomersObject2.fromJson(json as Map<String, Object?>);
  }

  Object? toJson() => _copyJson(_json);
}

final class DashboardControllerGetResponseCustomersUnknown
    extends DashboardControllerGetResponseCustomers {
  DashboardControllerGetResponseCustomersUnknown(Object? json)
    : super._(_freezeUnknownJson(json), false, false);

  Object? get rawJson => _json;
}

bool _matches1(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("ok")) &&
    (value is! Map<String, Object?> || value.containsKey("data")) &&
    (value is! Map<String, Object?> || !value.containsKey("ok") || _matches2(value["ok"])) &&
    (value is! Map<String, Object?> || !value.containsKey("data") || _matches3(value["data"])) &&
    (value is! Map<String, Object?> || value.keys.every(const <String>{"ok", "data"}.contains)) &&
    ((value is Map<String, Object?>));
bool _matches2(Object? value) => (const <Object?>[true].contains(value)) && ((value is bool));
bool _matches3(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("totalExposureBase")) &&
    (value is! Map<String, Object?> || value.containsKey("customers")) &&
    (value is! Map<String, Object?> || value.containsKey("overLimit")) &&
    (value is! Map<String, Object?> || value.containsKey("fxRate")) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("totalExposureBase") ||
        _matches4(value["totalExposureBase"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("customers") ||
        _matches5(value["customers"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("overLimit") ||
        _matches6(value["overLimit"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("fxRate") ||
        _matches7(value["fxRate"])) &&
    (value is! Map<String, Object?> ||
        value.keys.every(
          const <String>{"totalExposureBase", "customers", "overLimit", "fxRate"}.contains,
        )) &&
    ((value is Map<String, Object?>));
bool _matches4(Object? value) => ((value is String));
bool _matches5(Object? value) =>
    (value is! num || (value >= 0)) &&
    (value is! num || (value <= 9007199254740991)) &&
    ((value is num && (value is int || (value.isFinite && value == value.truncateToDouble()))));
bool _matches6(Object? value) =>
    (value is! num || (value >= 0)) &&
    (value is! num || (value <= 9007199254740991)) &&
    ((value is num && (value is int || (value.isFinite && value == value.truncateToDouble()))));
bool _matches7(Object? value) => ((value is String) || (value == null));
bool _matches8(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("ok")) &&
    (value is! Map<String, Object?> || value.containsKey("reason")) &&
    (value is! Map<String, Object?> || !value.containsKey("ok") || _matches9(value["ok"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("reason") ||
        _matches10(value["reason"])) &&
    (value is! Map<String, Object?> || value.keys.every(const <String>{"ok", "reason"}.contains)) &&
    ((value is Map<String, Object?>));
bool _matches9(Object? value) => (const <Object?>[false].contains(value)) && ((value is bool));
bool _matches10(Object? value) =>
    (const <Object?>["unavailable", "timeout", "failed"].contains(value)) && ((value is String));
Object? _freezeUnknownJson(Object? value) => switch (value) {
  Map<String, Object?>() => Map<String, Object?>.unmodifiable(
    value.map((key, item) => MapEntry(key, _freezeUnknownJson(item))),
  ),
  List<Object?>() => List<Object?>.unmodifiable(value.map(_freezeUnknownJson)),
  null || String() || bool() => value,
  num() when value.isFinite => value,
  _ => throw ArgumentError('Expected a JSON value.'),
};
Object? _copyJson(Object? value) {
  return switch (value) {
    Map<String, Object?> map => map.map((key, item) => MapEntry(key, _copyJson(item))),
    List<Object?> list => list.map(_copyJson).toList(),
    null || bool() || String() => value,
    num() when value.isFinite => value,
    _ => throw const FormatException('Expected a JSON value.'),
  };
}
