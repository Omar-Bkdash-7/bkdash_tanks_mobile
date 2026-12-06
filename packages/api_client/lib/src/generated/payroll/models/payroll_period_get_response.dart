import 'payroll_period_get_response_items_item.dart';
import 'payroll_period_get_response_period.dart';

class PayrollPeriodGetResponse {
  const PayrollPeriodGetResponse({required this.period, required this.items});

  factory PayrollPeriodGetResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PayrollPeriodGetResponse(
      period: PayrollPeriodGetResponsePeriod.fromJson(json["period"] as Map<String, Object?>),
      items: (json["items"] as List<Object?>)
          .map((item) => PayrollPeriodGetResponseItemsItem.fromJson(item as Map<String, Object?>))
          .toList(),
    );
  }

  final PayrollPeriodGetResponsePeriod period;

  final List<PayrollPeriodGetResponseItemsItem> items;

  static const _knownKeys = <String>{"period", "items"};

  Map<String, Object?> toJson() => {
    "period": this.period.toJson(),
    "items": this.items.map((item) => item.toJson()).toList(),
  };
}
