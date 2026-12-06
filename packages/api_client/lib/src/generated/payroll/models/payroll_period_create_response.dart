import 'payroll_period_create_response_period.dart';

class PayrollPeriodCreateResponse {
  const PayrollPeriodCreateResponse({required this.period});

  factory PayrollPeriodCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PayrollPeriodCreateResponse(
      period: PayrollPeriodCreateResponsePeriod.fromJson(json["period"] as Map<String, Object?>),
    );
  }

  final PayrollPeriodCreateResponsePeriod period;

  static const _knownKeys = <String>{"period"};

  Map<String, Object?> toJson() => {"period": this.period.toJson()};
}
