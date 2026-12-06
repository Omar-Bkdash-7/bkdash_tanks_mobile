import 'dashboard_controller_get_response_today_sales_object_data.dart';
import 'dashboard_controller_get_response_today_sales_object_ok.dart';

class DashboardControllerGetResponseTodaySalesObject {
  const DashboardControllerGetResponseTodaySalesObject({required this.ok, required this.data});

  factory DashboardControllerGetResponseTodaySalesObject.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DashboardControllerGetResponseTodaySalesObject(
      ok: DashboardControllerGetResponseTodaySalesObjectOk.fromJson(json["ok"]),
      data: DashboardControllerGetResponseTodaySalesObjectData.fromJson(
        json["data"] as Map<String, Object?>,
      ),
    );
  }

  final DashboardControllerGetResponseTodaySalesObjectOk ok;

  final DashboardControllerGetResponseTodaySalesObjectData data;

  static const _knownKeys = <String>{"ok", "data"};

  Map<String, Object?> toJson() => {"ok": this.ok.toJson(), "data": this.data.toJson()};
}
