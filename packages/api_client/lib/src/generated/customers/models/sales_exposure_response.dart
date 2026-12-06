import 'sales_exposure_response_customers_item.dart';

class SalesExposureResponse {
  const SalesExposureResponse({
    required this.fxRate,
    required this.customers,
    required this.totalExposureBase,
  });

  factory SalesExposureResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("fxRate")) {
      throw ArgumentError("Missing required property: fxRate");
    }
    return SalesExposureResponse(
      fxRate: json["fxRate"] as String?,
      customers: (json["customers"] as List<Object?>)
          .map((item) => SalesExposureResponseCustomersItem.fromJson(item as Map<String, Object?>))
          .toList(),
      totalExposureBase: json["totalExposureBase"] as String,
    );
  }

  final String? fxRate;

  final List<SalesExposureResponseCustomersItem> customers;

  final String totalExposureBase;

  static const _knownKeys = <String>{"fxRate", "customers", "totalExposureBase"};

  Map<String, Object?> toJson() => {
    "fxRate": this.fxRate,
    "customers": this.customers.map((item) => item.toJson()).toList(),
    "totalExposureBase": this.totalExposureBase,
  };
}
