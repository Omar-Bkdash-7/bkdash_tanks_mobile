import 'finance_expenses_list_response_expenses_item_status.dart';

class FinanceExpensesListResponseExpensesItem {
  const FinanceExpensesListResponseExpensesItem({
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

  factory FinanceExpensesListResponseExpensesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("payee")) {
      throw ArgumentError("Missing required property: payee");
    }
    if (!json.containsKey("reference")) {
      throw ArgumentError("Missing required property: reference");
    }
    if (!json.containsKey("equipmentId")) {
      throw ArgumentError("Missing required property: equipmentId");
    }
    if (!json.containsKey("voidedAt")) {
      throw ArgumentError("Missing required property: voidedAt");
    }
    return FinanceExpensesListResponseExpensesItem(
      expenseId: json["expenseId"] as String,
      docNo: json["docNo"] as String,
      categoryId: json["categoryId"] as String,
      accountId: json["accountId"] as String,
      description: json["description"] as String,
      payee: json["payee"] as String?,
      amount: json["amount"] as String,
      currency: json["currency"] as String,
      fxRate: json["fxRate"] as String,
      amountBase: json["amountBase"] as String,
      expenseDate: json["expenseDate"] as String,
      reference: json["reference"] as String?,
      equipmentId: json["equipmentId"] as String?,
      status: FinanceExpensesListResponseExpensesItemStatus.fromJson(json["status"]),
      voidedAt: json["voidedAt"] == null
          ? null
          : DateTime.parse(json["voidedAt"] as String).toUtc(),
      createdAt: DateTime.parse(json["createdAt"] as String).toUtc(),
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

  final String expenseDate;

  final String? reference;

  final String? equipmentId;

  final FinanceExpensesListResponseExpensesItemStatus status;

  final DateTime? voidedAt;

  final DateTime createdAt;

  static const _knownKeys = <String>{
    "expenseId",
    "docNo",
    "categoryId",
    "accountId",
    "description",
    "payee",
    "amount",
    "currency",
    "fxRate",
    "amountBase",
    "expenseDate",
    "reference",
    "equipmentId",
    "status",
    "voidedAt",
    "createdAt",
  };

  Map<String, Object?> toJson() => {
    "expenseId": this.expenseId,
    "docNo": this.docNo,
    "categoryId": this.categoryId,
    "accountId": this.accountId,
    "description": this.description,
    "payee": this.payee,
    "amount": this.amount,
    "currency": this.currency,
    "fxRate": this.fxRate,
    "amountBase": this.amountBase,
    "expenseDate": this.expenseDate,
    "reference": this.reference,
    "equipmentId": this.equipmentId,
    "status": this.status.toJson(),
    "voidedAt": this.voidedAt?.toUtc().toIso8601String(),
    "createdAt": this.createdAt.toUtc().toIso8601String(),
  };
}
