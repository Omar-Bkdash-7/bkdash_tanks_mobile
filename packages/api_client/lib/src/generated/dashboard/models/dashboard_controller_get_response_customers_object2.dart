import 'dashboard_controller_get_response_customers_object2_ok.dart';
import 'dashboard_controller_get_response_customers_object2_reason.dart';

class DashboardControllerGetResponseCustomersObject2 {
  const DashboardControllerGetResponseCustomersObject2({required this.ok, required this.reason});

  factory DashboardControllerGetResponseCustomersObject2.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DashboardControllerGetResponseCustomersObject2(
      ok: DashboardControllerGetResponseCustomersObject2Ok.fromJson(json["ok"]),
      reason: DashboardControllerGetResponseCustomersObject2Reason.fromJson(json["reason"]),
    );
  }

  final DashboardControllerGetResponseCustomersObject2Ok ok;

  final DashboardControllerGetResponseCustomersObject2Reason reason;

  static const _knownKeys = <String>{"ok", "reason"};

  Map<String, Object?> toJson() => {"ok": this.ok.toJson(), "reason": this.reason.toJson()};
}
