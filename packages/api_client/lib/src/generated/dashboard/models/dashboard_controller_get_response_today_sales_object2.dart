import 'dashboard_controller_get_response_today_sales_object2_ok.dart';
import 'dashboard_controller_get_response_today_sales_object2_reason.dart';

class DashboardControllerGetResponseTodaySalesObject2 {
  const DashboardControllerGetResponseTodaySalesObject2({required this.ok, required this.reason});

  factory DashboardControllerGetResponseTodaySalesObject2.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DashboardControllerGetResponseTodaySalesObject2(
      ok: DashboardControllerGetResponseTodaySalesObject2Ok.fromJson(json["ok"]),
      reason: DashboardControllerGetResponseTodaySalesObject2Reason.fromJson(json["reason"]),
    );
  }

  final DashboardControllerGetResponseTodaySalesObject2Ok ok;

  final DashboardControllerGetResponseTodaySalesObject2Reason reason;

  static const _knownKeys = <String>{"ok", "reason"};

  Map<String, Object?> toJson() => {"ok": this.ok.toJson(), "reason": this.reason.toJson()};
}
