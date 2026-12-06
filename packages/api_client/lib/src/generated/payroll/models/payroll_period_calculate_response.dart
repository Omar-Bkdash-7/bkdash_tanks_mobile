import 'payroll_period_calculate_response_period.dart';

class PayrollPeriodCalculateResponse {
  const PayrollPeriodCalculateResponse({
    required this.period,
    required this.items,
    required this.totalNetBase,
  });

  factory PayrollPeriodCalculateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PayrollPeriodCalculateResponse(
      period: PayrollPeriodCalculateResponsePeriod.fromJson(json["period"] as Map<String, Object?>),
      items: _readJsonInteger(json["items"]),
      totalNetBase: json["totalNetBase"] as String,
    );
  }

  final PayrollPeriodCalculateResponsePeriod period;

  final int items;

  final String totalNetBase;

  static const _knownKeys = <String>{"period", "items", "totalNetBase"};

  Map<String, Object?> toJson() => {
    "period": this.period.toJson(),
    "items": this.items,
    "totalNetBase": this.totalNetBase,
  };
}

int _readJsonInteger(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is double && value.isFinite && value == value.toInt()) {
    return value.toInt();
  }
  throw FormatException('Expected a JSON integer.', value);
}
