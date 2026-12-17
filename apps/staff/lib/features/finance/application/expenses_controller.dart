import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../inventory/application/paged_list.dart';
import '../data/expenses_repository.dart';
import '../domain/expense.dart';
import 'accounts_controller.dart';

final expensesRepositoryProvider = Provider<ExpensesSource>((ref) {
  return ExpensesRepository(ref.watch(authStackProvider).http.dio);
});

/// Every expense category, including inactive ones so a recorded expense still
/// shows the name of a category that was later retired.
///
/// Forms filter [ExpenseCategory.isActive] themselves; the contract's
/// `isActive` query would hide the names history needs. A failure becomes an
/// empty lookup, mirroring the account lookup: the form then says no category
/// is available instead of blocking on an error screen.
final expenseCategoriesProvider = FutureProvider<List<ExpenseCategory>>((ref) async {
  try {
    final ExpenseCategoryPage page = await ref
        .watch(expensesRepositoryProvider)
        .categories(limit: 200);
    final List<ExpenseCategory> sorted = <ExpenseCategory>[...page.categories]
      ..sort((a, b) {
        final int order = a.sortOrder.compareTo(b.sortOrder);
        return order != 0 ? order : a.name.compareTo(b.name);
      });
    return List<ExpenseCategory>.unmodifiable(sorted);
  } on AppFailure {
    return const <ExpenseCategory>[];
  }
});

/// The contract's filters on `GET /v1/expenses`.
final class ExpensesQuery {
  const ExpensesQuery({this.categoryId, this.accountId, this.status, this.from, this.to});

  final String? categoryId;
  final String? accountId;
  final ExpenseStatus? status;
  final BusinessDate? from;
  final BusinessDate? to;

  @override
  bool operator ==(Object other) =>
      other is ExpensesQuery &&
      other.categoryId == categoryId &&
      other.accountId == accountId &&
      other.status == status &&
      other.from == from &&
      other.to == to;

  @override
  int get hashCode => Object.hash(categoryId, accountId, status, from, to);
}

final expensesControllerProvider =
    NotifierProvider<ExpensesController, PagedState<Expense, ExpensesQuery>>(
      ExpensesController.new,
    );

/// The expense list of S8.2 on the shared paging engine, newest first.
final class ExpensesController extends PagedController<Expense, ExpensesQuery> {
  ExpensesController() : super(const ExpensesQuery());

  @override
  String get listLabel => 'the expenses';

  @override
  Object keyOf(Expense item) => item.expenseId;

  @override
  Future<PagedPage<Expense>> fetchPage({
    required ExpensesQuery query,
    required int limit,
    required int offset,
  }) async {
    final ExpensePage page = await ref
        .read(expensesRepositoryProvider)
        .list(
          categoryId: query.categoryId,
          accountId: query.accountId,
          status: query.status,
          from: query.from,
          to: query.to,
          limit: limit,
          offset: offset,
        );
    return PagedPage<Expense>(items: page.expenses, total: page.total);
  }

  void setCategory(String? categoryId) {
    final ExpensesQuery current = state.query;
    _apply(
      ExpensesQuery(
        categoryId: categoryId,
        accountId: current.accountId,
        status: current.status,
        from: current.from,
        to: current.to,
      ),
    );
  }

  void setAccount(String? accountId) {
    final ExpensesQuery current = state.query;
    _apply(
      ExpensesQuery(
        categoryId: current.categoryId,
        accountId: accountId,
        status: current.status,
        from: current.from,
        to: current.to,
      ),
    );
  }

  void setStatus(ExpenseStatus? status) {
    final ExpensesQuery current = state.query;
    _apply(
      ExpensesQuery(
        categoryId: current.categoryId,
        accountId: current.accountId,
        status: status,
        from: current.from,
        to: current.to,
      ),
    );
  }

  void setPeriod(BusinessDate? from, BusinessDate? to) {
    final ExpensesQuery current = state.query;
    _apply(
      ExpensesQuery(
        categoryId: current.categoryId,
        accountId: current.accountId,
        status: current.status,
        from: from,
        to: to,
      ),
    );
  }

  void clearFilters() {
    _apply(const ExpensesQuery());
  }

  void _apply(ExpensesQuery next) {
    if (next == state.query) return;
    state = PagedState<Expense, ExpensesQuery>(query: next, loading: true);
    unawaited(refresh());
  }
}

/// One expense detail; a fresh read is the server's current record.
final expenseProvider = FutureProvider.autoDispose.family<Expense, String>((ref, expenseId) {
  return ref.watch(expensesRepositoryProvider).get(expenseId);
});

/// The expense create, followed by the refreshes it makes stale.
///
/// A confirmed expense writes a negative ledger entry on its account, so the
/// account lookup and account list are refreshed alongside the expense list.
final class ExpenseWrites {
  ExpenseWrites(this._ref);

  final Ref _ref;

  Future<Expense> create(ExpenseCreateWrite write, {required String idempotencyKey}) async {
    final Expense expense = await _ref
        .read(expensesRepositoryProvider)
        .create(write, idempotencyKey: idempotencyKey);
    _ref.invalidate(accountsProvider);
    unawaited(_ref.read(financeAccountsControllerProvider.notifier).refresh());
    unawaited(_ref.read(expensesControllerProvider.notifier).refresh());
    return expense;
  }
}

final expenseWritesProvider = Provider<ExpenseWrites>(ExpenseWrites.new);
