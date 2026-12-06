import 'dashboard_controller_get_response_customers_object_data.dart';
import 'dashboard_controller_get_response_customers_object_ok.dart';

class DashboardControllerGetResponseCustomersObject {
  const DashboardControllerGetResponseCustomersObject({required this.ok, required this.data});

  factory DashboardControllerGetResponseCustomersObject.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DashboardControllerGetResponseCustomersObject(
      ok: DashboardControllerGetResponseCustomersObjectOk.fromJson(json["ok"]),
      data: DashboardControllerGetResponseCustomersObjectData.fromJson(
        json["data"] as Map<String, Object?>,
      ),
    );
  }

  final DashboardControllerGetResponseCustomersObjectOk ok;

  final DashboardControllerGetResponseCustomersObjectData data;

  static const _knownKeys = <String>{"ok", "data"};

  Map<String, Object?> toJson() => {"ok": this.ok.toJson(), "data": this.data.toJson()};
}
