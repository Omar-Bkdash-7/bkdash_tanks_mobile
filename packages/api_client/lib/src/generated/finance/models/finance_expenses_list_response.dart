import 'finance_expenses_list_response_expenses_item.dart';

class FinanceExpensesListResponse {
  const FinanceExpensesListResponse({
    required this.expenses,
    required this.total,
    required this.limit,
    required this.offset,
    this.nextCursor,
  });

  factory FinanceExpensesListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FinanceExpensesListResponse(
      expenses: (json["expenses"] as List<Object?>)
          .map(
            (item) =>
                FinanceExpensesListResponseExpensesItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
      nextCursor: json.containsKey("nextCursor") ? json["nextCursor"] as String? : null,
    );
  }

  final List<FinanceExpensesListResponseExpensesItem> expenses;

  final int total;

  final int limit;

  final int offset;

  final String? nextCursor;

  static const _knownKeys = <String>{"expenses", "total", "limit", "offset", "nextCursor"};

  Map<String, Object?> toJson() => {
    "expenses": this.expenses.map((item) => item.toJson()).toList(),
    "total": this.total,
    "limit": this.limit,
    "offset": this.offset,
    if (this.nextCursor != null) "nextCursor": this.nextCursor,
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
