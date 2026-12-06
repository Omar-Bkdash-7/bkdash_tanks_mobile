import 'payroll_periods_list_response_periods_item.dart';

class PayrollPeriodsListResponse {
  const PayrollPeriodsListResponse({
    required this.periods,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory PayrollPeriodsListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PayrollPeriodsListResponse(
      periods: (json["periods"] as List<Object?>)
          .map(
            (item) => PayrollPeriodsListResponsePeriodsItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
    );
  }

  final List<PayrollPeriodsListResponsePeriodsItem> periods;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"periods", "total", "limit", "offset"};

  Map<String, Object?> toJson() => {
    "periods": this.periods.map((item) => item.toJson()).toList(),
    "total": this.total,
    "limit": this.limit,
    "offset": this.offset,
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
