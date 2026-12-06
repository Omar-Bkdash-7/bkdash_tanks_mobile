import 'dashboard_controller_get_response_suppliers_object_data.dart';
import 'dashboard_controller_get_response_suppliers_object_ok.dart';

class DashboardControllerGetResponseSuppliersObject {
  const DashboardControllerGetResponseSuppliersObject({required this.ok, required this.data});

  factory DashboardControllerGetResponseSuppliersObject.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DashboardControllerGetResponseSuppliersObject(
      ok: DashboardControllerGetResponseSuppliersObjectOk.fromJson(json["ok"]),
      data: DashboardControllerGetResponseSuppliersObjectData.fromJson(
        json["data"] as Map<String, Object?>,
      ),
    );
  }

  final DashboardControllerGetResponseSuppliersObjectOk ok;

  final DashboardControllerGetResponseSuppliersObjectData data;

  static const _knownKeys = <String>{"ok", "data"};

  Map<String, Object?> toJson() => {"ok": this.ok.toJson(), "data": this.data.toJson()};
}
