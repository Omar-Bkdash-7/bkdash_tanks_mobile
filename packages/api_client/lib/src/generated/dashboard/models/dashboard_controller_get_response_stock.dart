import 'dashboard_controller_get_response_stock_object.dart';
import 'dashboard_controller_get_response_stock_object2.dart';

class DashboardControllerGetResponseStock {
  DashboardControllerGetResponseStock._(this._json, this.hasObject, this.hasObject2);

  factory DashboardControllerGetResponseStock.fromJson(Object? json) {
    final hasObject = _matches25(json);
    final hasObject2 = _matches32(json);
    if (!(hasObject || hasObject2)) {
      return DashboardControllerGetResponseStockUnknown(json);
    }
    return DashboardControllerGetResponseStock._(_copyJson(json), hasObject, hasObject2);
  }

  final Object? _json;

  final bool hasObject;

  final bool hasObject2;

  DashboardControllerGetResponseStockObject? get asObject {
    if (!hasObject) {
      return null;
    }
    final json = _copyJson(_json);
    return DashboardControllerGetResponseStockObject.fromJson(json as Map<String, Object?>);
  }

  DashboardControllerGetResponseStockObject2? get asObject2 {
    if (!hasObject2) {
      return null;
    }
    final json = _copyJson(_json);
    return DashboardControllerGetResponseStockObject2.fromJson(json as Map<String, Object?>);
  }

  Object? toJson() => _copyJson(_json);
}

final class DashboardControllerGetResponseStockUnknown extends DashboardControllerGetResponseStock {
  DashboardControllerGetResponseStockUnknown(Object? json)
    : super._(_freezeUnknownJson(json), false, false);

  Object? get rawJson => _json;
}

bool _matches25(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("ok")) &&
    (value is! Map<String, Object?> || value.containsKey("data")) &&
    (value is! Map<String, Object?> || !value.containsKey("ok") || _matches26(value["ok"])) &&
    (value is! Map<String, Object?> || !value.containsKey("data") || _matches27(value["data"])) &&
    (value is! Map<String, Object?> || value.keys.every(const <String>{"ok", "data"}.contains)) &&
    ((value is Map<String, Object?>));
bool _matches26(Object? value) => (const <Object?>[true].contains(value)) && ((value is bool));
bool _matches27(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("items")) &&
    (value is! Map<String, Object?> || value.containsKey("lowStock")) &&
    (value is! Map<String, Object?> || value.containsKey("valueBase")) &&
    (value is! Map<String, Object?> || value.containsKey("truncated")) &&
    (value is! Map<String, Object?> || !value.containsKey("items") || _matches28(value["items"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("lowStock") ||
        _matches29(value["lowStock"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("valueBase") ||
        _matches30(value["valueBase"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("truncated") ||
        _matches31(value["truncated"])) &&
    (value is! Map<String, Object?> ||
        value.keys.every(const <String>{"items", "lowStock", "valueBase", "truncated"}.contains)) &&
    ((value is Map<String, Object?>));
bool _matches28(Object? value) =>
    (value is! num || (value >= 0)) &&
    (value is! num || (value <= 9007199254740991)) &&
    ((value is num && (value is int || (value.isFinite && value == value.truncateToDouble()))));
bool _matches29(Object? value) =>
    (value is! num || (value >= 0)) &&
    (value is! num || (value <= 9007199254740991)) &&
    ((value is num && (value is int || (value.isFinite && value == value.truncateToDouble()))));
bool _matches30(Object? value) => ((value is String));
bool _matches31(Object? value) => ((value is bool));
bool _matches32(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("ok")) &&
    (value is! Map<String, Object?> || value.containsKey("reason")) &&
    (value is! Map<String, Object?> || !value.containsKey("ok") || _matches33(value["ok"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("reason") ||
        _matches34(value["reason"])) &&
    (value is! Map<String, Object?> || value.keys.every(const <String>{"ok", "reason"}.contains)) &&
    ((value is Map<String, Object?>));
bool _matches33(Object? value) => (const <Object?>[false].contains(value)) && ((value is bool));
bool _matches34(Object? value) =>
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
