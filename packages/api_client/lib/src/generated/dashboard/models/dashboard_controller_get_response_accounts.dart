import 'dashboard_controller_get_response_accounts_object.dart';
import 'dashboard_controller_get_response_accounts_object2.dart';

class DashboardControllerGetResponseAccounts {
  DashboardControllerGetResponseAccounts._(this._json, this.hasObject, this.hasObject2);

  factory DashboardControllerGetResponseAccounts.fromJson(Object? json) {
    final hasObject = _matches35(json);
    final hasObject2 = _matches50(json);
    if (!(hasObject || hasObject2)) {
      return DashboardControllerGetResponseAccountsUnknown(json);
    }
    return DashboardControllerGetResponseAccounts._(_copyJson(json), hasObject, hasObject2);
  }

  final Object? _json;

  final bool hasObject;

  final bool hasObject2;

  DashboardControllerGetResponseAccountsObject? get asObject {
    if (!hasObject) {
      return null;
    }
    final json = _copyJson(_json);
    return DashboardControllerGetResponseAccountsObject.fromJson(json as Map<String, Object?>);
  }

  DashboardControllerGetResponseAccountsObject2? get asObject2 {
    if (!hasObject2) {
      return null;
    }
    final json = _copyJson(_json);
    return DashboardControllerGetResponseAccountsObject2.fromJson(json as Map<String, Object?>);
  }

  Object? toJson() => _copyJson(_json);
}

final class DashboardControllerGetResponseAccountsUnknown
    extends DashboardControllerGetResponseAccounts {
  DashboardControllerGetResponseAccountsUnknown(Object? json)
    : super._(_freezeUnknownJson(json), false, false);

  Object? get rawJson => _json;
}

bool _matches35(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("ok")) &&
    (value is! Map<String, Object?> || value.containsKey("data")) &&
    (value is! Map<String, Object?> || !value.containsKey("ok") || _matches36(value["ok"])) &&
    (value is! Map<String, Object?> || !value.containsKey("data") || _matches37(value["data"])) &&
    (value is! Map<String, Object?> || value.keys.every(const <String>{"ok", "data"}.contains)) &&
    ((value is Map<String, Object?>));
bool _matches36(Object? value) => (const <Object?>[true].contains(value)) && ((value is bool));
bool _matches37(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("accounts")) &&
    (value is! Map<String, Object?> || value.containsKey("totals")) &&
    (value is! Map<String, Object?> || value.containsKey("truncated")) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("accounts") ||
        _matches38(value["accounts"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("totals") ||
        _matches39(value["totals"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("truncated") ||
        _matches40(value["truncated"])) &&
    (value is! Map<String, Object?> ||
        value.keys.every(const <String>{"accounts", "totals", "truncated"}.contains)) &&
    ((value is Map<String, Object?>));
bool _matches38(Object? value) =>
    (value is! List<Object?> || value.skip(0).every(_matches41)) && ((value is List<Object?>));
bool _matches41(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("accountId")) &&
    (value is! Map<String, Object?> || value.containsKey("code")) &&
    (value is! Map<String, Object?> || value.containsKey("name")) &&
    (value is! Map<String, Object?> || value.containsKey("currency")) &&
    (value is! Map<String, Object?> || value.containsKey("balance")) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("accountId") ||
        _matches43(value["accountId"])) &&
    (value is! Map<String, Object?> || !value.containsKey("code") || _matches44(value["code"])) &&
    (value is! Map<String, Object?> || !value.containsKey("name") || _matches45(value["name"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("currency") ||
        _matches46(value["currency"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("balance") ||
        _matches47(value["balance"])) &&
    (value is! Map<String, Object?> ||
        value.keys.every(
          const <String>{"accountId", "code", "name", "currency", "balance"}.contains,
        )) &&
    ((value is Map<String, Object?>));
bool _matches43(Object? value) =>
    (value is! String ||
        (RegExp(
          "^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)\$",
          unicode: true,
        ).hasMatch(value))) &&
    ((value is String));
bool _matches44(Object? value) => ((value is String));
bool _matches45(Object? value) => ((value is String));
bool _matches46(Object? value) => ((value is String));
bool _matches47(Object? value) => ((value is String));
bool _matches39(Object? value) =>
    (value is! List<Object?> || value.skip(0).every(_matches42)) && ((value is List<Object?>));
bool _matches42(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("currency")) &&
    (value is! Map<String, Object?> || value.containsKey("balance")) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("currency") ||
        _matches48(value["currency"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("balance") ||
        _matches49(value["balance"])) &&
    (value is! Map<String, Object?> ||
        value.keys.every(const <String>{"currency", "balance"}.contains)) &&
    ((value is Map<String, Object?>));
bool _matches48(Object? value) => ((value is String));
bool _matches49(Object? value) => ((value is String));
bool _matches40(Object? value) => ((value is bool));
bool _matches50(Object? value) =>
    (value is! Map<String, Object?> || value.containsKey("ok")) &&
    (value is! Map<String, Object?> || value.containsKey("reason")) &&
    (value is! Map<String, Object?> || !value.containsKey("ok") || _matches51(value["ok"])) &&
    (value is! Map<String, Object?> ||
        !value.containsKey("reason") ||
        _matches52(value["reason"])) &&
    (value is! Map<String, Object?> || value.keys.every(const <String>{"ok", "reason"}.contains)) &&
    ((value is Map<String, Object?>));
bool _matches51(Object? value) => (const <Object?>[false].contains(value)) && ((value is bool));
bool _matches52(Object? value) =>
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
