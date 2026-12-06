import 'dashboard_controller_get_response_suppliers_object2_ok.dart';
import 'dashboard_controller_get_response_suppliers_object2_reason.dart';

class DashboardControllerGetResponseSuppliersObject2 {
  const DashboardControllerGetResponseSuppliersObject2({required this.ok, required this.reason});

  factory DashboardControllerGetResponseSuppliersObject2.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DashboardControllerGetResponseSuppliersObject2(
      ok: DashboardControllerGetResponseSuppliersObject2Ok.fromJson(json["ok"]),
      reason: DashboardControllerGetResponseSuppliersObject2Reason.fromJson(json["reason"]),
    );
  }

  final DashboardControllerGetResponseSuppliersObject2Ok ok;

  final DashboardControllerGetResponseSuppliersObject2Reason reason;

  static const _knownKeys = <String>{"ok", "reason"};

  Map<String, Object?> toJson() => {"ok": this.ok.toJson(), "reason": this.reason.toJson()};
}
