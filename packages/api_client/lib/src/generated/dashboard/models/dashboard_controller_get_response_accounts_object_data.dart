import 'dashboard_controller_get_response_accounts_object_data_accounts_item.dart';
import 'dashboard_controller_get_response_accounts_object_data_totals_item.dart';

class DashboardControllerGetResponseAccountsObjectData {
  const DashboardControllerGetResponseAccountsObjectData({
    required this.accounts,
    required this.totals,
    required this.truncated,
  });

  factory DashboardControllerGetResponseAccountsObjectData.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DashboardControllerGetResponseAccountsObjectData(
      accounts: (json["accounts"] as List<Object?>)
          .map(
            (item) => DashboardControllerGetResponseAccountsObjectDataAccountsItem.fromJson(
              item as Map<String, Object?>,
            ),
          )
          .toList(),
      totals: (json["totals"] as List<Object?>)
          .map(
            (item) => DashboardControllerGetResponseAccountsObjectDataTotalsItem.fromJson(
              item as Map<String, Object?>,
            ),
          )
          .toList(),
      truncated: json["truncated"] as bool,
    );
  }

  final List<DashboardControllerGetResponseAccountsObjectDataAccountsItem> accounts;

  final List<DashboardControllerGetResponseAccountsObjectDataTotalsItem> totals;

  final bool truncated;

  static const _knownKeys = <String>{"accounts", "totals", "truncated"};

  Map<String, Object?> toJson() => {
    "accounts": this.accounts.map((item) => item.toJson()).toList(),
    "totals": this.totals.map((item) => item.toJson()).toList(),
    "truncated": this.truncated,
  };
}
