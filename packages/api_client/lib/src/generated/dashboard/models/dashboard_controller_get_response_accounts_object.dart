import 'dashboard_controller_get_response_accounts_object_data.dart';
import 'dashboard_controller_get_response_accounts_object_ok.dart';

class DashboardControllerGetResponseAccountsObject {
  const DashboardControllerGetResponseAccountsObject({required this.ok, required this.data});

  factory DashboardControllerGetResponseAccountsObject.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DashboardControllerGetResponseAccountsObject(
      ok: DashboardControllerGetResponseAccountsObjectOk.fromJson(json["ok"]),
      data: DashboardControllerGetResponseAccountsObjectData.fromJson(
        json["data"] as Map<String, Object?>,
      ),
    );
  }

  final DashboardControllerGetResponseAccountsObjectOk ok;

  final DashboardControllerGetResponseAccountsObjectData data;

  static const _knownKeys = <String>{"ok", "data"};

  Map<String, Object?> toJson() => {"ok": this.ok.toJson(), "data": this.data.toJson()};
}
