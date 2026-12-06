import 'config_controller_get_response_order_states_value_customer_item.dart';
import 'config_controller_get_response_order_states_value_staff_item.dart';

class ConfigControllerGetResponseOrderStatesValue {
  const ConfigControllerGetResponseOrderStatesValue({required this.customer, required this.staff});

  factory ConfigControllerGetResponseOrderStatesValue.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ConfigControllerGetResponseOrderStatesValue(
      customer: (json["customer"] as List<Object?>)
          .map((item) => ConfigControllerGetResponseOrderStatesValueCustomerItem.fromJson(item))
          .toList(),
      staff: (json["staff"] as List<Object?>)
          .map((item) => ConfigControllerGetResponseOrderStatesValueStaffItem.fromJson(item))
          .toList(),
    );
  }

  final List<ConfigControllerGetResponseOrderStatesValueCustomerItem> customer;

  final List<ConfigControllerGetResponseOrderStatesValueStaffItem> staff;

  static const _knownKeys = <String>{"customer", "staff"};

  Map<String, Object?> toJson() => {
    "customer": this.customer.map((item) => item.toJson()).toList(),
    "staff": this.staff.map((item) => item.toJson()).toList(),
  };
}
