import 'sales_exposure_response_customers_item_balances_item.dart';

class SalesExposureResponseCustomersItem {
  const SalesExposureResponseCustomersItem({
    required this.customerId,
    required this.code,
    required this.name,
    required this.balances,
    required this.exposureBase,
    required this.creditLimitBase,
    required this.headroomBase,
    required this.overLimit,
  });

  factory SalesExposureResponseCustomersItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("creditLimitBase")) {
      throw ArgumentError("Missing required property: creditLimitBase");
    }
    if (!json.containsKey("headroomBase")) {
      throw ArgumentError("Missing required property: headroomBase");
    }
    return SalesExposureResponseCustomersItem(
      customerId: json["customerId"] as String,
      code: json["code"] as String,
      name: json["name"] as String,
      balances: (json["balances"] as List<Object?>)
          .map(
            (item) => SalesExposureResponseCustomersItemBalancesItem.fromJson(
              item as Map<String, Object?>,
            ),
          )
          .toList(),
      exposureBase: json["exposureBase"] as String,
      creditLimitBase: json["creditLimitBase"] as String?,
      headroomBase: json["headroomBase"] as String?,
      overLimit: json["overLimit"] as bool,
    );
  }

  final String customerId;

  final String code;

  final String name;

  final List<SalesExposureResponseCustomersItemBalancesItem> balances;

  final String exposureBase;

  final String? creditLimitBase;

  final String? headroomBase;

  final bool overLimit;

  static const _knownKeys = <String>{
    "customerId",
    "code",
    "name",
    "balances",
    "exposureBase",
    "creditLimitBase",
    "headroomBase",
    "overLimit",
  };

  Map<String, Object?> toJson() => {
    "customerId": this.customerId,
    "code": this.code,
    "name": this.name,
    "balances": this.balances.map((item) => item.toJson()).toList(),
    "exposureBase": this.exposureBase,
    "creditLimitBase": this.creditLimitBase,
    "headroomBase": this.headroomBase,
    "overLimit": this.overLimit,
  };
}
