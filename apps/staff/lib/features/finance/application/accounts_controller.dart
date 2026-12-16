import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../inventory/application/paged_list.dart';
import '../data/accounts_repository.dart';
import '../domain/account.dart';

final accountsRepositoryProvider = Provider<AccountsSource>((ref) {
  return AccountsRepository(ref.watch(authStackProvider).http.dio);
});

/// The accounts a payment or adjustment form may name; empty when the account
/// cannot read them, because the form then says no account is available
/// instead of blocking.
final accountsProvider = FutureProvider<List<FinanceAccount>>((ref) async {
  try {
    final FinanceAccountPage page = await ref.watch(accountsRepositoryProvider).list(limit: 200);
    return page.accounts;
  } on AppFailure {
    return const <FinanceAccount>[];
  }
});

/// The account list has no filters of its own; the contract still pages it.
final class FinanceAccountsQuery {
  const FinanceAccountsQuery();

  @override
  bool operator ==(Object other) => other is FinanceAccountsQuery;

  @override
  int get hashCode => 0;
}

final financeAccountsControllerProvider =
    NotifierProvider<FinanceAccountsController, PagedState<FinanceAccount, FinanceAccountsQuery>>(
      FinanceAccountsController.new,
    );

/// The accounts and balances list of S8.1 on the shared paging engine.
final class FinanceAccountsController
    extends PagedController<FinanceAccount, FinanceAccountsQuery> {
  FinanceAccountsController() : super(const FinanceAccountsQuery());

  @override
  String get listLabel => 'the finance accounts';

  @override
  Object keyOf(FinanceAccount item) => item.accountId;

  @override
  Future<PagedPage<FinanceAccount>> fetchPage({
    required FinanceAccountsQuery query,
    required int limit,
    required int offset,
  }) async {
    final FinanceAccountPage page = await ref
        .read(accountsRepositoryProvider)
        .list(limit: limit, offset: offset);
    return PagedPage<FinanceAccount>(items: page.accounts, total: page.total);
  }
}

/// The account create, followed by the refreshes it makes stale.
final class FinanceAccountWrites {
  FinanceAccountWrites(this._ref);

  final Ref _ref;

  Future<FinanceAccount> create(
    FinanceAccountCreateWrite write, {
    required String idempotencyKey,
  }) async {
    final FinanceAccount account = await _ref
        .read(accountsRepositoryProvider)
        .create(write, idempotencyKey: idempotencyKey);
    _ref.invalidate(accountsProvider);
    unawaited(_ref.read(financeAccountsControllerProvider.notifier).refresh());
    return account;
  }
}

final financeAccountWritesProvider = Provider<FinanceAccountWrites>(FinanceAccountWrites.new);
