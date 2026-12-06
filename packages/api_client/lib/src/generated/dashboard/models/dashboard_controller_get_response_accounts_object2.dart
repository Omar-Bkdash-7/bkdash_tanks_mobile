import 'dashboard_controller_get_response_accounts_object2_ok.dart';
import 'dashboard_controller_get_response_accounts_object2_reason.dart';

class DashboardControllerGetResponseAccountsObject2 {
  const DashboardControllerGetResponseAccountsObject2({required this.ok, required this.reason});

  factory DashboardControllerGetResponseAccountsObject2.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DashboardControllerGetResponseAccountsObject2(
      ok: DashboardControllerGetResponseAccountsObject2Ok.fromJson(json["ok"]),
      reason: DashboardControllerGetResponseAccountsObject2Reason.fromJson(json["reason"]),
    );
  }

  final DashboardControllerGetResponseAccountsObject2Ok ok;

  final DashboardControllerGetResponseAccountsObject2Reason reason;

  static const _knownKeys = <String>{"ok", "reason"};

  Map<String, Object?> toJson() => {"ok": this.ok.toJson(), "reason": this.reason.toJson()};
}
