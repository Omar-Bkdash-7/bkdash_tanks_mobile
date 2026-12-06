import 'dashboard_controller_get_response_today_sales_object.dart';
import 'dashboard_controller_get_response_today_sales_object2.dart';

class DashboardControllerGetResponseTodaySales {
  DashboardControllerGetResponseTodaySales._(this._json, this.hasObject, this.hasObject2);

  factory DashboardControllerGetResponseTodaySales.fromJson(Object? json) {
    final hasObject = _matches53(json);
    final hasObject2 = _matches57(json);
    if (!(hasObject || hasObject2)) {
      return DashboardControllerGetResponseTodaySalesUnknown(json);
    }
    return DashboardControllerGetResponseTodaySales._(_copyJson(json), hasObject, hasObject2);
  }

  final Object? _json;

  final bool hasObject;

  final bool hasObject2;

  DashboardControllerGetResponseTodaySalesObject? get asObject {
    if (!hasObject) {
      return null;
    }
    final json = _copyJson(_json);
    return DashboardControllerGetResponseTodaySalesObject.fromJson(json as Map<String, Object?>);
  }

  DashboardControllerGetResponseTodaySalesObject2? get asObject2 {
    if (!hasObject2) {
      return null;
    }
    final json = _copyJson(_json);
    return DashboardControllerGetResponseTodaySalesObject2.fromJson(json as Map<String, Object?>);
  }

  Object? toJson() => _copyJson(_json);
}

final class DashboardControllerGetResponseTodaySalesUnknown
    extends DashboardControllerGetResponseTodaySales {
  DashboardControllerGetResponseTodaySalesUnknown(Object? json)
    : super._(_freezeUnknownJson(json), false, false);

  Object? get rawJson => _json;
}

bool _matches53(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("ok")) &&
    (value is! Map<String, Object?> || value.containsKey("data")) &&
    (value is! Map<String, Object?> || !value.containsKey("ok") || _matches54(value["ok"])) &&
    (value is! Map<String, Object?> || !value.containsKey("data") || _matches55(value["data"])) &&
    (value is! Map<String, Object?> || value.keys.every(const <String>{"ok", "data"}.contains)) &&
    ((value is Map<String, Object?>));
bool _matches54(Object? value) => (const <Object?>[true].contains(value)) && ((value is bool));
bool _matches55(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("revenueBase")) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("revenueBase") ||
        _matches56(value["revenueBase"])) &&
    (value is! Map<String, Object?> || value.keys.every(const <String>{"revenueBase"}.contains)) &&
    ((value is Map<String, Object?>));
bool _matches56(Object? value) => ((value is String));
bool _matches57(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("ok")) &&
    (value is! Map<String, Object?> || value.containsKey("reason")) &&
    (value is! Map<String, Object?> || !value.containsKey("ok") || _matches58(value["ok"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("reason") ||
        _matches59(value["reason"])) &&
    (value is! Map<String, Object?> || value.keys.every(const <String>{"ok", "reason"}.contains)) &&
    ((value is Map<String, Object?>));
bool _matches58(Object? value) => (const <Object?>[false].contains(value)) && ((value is bool));
bool _matches59(Object? value) =>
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
