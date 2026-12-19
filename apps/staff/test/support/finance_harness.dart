import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/app/providers.dart';
import 'package:bkdash_staff/features/finance/application/accounts_controller.dart';
import 'package:bkdash_staff/features/finance/application/expenses_controller.dart';
import 'package:bkdash_staff/features/finance/application/financial_reports_controller.dart';
import 'package:bkdash_staff/features/finance/application/rates_controller.dart';
import 'package:bkdash_staff/features/finance/application/transfers_controller.dart';
import 'package:bkdash_staff/features/finance/data/accounts_repository.dart';
import 'package:bkdash_staff/features/finance/data/expenses_repository.dart';
import 'package:bkdash_staff/features/finance/data/financial_reports_repository.dart';
import 'package:bkdash_staff/features/finance/data/rates_repository.dart';
import 'package:bkdash_staff/features/finance/data/transfers_repository.dart';
import 'package:bkdash_staff/features/finance/domain/account.dart';
import 'package:bkdash_staff/features/finance/domain/exchange_rate.dart';
import 'package:bkdash_staff/features/finance/domain/expense.dart';
import 'package:bkdash_staff/features/finance/domain/financial_report.dart';
import 'package:bkdash_staff/features/finance/domain/transfer.dart';
import 'package:bkdash_staff/features/finance/presentation/account_form_screen.dart';
import 'package:bkdash_staff/features/finance/presentation/accounts_screen.dart';
import 'package:bkdash_staff/features/finance/presentation/expense_detail_screen.dart';
import 'package:bkdash_staff/features/finance/presentation/expense_form_screen.dart';
import 'package:bkdash_staff/features/finance/presentation/expenses_screen.dart';
import 'package:bkdash_staff/features/finance/presentation/financial_reports_screen.dart';
import 'package:bkdash_staff/features/finance/presentation/rate_form_screen.dart';
import 'package:bkdash_staff/features/finance/presentation/rates_screen.dart';
import 'package:bkdash_staff/features/finance/presentation/transfer_detail_screen.dart';
import 'package:bkdash_staff/features/finance/presentation/transfer_form_screen.dart';
import 'package:bkdash_staff/features/finance/presentation/transfers_screen.dart';
import 'package:bkdash_staff/features/privacy/application/privacy_providers.dart';
import 'package:bkdash_staff/features/privacy/domain/screen_privacy.dart';
import 'package:bkdash_staff/features/privacy/presentation/sensitive_screen.dart';
import 'package:bkdash_staff/features/sales/application/invoices_controller.dart';
import 'package:bkdash_staff/features/sales/data/exchange_rates_repository.dart';
import 'package:bkdash_staff/features/sales/domain/official_rates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'staff_harness.dart';

/// One finance account in the contract's shape.
Map<String, Object?> financeAccountBody({
  String id = 'acc-1',
  String code = 'CASH-SYP',
  String name = 'Main cashbox',
  String type = 'CASH',
  String currency = 'SYP',
  String openingBalance = '1000000.00',
  String openingDate = '2026-01-01',
  bool isDefault = true,
  bool isActive = true,
  String balance = '1500000.00',
  String createdAt = '2026-01-01T09:00:00.000Z',
  String updatedAt = '2026-01-01T09:00:00.000Z',
}) => <String, Object?>{
  'accountId': id,
  'code': code,
  'name': name,
  'type': type,
  'currency': currency,
  'openingBalance': openingBalance,
  'openingDate': openingDate,
  'isDefault': isDefault,
  'isActive': isActive,
  'balance': balance,
  'createdAt': createdAt,
  'updatedAt': updatedAt,
};

/// A finance accounts source over mutable rows that records every request.
final class FakeFinanceAccounts implements AccountsSource {
  FakeFinanceAccounts({List<Map<String, Object?>>? rows, this.listFailure, this.createFailure})
    : rows =
          rows ??
          <Map<String, Object?>>[
            financeAccountBody(),
            financeAccountBody(
              id: 'acc-2',
              code: 'BANK-USD',
              name: 'Bank in USD',
              type: 'BANK',
              currency: 'USD',
              openingBalance: '100.00',
              isDefault: false,
              balance: '250.00',
            ),
          ];

  final List<Map<String, Object?>> rows;
  AppFailure? listFailure;
  AppFailure? createFailure;

  int listCalls = 0;
  String? lastCurrency;
  FinanceAccountType? lastType;
  bool? lastIsActive;
  int lastLimit = 20;
  int lastOffset = 0;
  FinanceAccountCreateWrite? lastCreate;
  final List<String> keys = <String>[];

  @override
  Future<FinanceAccountPage> list({
    String? currency,
    FinanceAccountType? type,
    bool? isActive,
    int limit = 20,
    int offset = 0,
  }) async {
    listCalls++;
    lastCurrency = currency;
    lastType = type;
    lastIsActive = isActive;
    lastLimit = limit;
    lastOffset = offset;
    final AppFailure? thrown = listFailure;
    if (thrown != null) throw thrown;
    final List<Map<String, Object?>> matched = rows
        .where(
          (row) =>
              (currency == null || row['currency'] == currency) &&
              (type == null || row['type'] == type.wireName) &&
              (isActive == null || row['isActive'] == isActive),
        )
        .toList();
    return FinanceAccountPage.fromJson(<String, Object?>{
      'accounts': matched.skip(offset).take(limit).toList(),
      'total': matched.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<FinanceAccount> create(
    FinanceAccountCreateWrite write, {
    required String idempotencyKey,
  }) async {
    lastCreate = write;
    keys.add(idempotencyKey);
    final AppFailure? thrown = createFailure;
    if (thrown != null) throw thrown;
    final Map<String, Object?> row = financeAccountBody(
      id: 'acc-new',
      code: write.code,
      name: write.name,
      type: write.type.wireName,
      currency: write.currency,
      openingBalance: write.openingBalance,
      openingDate: write.openingDate.iso8601,
      isDefault: write.isDefault,
      balance: write.openingBalance,
    );
    rows.add(row);
    return FinanceAccount.fromJson(row);
  }
}

/// One expense category in the contract's shape.
Map<String, Object?> expenseCategoryBody({
  String id = 'cat-1',
  String code = 'RENT',
  String name = 'إيجار',
  String? nameEn = 'Rent',
  int sortOrder = 1,
  bool isActive = true,
  String createdAt = '2026-01-01T09:00:00.000Z',
  String updatedAt = '2026-01-01T09:00:00.000Z',
}) => <String, Object?>{
  'categoryId': id,
  'code': code,
  'name': name,
  'nameEn': nameEn,
  'sortOrder': sortOrder,
  'isActive': isActive,
  'createdAt': createdAt,
  'updatedAt': updatedAt,
};

/// One expense snapshot in the contract's shape.
Map<String, Object?> expenseBody({
  String id = 'exp-1',
  String docNo = 'EXP-2026-0001',
  String categoryId = 'cat-1',
  String accountId = 'acc-1',
  String description = 'Office rent',
  String? payee = 'Landlord',
  String amount = '500000.00',
  String currency = 'SYP',
  String fxRate = '1',
  String? amountBase,
  String expenseDate = '2026-05-09',
  String? reference = 'INV-1',
  String? equipmentId,
  String status = 'CONFIRMED',
  String? voidedAt,
  String createdAt = '2026-05-09T09:00:00.000Z',
}) => <String, Object?>{
  'expenseId': id,
  'docNo': docNo,
  'categoryId': categoryId,
  'accountId': accountId,
  'description': description,
  'payee': payee,
  'amount': amount,
  'currency': currency,
  'fxRate': fxRate,
  'amountBase': amountBase ?? amount,
  'expenseDate': expenseDate,
  'reference': reference,
  'equipmentId': equipmentId,
  'status': status,
  'voidedAt': voidedAt,
  'createdAt': createdAt,
};

/// A finance expenses source over mutable rows that records every request.
final class FakeExpenses implements ExpensesSource {
  FakeExpenses({
    List<Map<String, Object?>>? rows,
    List<Map<String, Object?>>? categories,
    this.categoriesFailure,
    this.listFailure,
    this.getFailure,
    this.createFailure,
  }) : rows =
           rows ??
           <Map<String, Object?>>[
             expenseBody(),
             expenseBody(
               id: 'exp-2',
               docNo: 'EXP-2026-0002',
               categoryId: 'cat-2',
               accountId: 'acc-2',
               description: 'Generator fuel',
               payee: null,
               amount: '75.50',
               currency: 'USD',
               fxRate: '12000',
               amountBase: '906000.00',
               expenseDate: '2026-05-08',
               reference: null,
               status: 'VOIDED',
               voidedAt: '2026-05-09T10:00:00.000Z',
             ),
           ],
       categoryRows =
           categories ??
           <Map<String, Object?>>[
             expenseCategoryBody(),
             expenseCategoryBody(
               id: 'cat-2',
               code: 'FUEL',
               name: 'وقود',
               nameEn: 'Fuel',
               sortOrder: 2,
             ),
             expenseCategoryBody(
               id: 'cat-3',
               code: 'LEGACY',
               name: 'قديم',
               nameEn: null,
               sortOrder: 3,
               isActive: false,
             ),
           ];

  final List<Map<String, Object?>> rows;
  final List<Map<String, Object?>> categoryRows;
  AppFailure? categoriesFailure;
  AppFailure? listFailure;
  AppFailure? getFailure;
  AppFailure? createFailure;

  int categoryCalls = 0;
  bool? lastIsActive;
  int lastCategoryLimit = 100;
  int lastCategoryOffset = 0;
  int listCalls = 0;
  String? lastListCategoryId;
  String? lastListAccountId;
  ExpenseStatus? lastListStatus;
  BusinessDate? lastFrom;
  BusinessDate? lastTo;
  int lastLimit = 20;
  int lastOffset = 0;
  int getCalls = 0;
  String? lastGetId;
  ExpenseCreateWrite? lastCreate;
  final List<String> keys = <String>[];

  @override
  Future<ExpenseCategoryPage> categories({bool? isActive, int limit = 100, int offset = 0}) async {
    categoryCalls++;
    lastIsActive = isActive;
    lastCategoryLimit = limit;
    lastCategoryOffset = offset;
    final AppFailure? thrown = categoriesFailure;
    if (thrown != null) throw thrown;
    final List<Map<String, Object?>> matched = categoryRows
        .where((row) => isActive == null || row['isActive'] == isActive)
        .toList();
    return ExpenseCategoryPage.fromJson(<String, Object?>{
      'categories': matched.skip(offset).take(limit).toList(),
      'total': matched.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<ExpensePage> list({
    String? categoryId,
    String? accountId,
    ExpenseStatus? status,
    BusinessDate? from,
    BusinessDate? to,
    int limit = 20,
    int offset = 0,
  }) async {
    listCalls++;
    lastListCategoryId = categoryId;
    lastListAccountId = accountId;
    lastListStatus = status;
    lastFrom = from;
    lastTo = to;
    lastLimit = limit;
    lastOffset = offset;
    final AppFailure? thrown = listFailure;
    if (thrown != null) throw thrown;
    final List<Map<String, Object?>> matched = rows.where((row) {
      if (categoryId != null && row['categoryId'] != categoryId) return false;
      if (accountId != null && row['accountId'] != accountId) return false;
      if (status != null && row['status'] != status.wireName) return false;
      final String date = row['expenseDate']! as String;
      if (from != null && date.compareTo(from.iso8601) < 0) return false;
      if (to != null && date.compareTo(to.iso8601) > 0) return false;
      return true;
    }).toList();
    return ExpensePage.fromJson(<String, Object?>{
      'expenses': matched.skip(offset).take(limit).toList(),
      'total': matched.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<Expense> get(String expenseId) async {
    getCalls++;
    lastGetId = expenseId;
    final AppFailure? thrown = getFailure;
    if (thrown != null) throw thrown;
    final Map<String, Object?>? row = rows
        .where((item) => item['expenseId'] == expenseId)
        .firstOrNull;
    if (row == null) throw const NotFoundFailure();
    return Expense.fromJson(row);
  }

  @override
  Future<Expense> create(ExpenseCreateWrite write, {required String idempotencyKey}) async {
    lastCreate = write;
    keys.add(idempotencyKey);
    final AppFailure? thrown = createFailure;
    if (thrown != null) throw thrown;
    final Map<String, Object?> row = expenseBody(
      id: 'exp-new',
      docNo: 'EXP-2026-0099',
      categoryId: write.categoryId,
      accountId: write.accountId,
      description: write.description,
      payee: write.payee,
      amount: write.amount,
      currency: write.currency,
      fxRate: write.fxRate,
      amountBase: write.amount,
      expenseDate: write.expenseDate.iso8601,
      reference: write.reference,
      equipmentId: write.equipmentId,
    );
    rows.insert(0, row);
    return Expense.fromJson(row);
  }
}

/// One transfer snapshot in the contract's shape.
Map<String, Object?> transferBody({
  String id = 'trf-1',
  String docNo = 'TRF-2026-0001',
  String fromAccountId = 'acc-1',
  String toAccountId = 'acc-2',
  String fromCurrency = 'SYP',
  String toCurrency = 'USD',
  String fromAmount = '125000.00',
  String toAmount = '10.00',
  String fxRate = '12500.000000',
  String transferDate = '2026-05-09',
  String status = 'CONFIRMED',
  String? note = 'Monthly transfer',
  String? voidedAt,
  String createdAt = '2026-05-09T09:00:00.000Z',
}) => <String, Object?>{
  'transferId': id,
  'docNo': docNo,
  'fromAccountId': fromAccountId,
  'toAccountId': toAccountId,
  'fromCurrency': fromCurrency,
  'toCurrency': toCurrency,
  'fromAmount': fromAmount,
  'toAmount': toAmount,
  'fxRate': fxRate,
  'transferDate': transferDate,
  'status': status,
  'note': note,
  'voidedAt': voidedAt,
  'createdAt': createdAt,
};

/// A finance transfers source over mutable rows that records every request.
final class FakeTransfers implements TransfersSource {
  FakeTransfers({
    List<Map<String, Object?>>? rows,
    Map<String, String>? accountCurrencies,
    this.listFailure,
    this.getFailure,
    this.createFailure,
    this.createWarning,
  }) : rows =
           rows ??
           <Map<String, Object?>>[
             transferBody(),
             transferBody(
               id: 'trf-2',
               docNo: 'TRF-2026-0002',
               fromAccountId: 'acc-2',
               toAccountId: 'acc-1',
               fromCurrency: 'USD',
               toCurrency: 'SYP',
               fromAmount: '75.50',
               toAmount: '943750.00',
               fxRate: '12500.000000',
               transferDate: '2026-05-08',
               status: 'VOIDED',
               note: null,
               voidedAt: '2026-05-09T10:00:00.000Z',
             ),
           ],
       accountCurrencies = accountCurrencies ?? <String, String>{'acc-1': 'SYP', 'acc-2': 'USD'};

  final List<Map<String, Object?>> rows;
  final Map<String, String> accountCurrencies;
  String baseCurrency = 'SYP';
  AppFailure? listFailure;
  AppFailure? getFailure;
  AppFailure? createFailure;
  String? createWarning;

  int listCalls = 0;
  String? lastListFromAccountId;
  String? lastListToAccountId;
  TransferStatus? lastListStatus;
  BusinessDate? lastFrom;
  BusinessDate? lastTo;
  int lastLimit = 20;
  int lastOffset = 0;
  int getCalls = 0;
  String? lastGetId;
  TransferCreateWrite? lastCreate;
  final List<String> keys = <String>[];

  @override
  Future<TransferPage> list({
    String? fromAccountId,
    String? toAccountId,
    TransferStatus? status,
    BusinessDate? from,
    BusinessDate? to,
    int limit = 20,
    int offset = 0,
  }) async {
    listCalls++;
    lastListFromAccountId = fromAccountId;
    lastListToAccountId = toAccountId;
    lastListStatus = status;
    lastFrom = from;
    lastTo = to;
    lastLimit = limit;
    lastOffset = offset;
    final AppFailure? thrown = listFailure;
    if (thrown != null) throw thrown;
    final List<Map<String, Object?>> matched = rows.where((row) {
      if (fromAccountId != null && row['fromAccountId'] != fromAccountId) return false;
      if (toAccountId != null && row['toAccountId'] != toAccountId) return false;
      if (status != null && row['status'] != status.wireName) return false;
      final String date = row['transferDate']! as String;
      if (from != null && date.compareTo(from.iso8601) < 0) return false;
      if (to != null && date.compareTo(to.iso8601) > 0) return false;
      return true;
    }).toList();
    return TransferPage.fromJson(<String, Object?>{
      'transfers': matched.skip(offset).take(limit).toList(),
      'total': matched.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<AccountTransfer> get(String transferId) async {
    getCalls++;
    lastGetId = transferId;
    final AppFailure? thrown = getFailure;
    if (thrown != null) throw thrown;
    final Map<String, Object?>? row = rows
        .where((item) => item['transferId'] == transferId)
        .firstOrNull;
    if (row == null) throw const NotFoundFailure();
    return AccountTransfer.fromJson(row);
  }

  @override
  Future<TransferResult> create(TransferCreateWrite write, {required String idempotencyKey}) async {
    lastCreate = write;
    keys.add(idempotencyKey);
    final AppFailure? thrown = createFailure;
    if (thrown != null) throw thrown;
    final String fromCurrency = accountCurrencies[write.fromAccountId] ?? 'SYP';
    final String toCurrency = accountCurrencies[write.toAccountId] ?? 'SYP';
    String toAmount = write.fromAmount;
    String fxRate = '1.000000';
    final TransferQuoteResult quote = quoteTransfer(
      fromCurrency: fromCurrency,
      toCurrency: toCurrency,
      fromAmount: write.fromAmount,
      baseCurrency: baseCurrency,
      fxRate: write.fxRate,
    );
    if (quote.isOk) {
      toAmount = quote.quote!.toAmount;
      fxRate = quote.quote!.rate;
    }
    final Map<String, Object?> row = transferBody(
      id: 'trf-new',
      docNo: 'TRF-2026-0099',
      fromAccountId: write.fromAccountId,
      toAccountId: write.toAccountId,
      fromCurrency: fromCurrency,
      toCurrency: toCurrency,
      fromAmount: write.fromAmount,
      toAmount: toAmount,
      fxRate: fxRate,
      transferDate: write.transferDate.iso8601,
      note: write.note,
    );
    rows.insert(0, row);
    return TransferResult(transfer: AccountTransfer.fromJson(row), deviationWarning: createWarning);
  }
}

OfficialRates defaultOfficialRates() => OfficialRates.fromJson(<String, Object?>{
  'baseCurrency': 'SYP',
  'rates': <Map<String, Object?>>[
    <String, Object?>{
      'currency': 'USD',
      'rate': '12500',
      'effectiveAt': '2026-01-01T00:00:00.000Z',
    },
  ],
});

/// One current-rate snapshot in the contract's shape.
Map<String, Object?> rateSnapshotBody({
  String currency = 'USD',
  String rate = '12500',
  String effectiveAt = '2026-01-01T00:00:00.000Z',
}) => <String, Object?>{'currency': currency, 'rate': rate, 'effectiveAt': effectiveAt};

/// One rate-history row in the contract's shape.
Map<String, Object?> rateHistoryBody({
  String id = 'rate-1',
  String currency = 'USD',
  String rate = '12500',
  String effectiveAt = '2026-01-01T00:00:00.000Z',
}) => <String, Object?>{
  'id': id,
  ...rateSnapshotBody(currency: currency, rate: rate, effectiveAt: effectiveAt),
};

final class FakeOfficialRates implements ExchangeRatesSource {
  FakeOfficialRates(this.rates);

  OfficialRates rates;
  int calls = 0;

  @override
  Future<OfficialRates> current() async {
    calls++;
    return rates;
  }

  void put(String currency, String rate) {
    if (currency == rates.baseCurrency) return;
    rates = OfficialRates(
      baseCurrency: rates.baseCurrency,
      rates: Map<String, String>.unmodifiable(<String, String>{...rates.rates, currency: rate}),
    );
  }
}

/// A finance rates source over mutable rows that records every request.
final class FakeRates implements RatesSource {
  FakeRates({
    List<Map<String, Object?>>? currentRows,
    List<Map<String, Object?>>? historyRows,
    FakeOfficialRates? official,
    this.baseCurrency = 'SYP',
    this.currentFailure,
    this.historyFailure,
    this.moreFailure,
    this.setFailure,
    this.pageSize = 50,
    DateTime? now,
  }) : currentRows = currentRows ?? <Map<String, Object?>>[rateSnapshotBody()],
       historyRows = historyRows ?? <Map<String, Object?>>[rateHistoryBody()],
       official = official ?? FakeOfficialRates(defaultOfficialRates()),
       now = now ?? DateTime.utc(2026, 5, 10, 9);

  final List<Map<String, Object?>> currentRows;
  final List<Map<String, Object?>> historyRows;
  final FakeOfficialRates official;
  final String baseCurrency;
  final DateTime now;
  final int pageSize;
  AppFailure? currentFailure;
  AppFailure? historyFailure;
  AppFailure? moreFailure;
  AppFailure? setFailure;

  int currentCalls = 0;
  int historyCalls = 0;
  String? lastCurrency;
  DateTime? lastFrom;
  DateTime? lastTo;
  int lastLimit = 50;
  String? lastCursor;
  int setCalls = 0;
  RateWrite? lastWrite;
  final List<String> keys = <String>[];

  @override
  Future<CurrentRates> current() async {
    currentCalls++;
    final AppFailure? thrown = currentFailure;
    if (thrown != null) throw thrown;
    return CurrentRates.fromJson(<String, Object?>{
      'baseCurrency': baseCurrency,
      'rates': currentRows,
    });
  }

  @override
  Future<RateHistoryPage> history({
    String? currency,
    DateTime? from,
    DateTime? to,
    int limit = 50,
    String? cursor,
  }) async {
    historyCalls++;
    lastCurrency = currency;
    lastFrom = from;
    lastTo = to;
    lastLimit = limit;
    lastCursor = cursor;
    final AppFailure? thrown = cursor == null ? historyFailure : (moreFailure ?? historyFailure);
    if (thrown != null) throw thrown;
    final List<Map<String, Object?>> matched = historyRows.where((row) {
      if (currency != null && row['currency'] != currency) return false;
      final DateTime instant = DateTime.parse(row['effectiveAt']! as String);
      if (from != null && instant.isBefore(from.toUtc())) return false;
      if (to != null && instant.isAfter(to.toUtc())) return false;
      return true;
    }).toList();
    final int offset = cursor == null ? 0 : int.tryParse(cursor.replaceFirst('cursor-', '')) ?? 0;
    final int take = limit > pageSize ? pageSize : limit;
    final List<Map<String, Object?>> rows = matched.skip(offset).take(take).toList();
    final int nextOffset = offset + rows.length;
    final String? next = nextOffset < matched.length ? 'cursor-$nextOffset' : null;
    return RateHistoryPage.fromJson(<String, Object?>{
      'baseCurrency': baseCurrency,
      'rates': rows,
      'nextCursor': next,
    });
  }

  @override
  Future<ExchangeRateSnapshot> set(RateWrite write, {required String idempotencyKey}) async {
    setCalls++;
    lastWrite = write;
    keys.add(idempotencyKey);
    final AppFailure? thrown = setFailure;
    if (thrown != null) throw thrown;
    final DateTime effectiveAt = write.effectiveAt ?? now;
    final String stamp = effectiveAt.toUtc().toIso8601String();
    final Map<String, Object?> snapshot = rateSnapshotBody(
      currency: write.currency,
      rate: write.rate,
      effectiveAt: stamp,
    );
    historyRows.insert(
      0,
      rateHistoryBody(
        id: 'rate-new-$setCalls',
        currency: write.currency,
        rate: write.rate,
        effectiveAt: stamp,
      ),
    );
    if (!effectiveAt.toUtc().isAfter(now.toUtc())) {
      currentRows.removeWhere((row) => row['currency'] == write.currency);
      currentRows.add(snapshot);
      official.put(write.currency, write.rate);
    }
    return ExchangeRateSnapshot.fromJson(snapshot);
  }
}

/// One profit-and-loss report in the contract's shape.
Map<String, Object?> profitLossReportBody({
  String from = '2026-05-01',
  String to = '2026-05-10',
  String baseCurrency = 'SYP',
  String revenue = '1250000.00',
  String returns = '50000.00',
  String costOfGoodsSold = '700000.00',
  String grossProfit = '500000.00',
  String expenses = '120000.00',
  String wages = '80000.00',
  String netProfit = '300000.00',
}) => <String, Object?>{
  'ok': true,
  'from': from,
  'to': to,
  'baseCurrency': baseCurrency,
  'revenue': revenue,
  'returns': returns,
  'costOfGoodsSold': costOfGoodsSold,
  'grossProfit': grossProfit,
  'expenses': expenses,
  'wages': wages,
  'netProfit': netProfit,
};

/// One cash-flow account row in the contract's shape.
Map<String, Object?> cashFlowAccountBody({
  String accountId = 'acc-1',
  String code = 'CASH-SYP',
  String name = 'Main cashbox',
  String type = 'CASH',
  String currency = 'SYP',
  String openingBalance = '1000000.00',
  String inflow = '500000.00',
  String outflow = '200000.00',
  String net = '300000.00',
  String netBase = '300000.00',
  String closingBalance = '1300000.00',
}) => <String, Object?>{
  'accountId': accountId,
  'code': code,
  'name': name,
  'type': type,
  'currency': currency,
  'openingBalance': openingBalance,
  'inflow': inflow,
  'outflow': outflow,
  'net': net,
  'netBase': netBase,
  'closingBalance': closingBalance,
};

/// One currency's cash-flow totals in the contract's shape.
Map<String, Object?> cashFlowCurrencyBody({
  String currency = 'SYP',
  String inflow = '500000.00',
  String outflow = '200000.00',
  String net = '300000.00',
}) => <String, Object?>{'currency': currency, 'inflow': inflow, 'outflow': outflow, 'net': net};

/// One cash-flow report in the contract's shape.
Map<String, Object?> cashFlowReportBody({
  String from = '2026-05-01',
  String to = '2026-05-10',
  String baseCurrency = 'SYP',
  List<Map<String, Object?>>? accounts,
  List<Map<String, Object?>>? currencies,
  String netBase = '675000.00',
}) => <String, Object?>{
  'ok': true,
  'from': from,
  'to': to,
  'baseCurrency': baseCurrency,
  'accounts':
      accounts ??
      <Map<String, Object?>>[
        cashFlowAccountBody(),
        cashFlowAccountBody(
          accountId: 'acc-2',
          code: 'BANK-USD',
          name: 'Bank in USD',
          type: 'BANK',
          currency: 'USD',
          openingBalance: '100.00',
          inflow: '50.00',
          outflow: '20.00',
          net: '30.00',
          netBase: '375000.00',
          closingBalance: '130.00',
        ),
      ],
  'currencies':
      currencies ??
      <Map<String, Object?>>[
        cashFlowCurrencyBody(),
        cashFlowCurrencyBody(currency: 'USD', inflow: '50.00', outflow: '20.00', net: '30.00'),
      ],
  'netBase': netBase,
};

/// One expenses-by-category row in the contract's shape.
Map<String, Object?> categoryExpenseRowBody({
  String code = 'RENT',
  String name = 'Rent',
  String? categoryId = 'cat-1',
  String amountBase = '120000.00',
}) => <String, Object?>{
  'code': code,
  'name': name,
  'categoryId': categoryId,
  'amountBase': amountBase,
};

/// One expenses-by-category report in the contract's shape.
Map<String, Object?> categoryExpenseReportBody({
  String from = '2026-05-01',
  String to = '2026-05-10',
  String baseCurrency = 'SYP',
  List<Map<String, Object?>>? rows,
  String totalBase = '200000.00',
}) => <String, Object?>{
  'ok': true,
  'from': from,
  'to': to,
  'baseCurrency': baseCurrency,
  'rows':
      rows ??
      <Map<String, Object?>>[
        categoryExpenseRowBody(),
        categoryExpenseRowBody(
          code: 'FUEL',
          name: 'Fuel',
          categoryId: 'cat-2',
          amountBase: '80000.00',
        ),
      ],
  'totalBase': totalBase,
};

/// One tank-cost row in the contract's shape.
Map<String, Object?> tankCostRowBody({
  String itemId = 'item-1',
  String goodUnits = '10.000',
  String materialsBase = '400000.00',
  String fuelBase = '100000.00',
  String wagesBase = '50000.00',
  String totalBase = '550000.00',
  String unitCostBase = '55000.000000',
}) => <String, Object?>{
  'itemId': itemId,
  'goodUnits': goodUnits,
  'materialsBase': materialsBase,
  'fuelBase': fuelBase,
  'wagesBase': wagesBase,
  'totalBase': totalBase,
  'unitCostBase': unitCostBase,
};

/// one tank-cost report's totals in the contract's shape.
Map<String, Object?> tankCostTotalsBody({
  String goodUnits = '25.000',
  String materialsBase = '1000000.00',
  String fuelBase = '250000.00',
  String wagesBase = '125000.00',
  String totalBase = '1375000.00',
}) => <String, Object?>{
  'goodUnits': goodUnits,
  'materialsBase': materialsBase,
  'fuelBase': fuelBase,
  'wagesBase': wagesBase,
  'totalBase': totalBase,
};

/// One tank-cost report in the contract's shape.
Map<String, Object?> tankCostReportBody({
  String from = '2026-05-01',
  String to = '2026-05-10',
  String baseCurrency = 'SYP',
  List<Map<String, Object?>>? rows,
  Map<String, Object?>? totals,
}) => <String, Object?>{
  'ok': true,
  'from': from,
  'to': to,
  'baseCurrency': baseCurrency,
  'rows':
      rows ??
      <Map<String, Object?>>[
        tankCostRowBody(),
        tankCostRowBody(
          itemId: 'item-2',
          goodUnits: '15.000',
          materialsBase: '600000.00',
          fuelBase: '150000.00',
          wagesBase: '75000.00',
          totalBase: '825000.00',
          unitCostBase: '55000.000000',
        ),
      ],
  'totals': totals ?? tankCostTotalsBody(),
};

/// A financial reports source over fixed report bodies that records requests.
final class FakeFinancialReports implements FinancialReportsSource {
  FakeFinancialReports({
    Map<String, Object?>? profitLoss,
    Map<String, Object?>? cashFlow,
    Map<String, Object?>? expenses,
    Map<String, Object?>? tankCost,
    this.profitLossFailure,
    this.cashFlowFailure,
    this.expensesFailure,
    this.tankCostFailure,
  }) : profitLossBody = profitLoss ?? profitLossReportBody(),
       cashFlowBody = cashFlow ?? cashFlowReportBody(),
       expensesBody = expenses ?? categoryExpenseReportBody(),
       tankCostBody = tankCost ?? tankCostReportBody();

  Map<String, Object?> profitLossBody;
  Map<String, Object?> cashFlowBody;
  Map<String, Object?> expensesBody;
  Map<String, Object?> tankCostBody;
  AppFailure? profitLossFailure;
  AppFailure? cashFlowFailure;
  AppFailure? expensesFailure;
  AppFailure? tankCostFailure;

  int profitLossCalls = 0;
  int cashFlowCalls = 0;
  int expensesCalls = 0;
  int tankCostCalls = 0;
  final List<({String report, BusinessDate from, BusinessDate to})> requests =
      <({String report, BusinessDate from, BusinessDate to})>[];

  Map<String, Object?> _withPeriod(Map<String, Object?> body, BusinessDate from, BusinessDate to) =>
      <String, Object?>{...body, 'from': from.iso8601, 'to': to.iso8601};

  @override
  Future<ProfitLossReport> profitLoss({
    required BusinessDate from,
    required BusinessDate to,
  }) async {
    profitLossCalls++;
    requests.add((report: 'profit-loss', from: from, to: to));
    final AppFailure? thrown = profitLossFailure;
    if (thrown != null) throw thrown;
    return ProfitLossReport.fromJson(_withPeriod(profitLossBody, from, to));
  }

  @override
  Future<CashFlowReport> cashFlow({required BusinessDate from, required BusinessDate to}) async {
    cashFlowCalls++;
    requests.add((report: 'cash-flow', from: from, to: to));
    final AppFailure? thrown = cashFlowFailure;
    if (thrown != null) throw thrown;
    return CashFlowReport.fromJson(_withPeriod(cashFlowBody, from, to));
  }

  @override
  Future<CategoryExpenseReport> expenses({
    required BusinessDate from,
    required BusinessDate to,
  }) async {
    expensesCalls++;
    requests.add((report: 'expenses', from: from, to: to));
    final AppFailure? thrown = expensesFailure;
    if (thrown != null) throw thrown;
    return CategoryExpenseReport.fromJson(_withPeriod(expensesBody, from, to));
  }

  @override
  Future<TankCostReport> tankCost({required BusinessDate from, required BusinessDate to}) async {
    tankCostCalls++;
    requests.add((report: 'tank-cost', from: from, to: to));
    final AppFailure? thrown = tankCostFailure;
    if (thrown != null) throw thrown;
    return TankCostReport.fromJson(_withPeriod(tankCostBody, from, to));
  }
}

final class _NoopScreenPrivacy implements ScreenPrivacy {
  @override
  Future<void> setSecure(bool secure) async {}
}

/// Mounts the finance routes over a real session, theme, localizations and
/// router, so permissions and pulls behave as in the app.
Future<GoRouter> pumpFinance(
  WidgetTester tester, {
  String location = '/more/finance',
  FakeFinanceAccounts? accounts,
  FakeExpenses? expenses,
  FakeTransfers? transfers,
  FakeRates? rateSource,
  FakeFinancialReports? reports,
  OfficialRates? rates,
  SystemConfig? config,
  List<String> permissions = const <String>['finance:read', 'finance:write'],
  Size size = const Size(900, 1800),
  DateTime? now,
  Locale locale = const Locale('en'),
  List<Override> overrides = const <Override>[],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final AuthModule module = staffAuthModule(session: staffSession(permissions: permissions));
  addTearDown(module.dispose);
  await module.controller.restore();

  final GoRouter router = GoRouter(
    initialLocation: location,
    routes: <RouteBase>[
      GoRoute(
        path: '/more/finance',
        builder: (context, state) => const SensitiveScreen(child: AccountsScreen()),
        routes: <RouteBase>[
          GoRoute(
            path: 'new',
            builder: (context, state) => const SensitiveScreen(child: AccountFormScreen()),
          ),
          GoRoute(
            path: 'expenses',
            builder: (context, state) => const SensitiveScreen(child: ExpensesScreen()),
            routes: <RouteBase>[
              GoRoute(
                path: 'new',
                builder: (context, state) => const SensitiveScreen(child: ExpenseFormScreen()),
              ),
              GoRoute(
                path: ':expenseId',
                builder: (context, state) => SensitiveScreen(
                  child: ExpenseDetailScreen(expenseId: state.pathParameters['expenseId']!),
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'transfers',
            builder: (context, state) => const SensitiveScreen(child: TransfersScreen()),
            routes: <RouteBase>[
              GoRoute(
                path: 'new',
                builder: (context, state) => const SensitiveScreen(child: TransferFormScreen()),
              ),
              GoRoute(
                path: ':transferId',
                builder: (context, state) => SensitiveScreen(
                  child: TransferDetailScreen(
                    transferId: state.pathParameters['transferId']!,
                    deviationWarning: state.extra is String ? state.extra! as String : null,
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'rates',
            builder: (context, state) => const SensitiveScreen(child: RatesScreen()),
            routes: <RouteBase>[
              GoRoute(
                path: 'new',
                builder: (context, state) => const SensitiveScreen(child: RateFormScreen()),
              ),
            ],
          ),
          GoRoute(
            path: 'reports',
            builder: (context, state) => const SensitiveScreen(child: FinancialReportsScreen()),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  final FakeRates source = rateSource ?? FakeRates();
  if (rates != null) source.official.rates = rates;

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        authModuleProvider.overrideWithValue(module),
        accountsRepositoryProvider.overrideWithValue(accounts ?? FakeFinanceAccounts()),
        expensesRepositoryProvider.overrideWithValue(expenses ?? FakeExpenses()),
        transfersRepositoryProvider.overrideWithValue(transfers ?? FakeTransfers()),
        ratesRepositoryProvider.overrideWithValue(source),
        exchangeRatesRepositoryProvider.overrideWithValue(source.official),
        financialReportsRepositoryProvider.overrideWithValue(reports ?? FakeFinancialReports()),
        systemConfigProvider.overrideWith((ref) async => config ?? staffTestConfig()),
        clockProvider.overrideWithValue(FixedClock(now ?? DateTime.utc(2026, 5, 10, 9))),
        screenPrivacyProvider.overrideWithValue(_NoopScreenPrivacy()),
        ...overrides,
      ],
      child: MaterialApp.router(
        theme: BkdTheme.light(brand: BkdBrand.staff),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}
