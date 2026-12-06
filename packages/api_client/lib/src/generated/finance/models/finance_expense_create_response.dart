import 'finance_expense_create_response_expense.dart';

class FinanceExpenseCreateResponse {
  const FinanceExpenseCreateResponse({required this.expense});

  factory FinanceExpenseCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FinanceExpenseCreateResponse(
      expense: FinanceExpenseCreateResponseExpense.fromJson(
        json["expense"] as Map<String, Object?>,
      ),
    );
  }

  final FinanceExpenseCreateResponseExpense expense;

  static const _knownKeys = <String>{"expense"};

  Map<String, Object?> toJson() => {"expense": this.expense.toJson()};
}
