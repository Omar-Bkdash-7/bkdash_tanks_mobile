import 'config_controller_get_response_api_version.dart';
import 'config_controller_get_response_auth.dart';
import 'config_controller_get_response_money.dart';
import 'config_controller_get_response_order_states_value.dart';
import 'config_controller_get_response_pagination.dart';

class ConfigControllerGetResponse {
  const ConfigControllerGetResponse({
    required this.apiVersion,
    required this.contractVersion,
    required this.baseCurrency,
    required this.secondaryCurrency,
    required this.currencies,
    required this.factoryTimezone,
    required this.money,
    required this.pagination,
    required this.auth,
    required this.orderStates,
  });

  factory ConfigControllerGetResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ConfigControllerGetResponse(
      apiVersion: ConfigControllerGetResponseApiVersion.fromJson(json["apiVersion"]),
      contractVersion: json["contractVersion"] as String,
      baseCurrency: json["baseCurrency"] as String,
      secondaryCurrency: json["secondaryCurrency"] as String,
      currencies: (json["currencies"] as List<Object?>).map((item) => item as String).toList(),
      factoryTimezone: json["factoryTimezone"] as String,
      money: ConfigControllerGetResponseMoney.fromJson(json["money"] as Map<String, Object?>),
      pagination: ConfigControllerGetResponsePagination.fromJson(
        json["pagination"] as Map<String, Object?>,
      ),
      auth: ConfigControllerGetResponseAuth.fromJson(json["auth"] as Map<String, Object?>),
      orderStates: (json["orderStates"] as Map<String, Object?>).map(
        (key, item) => MapEntry(
          key,
          ConfigControllerGetResponseOrderStatesValue.fromJson(item as Map<String, Object?>),
        ),
      ),
    );
  }

  final ConfigControllerGetResponseApiVersion apiVersion;

  final String contractVersion;

  final String baseCurrency;

  final String secondaryCurrency;

  final List<String> currencies;

  final String factoryTimezone;

  final ConfigControllerGetResponseMoney money;

  final ConfigControllerGetResponsePagination pagination;

  final ConfigControllerGetResponseAuth auth;

  final Map<String, ConfigControllerGetResponseOrderStatesValue> orderStates;

  static const _knownKeys = <String>{
    "apiVersion",
    "contractVersion",
    "baseCurrency",
    "secondaryCurrency",
    "currencies",
    "factoryTimezone",
    "money",
    "pagination",
    "auth",
    "orderStates",
  };

  Map<String, Object?> toJson() => {
    "apiVersion": this.apiVersion.toJson(),
    "contractVersion": this.contractVersion,
    "baseCurrency": this.baseCurrency,
    "secondaryCurrency": this.secondaryCurrency,
    "currencies": this.currencies.map((item) => item).toList(),
    "factoryTimezone": this.factoryTimezone,
    "money": this.money.toJson(),
    "pagination": this.pagination.toJson(),
    "auth": this.auth.toJson(),
    "orderStates": this.orderStates.map((key, item) => MapEntry(key, item.toJson())),
  };
}
