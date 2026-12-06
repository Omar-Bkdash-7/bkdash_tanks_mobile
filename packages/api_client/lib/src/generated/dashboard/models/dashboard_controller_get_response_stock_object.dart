import 'dashboard_controller_get_response_stock_object_data.dart';
import 'dashboard_controller_get_response_stock_object_ok.dart';

class DashboardControllerGetResponseStockObject {
  const DashboardControllerGetResponseStockObject({required this.ok, required this.data});

  factory DashboardControllerGetResponseStockObject.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DashboardControllerGetResponseStockObject(
      ok: DashboardControllerGetResponseStockObjectOk.fromJson(json["ok"]),
      data: DashboardControllerGetResponseStockObjectData.fromJson(
        json["data"] as Map<String, Object?>,
      ),
    );
  }

  final DashboardControllerGetResponseStockObjectOk ok;

  final DashboardControllerGetResponseStockObjectData data;

  static const _knownKeys = <String>{"ok", "data"};

  Map<String, Object?> toJson() => {"ok": this.ok.toJson(), "data": this.data.toJson()};
}
