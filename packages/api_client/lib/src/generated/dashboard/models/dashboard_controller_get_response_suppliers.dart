import 'dashboard_controller_get_response_suppliers_object.dart';
import 'dashboard_controller_get_response_suppliers_object2.dart';

class DashboardControllerGetResponseSuppliers {
  DashboardControllerGetResponseSuppliers._(this._json, this.hasObject, this.hasObject2);

  factory DashboardControllerGetResponseSuppliers.fromJson(Object? json) {
    final hasObject = _matches11(json);
    final hasObject2 = _matches22(json);
    if (!(hasObject || hasObject2)) {
      return DashboardControllerGetResponseSuppliersUnknown(json);
    }
    return DashboardControllerGetResponseSuppliers._(_copyJson(json), hasObject, hasObject2);
  }

  final Object? _json;

  final bool hasObject;

  final bool hasObject2;

  DashboardControllerGetResponseSuppliersObject? get asObject {
    if (!hasObject) {
      return null;
    }
    final json = _copyJson(_json);
    return DashboardControllerGetResponseSuppliersObject.fromJson(json as Map<String, Object?>);
  }

  DashboardControllerGetResponseSuppliersObject2? get asObject2 {
    if (!hasObject2) {
      return null;
    }
    final json = _copyJson(_json);
    return DashboardControllerGetResponseSuppliersObject2.fromJson(json as Map<String, Object?>);
  }

  Object? toJson() => _copyJson(_json);
}

final class DashboardControllerGetResponseSuppliersUnknown
    extends DashboardControllerGetResponseSuppliers {
  DashboardControllerGetResponseSuppliersUnknown(Object? json)
    : super._(_freezeUnknownJson(json), false, false);

  Object? get rawJson => _json;
}

bool _matches11(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("ok")) &&
    (value is! Map<String, Object?> || value.containsKey("data")) &&
    (value is! Map<String, Object?> || !value.containsKey("ok") || _matches12(value["ok"])) &&
    (value is! Map<String, Object?> || !value.containsKey("data") || _matches13(value["data"])) &&
    (value is! Map<String, Object?> || value.keys.every(const <String>{"ok", "data"}.contains)) &&
    ((value is Map<String, Object?>));
bool _matches12(Object? value) => (const <Object?>[true].contains(value)) && ((value is bool));
bool _matches13(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("payables")) &&
    (value is! Map<String, Object?> || value.containsKey("buckets")) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("payables") ||
        _matches14(value["payables"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("buckets") ||
        _matches15(value["buckets"])) &&
    (value is! Map<String, Object?> ||
        value.keys.every(const <String>{"payables", "buckets"}.contains)) &&
    ((value is Map<String, Object?>));
bool _matches14(Object? value) =>
    (value is! List<Object?> || value.skip(0).every(_matches16)) && ((value is List<Object?>));
bool _matches16(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("currency")) &&
    (value is! Map<String, Object?> || value.containsKey("outstanding")) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("currency") ||
        _matches18(value["currency"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("outstanding") ||
        _matches19(value["outstanding"])) &&
    (value is! Map<String, Object?> ||
        value.keys.every(const <String>{"currency", "outstanding"}.contains)) &&
    ((value is Map<String, Object?>));
bool _matches18(Object? value) => ((value is String));
bool _matches19(Object? value) => ((value is String));
bool _matches15(Object? value) =>
    (value is! List<Object?> || value.skip(0).every(_matches17)) && ((value is List<Object?>));
bool _matches17(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("bucket")) &&
    (value is! Map<String, Object?> || value.containsKey("outstanding")) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("bucket") ||
        _matches20(value["bucket"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("outstanding") ||
        _matches21(value["outstanding"])) &&
    (value is! Map<String, Object?> ||
        value.keys.every(const <String>{"bucket", "outstanding"}.contains)) &&
    ((value is Map<String, Object?>));
bool _matches20(Object? value) => ((value is String));
bool _matches21(Object? value) => ((value is String));
bool _matches22(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("ok")) &&
    (value is! Map<String, Object?> || value.containsKey("reason")) &&
    (value is! Map<String, Object?> || !value.containsKey("ok") || _matches23(value["ok"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("reason") ||
        _matches24(value["reason"])) &&
    (value is! Map<String, Object?> || value.keys.every(const <String>{"ok", "reason"}.contains)) &&
    ((value is Map<String, Object?>));
bool _matches23(Object? value) => (const <Object?>[false].contains(value)) && ((value is bool));
bool _matches24(Object? value) =>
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
