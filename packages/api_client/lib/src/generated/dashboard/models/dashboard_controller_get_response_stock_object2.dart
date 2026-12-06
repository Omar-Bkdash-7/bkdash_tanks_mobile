import 'dashboard_controller_get_response_stock_object2_ok.dart';
import 'dashboard_controller_get_response_stock_object2_reason.dart';

class DashboardControllerGetResponseStockObject2 {
  const DashboardControllerGetResponseStockObject2({required this.ok, required this.reason});

  factory DashboardControllerGetResponseStockObject2.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DashboardControllerGetResponseStockObject2(
      ok: DashboardControllerGetResponseStockObject2Ok.fromJson(json["ok"]),
      reason: DashboardControllerGetResponseStockObject2Reason.fromJson(json["reason"]),
    );
  }

  final DashboardControllerGetResponseStockObject2Ok ok;

  final DashboardControllerGetResponseStockObject2Reason reason;

  static const _knownKeys = <String>{"ok", "reason"};

  Map<String, Object?> toJson() => {"ok": this.ok.toJson(), "reason": this.reason.toJson()};
}
