import 'payroll_item_pay_response_item.dart';
import 'payroll_item_pay_response_period.dart';

class PayrollItemPayResponse {
  const PayrollItemPayResponse({required this.item, required this.period});

  factory PayrollItemPayResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PayrollItemPayResponse(
      item: PayrollItemPayResponseItem.fromJson(json["item"] as Map<String, Object?>),
      period: PayrollItemPayResponsePeriod.fromJson(json["period"] as Map<String, Object?>),
    );
  }

  final PayrollItemPayResponseItem item;

  final PayrollItemPayResponsePeriod period;

  static const _knownKeys = <String>{"item", "period"};

  Map<String, Object?> toJson() => {"item": this.item.toJson(), "period": this.period.toJson()};
}
