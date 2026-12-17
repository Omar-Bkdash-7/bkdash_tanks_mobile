import 'package:bkdash_core/bkdash_core.dart';

/// Whether an expense is still in the books or was voided.
enum ExpenseStatus {
  confirmed('CONFIRMED'),
  voided('VOIDED');

  const ExpenseStatus(this.wireName);

  final String wireName;

  static ExpenseStatus parse(Object? value) {
    for (final status in ExpenseStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown expense status: $value');
  }
}

/// One expense category as `GET /v1/expense-categories` sends it (S8.2).
///
/// `nameEn` is nullable in the contract but always present as a key, so a
/// missing key is a contract break rather than a quiet fallback to Arabic.
final class ExpenseCategory {
  const ExpenseCategory({
    required this.categoryId,
    required this.code,
    required this.name,
    required this.nameEn,
    required this.sortOrder,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ExpenseCategory.fromJson(Map<String, Object?> json) {
    return ExpenseCategory(
      categoryId: _string(json, 'categoryId'),
      code: _string(json, 'code'),
      name: _string(json, 'name'),
      nameEn: _nullableString(json, 'nameEn'),
      sortOrder: _int(json, 'sortOrder'),
      isActive: _bool(json, 'isActive'),
      createdAt: _string(json, 'createdAt'),
      updatedAt: _string(json, 'updatedAt'),
    );
  }

  final String categoryId;
  final String code;
  final String name;
  final String? nameEn;
  final int sortOrder;
  final bool isActive;
  final String createdAt;
  final String updatedAt;
}

/// One page of expense categories.
final class ExpenseCategoryPage {
  const ExpenseCategoryPage({
    required this.categories,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory ExpenseCategoryPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['categories'];
    if (rows is! List<Object?>) {
      throw const FormatException('expense categories must be a list');
    }
    return ExpenseCategoryPage(
      categories: <ExpenseCategory>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            ExpenseCategory.fromJson(row)
          else
            throw const FormatException('an expense category row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<ExpenseCategory> categories;
  final int total;
  final int limit;
  final int offset;
}

/// One recorded expense as the contract snapshot sends it.
///
/// Nullable contract fields (`payee`, `reference`, `equipmentId`, `voidedAt`)
/// still have to be present as keys, even when their value is null.
final class Expense {
  const Expense({
    required this.expenseId,
    required this.docNo,
    required this.categoryId,
    required this.accountId,
    required this.description,
    required this.payee,
    required this.amount,
    required this.currency,
    required this.fxRate,
    required this.amountBase,
    required this.expenseDate,
    required this.reference,
    required this.equipmentId,
    required this.status,
    required this.voidedAt,
    required this.createdAt,
  });

  factory Expense.fromJson(Map<String, Object?> json) {
    return Expense(
      expenseId: _string(json, 'expenseId'),
      docNo: _string(json, 'docNo'),
      categoryId: _string(json, 'categoryId'),
      accountId: _string(json, 'accountId'),
      description: _string(json, 'description'),
      payee: _nullableString(json, 'payee'),
      amount: _string(json, 'amount'),
      currency: _string(json, 'currency'),
      fxRate: _string(json, 'fxRate'),
      amountBase: _string(json, 'amountBase'),
      expenseDate: BusinessDate.parse(_string(json, 'expenseDate')),
      reference: _nullableString(json, 'reference'),
      equipmentId: _nullableString(json, 'equipmentId'),
      status: ExpenseStatus.parse(json['status']),
      voidedAt: _nullableString(json, 'voidedAt'),
      createdAt: _string(json, 'createdAt'),
    );
  }

  final String expenseId;
  final String docNo;
  final String categoryId;
  final String accountId;
  final String description;
  final String? payee;
  final String amount;
  final String currency;
  final String fxRate;
  final String amountBase;
  final BusinessDate expenseDate;
  final String? reference;
  final String? equipmentId;
  final ExpenseStatus status;
  final String? voidedAt;
  final String createdAt;

  bool get isVoided => status == ExpenseStatus.voided;
}

/// One page of expenses.
final class ExpensePage {
  const ExpensePage({
    required this.expenses,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory ExpensePage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['expenses'];
    if (rows is! List<Object?>) {
      throw const FormatException('expenses must be a list');
    }
    return ExpensePage(
      expenses: <Expense>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            Expense.fromJson(row)
          else
            throw const FormatException('an expense row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<Expense> expenses;
  final int total;
  final int limit;
  final int offset;
}

/// The `POST /v1/expenses` body (S8.2).
///
/// The contract requires category, account, description, amount, currency and
/// expense date. Currency must equal the chosen account's currency; the server
/// refuses a mismatch with `currency_mismatch`. `fxRate` defaults to `'1'` so
/// `amountBase` equals the expense amount unless a caller supplies a rate.
final class ExpenseCreateWrite {
  const ExpenseCreateWrite({
    required this.categoryId,
    required this.accountId,
    required this.description,
    required this.amount,
    required this.currency,
    required this.expenseDate,
    this.payee,
    this.fxRate = '1',
    this.reference,
    this.equipmentId,
  });

  /// The contract's amount shape: dec(18,2) with at most two decimals.
  static final RegExp amountPattern = RegExp(r'^\d{1,16}(\.\d{1,2})?$');

  /// The contract's currency shape: exactly three upper-case letters.
  static final RegExp currencyPattern = RegExp(r'^[A-Z]{3}$');

  /// The contract's fx shape: dec(18,6) with at most six decimals.
  static final RegExp fxRatePattern = RegExp(r'^\d{1,12}(\.\d{1,6})?$');

  static const int descriptionMaxLength = 2000;
  static const int payeeMaxLength = 120;
  static const int referenceMaxLength = 60;

  final String categoryId;
  final String accountId;
  final String description;
  final String amount;
  final String currency;
  final BusinessDate expenseDate;
  final String? payee;
  final String fxRate;
  final String? reference;
  final String? equipmentId;

  Map<String, Object?> toJson() {
    final String? trimmedPayee = _trimmedOrNull(payee);
    final String? trimmedReference = _trimmedOrNull(reference);
    final String? trimmedEquipmentId = _trimmedOrNull(equipmentId);
    final String rate = fxRate.trim();
    return <String, Object?>{
      'categoryId': categoryId,
      'accountId': accountId,
      'description': description.trim(),
      'amount': amount.trim(),
      'currency': currency.trim(),
      'fxRate': rate.isEmpty ? '1' : rate,
      'expenseDate': expenseDate.iso8601,
      'payee': ?trimmedPayee,
      'reference': ?trimmedReference,
      'equipmentId': ?trimmedEquipmentId,
    };
  }
}

String? _trimmedOrNull(String? value) {
  if (value == null) return null;
  final String trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('expense.$key must be a non-empty string, got $value');
}

String? _nullableString(Map<String, Object?> map, String key) {
  if (!map.containsKey(key)) {
    throw FormatException('expense.$key must be present, even when null');
  }
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('expense.$key must be a string or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('expense.$key must be an integer, got $value');
}

bool _bool(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is bool) return value;
  throw FormatException('expense.$key must be a boolean, got $value');
}
