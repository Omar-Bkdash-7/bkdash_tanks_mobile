import 'dashboard_controller_get_response_suppliers_object_data_buckets_item.dart';
import 'dashboard_controller_get_response_suppliers_object_data_payables_item.dart';

class DashboardControllerGetResponseSuppliersObjectData {
  const DashboardControllerGetResponseSuppliersObjectData({
    required this.payables,
    required this.buckets,
  });

  factory DashboardControllerGetResponseSuppliersObjectData.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DashboardControllerGetResponseSuppliersObjectData(
      payables: (json["payables"] as List<Object?>)
          .map(
            (item) => DashboardControllerGetResponseSuppliersObjectDataPayablesItem.fromJson(
              item as Map<String, Object?>,
            ),
          )
          .toList(),
      buckets: (json["buckets"] as List<Object?>)
          .map(
            (item) => DashboardControllerGetResponseSuppliersObjectDataBucketsItem.fromJson(
              item as Map<String, Object?>,
            ),
          )
          .toList(),
    );
  }

  final List<DashboardControllerGetResponseSuppliersObjectDataPayablesItem> payables;

  final List<DashboardControllerGetResponseSuppliersObjectDataBucketsItem> buckets;

  static const _knownKeys = <String>{"payables", "buckets"};

  Map<String, Object?> toJson() => {
    "payables": this.payables.map((item) => item.toJson()).toList(),
    "buckets": this.buckets.map((item) => item.toJson()).toList(),
  };
}
