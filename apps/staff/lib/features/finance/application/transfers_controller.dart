import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../inventory/application/paged_list.dart';
import '../data/transfers_repository.dart';
import '../domain/transfer.dart';
import 'accounts_controller.dart';

final transfersRepositoryProvider = Provider<TransfersSource>((ref) {
  return TransfersRepository(ref.watch(authStackProvider).http.dio);
});

/// The contract's filters on `GET /v1/transfers`.
final class TransfersQuery {
  const TransfersQuery({this.fromAccountId, this.toAccountId, this.status, this.from, this.to});

  final String? fromAccountId;
  final String? toAccountId;
  final TransferStatus? status;
  final BusinessDate? from;
  final BusinessDate? to;

  @override
  bool operator ==(Object other) =>
      other is TransfersQuery &&
      other.fromAccountId == fromAccountId &&
      other.toAccountId == toAccountId &&
      other.status == status &&
      other.from == from &&
      other.to == to;

  @override
  int get hashCode => Object.hash(fromAccountId, toAccountId, status, from, to);
}

final transfersControllerProvider =
    NotifierProvider<TransfersController, PagedState<AccountTransfer, TransfersQuery>>(
      TransfersController.new,
    );

/// The transfer list of S8.3 on the shared paging engine, newest first.
final class TransfersController extends PagedController<AccountTransfer, TransfersQuery> {
  TransfersController() : super(const TransfersQuery());

  @override
  String get listLabel => 'the transfers';

  @override
  Object keyOf(AccountTransfer item) => item.transferId;

  @override
  Future<PagedPage<AccountTransfer>> fetchPage({
    required TransfersQuery query,
    required int limit,
    required int offset,
  }) async {
    final TransferPage page = await ref
        .read(transfersRepositoryProvider)
        .list(
          fromAccountId: query.fromAccountId,
          toAccountId: query.toAccountId,
          status: query.status,
          from: query.from,
          to: query.to,
          limit: limit,
          offset: offset,
        );
    return PagedPage<AccountTransfer>(items: page.transfers, total: page.total);
  }

  void setFromAccount(String? accountId) {
    final TransfersQuery current = state.query;
    _apply(
      TransfersQuery(
        fromAccountId: accountId,
        toAccountId: current.toAccountId,
        status: current.status,
        from: current.from,
        to: current.to,
      ),
    );
  }

  void setToAccount(String? accountId) {
    final TransfersQuery current = state.query;
    _apply(
      TransfersQuery(
        fromAccountId: current.fromAccountId,
        toAccountId: accountId,
        status: current.status,
        from: current.from,
        to: current.to,
      ),
    );
  }

  void setStatus(TransferStatus? status) {
    final TransfersQuery current = state.query;
    _apply(
      TransfersQuery(
        fromAccountId: current.fromAccountId,
        toAccountId: current.toAccountId,
        status: status,
        from: current.from,
        to: current.to,
      ),
    );
  }

  void setPeriod(BusinessDate? from, BusinessDate? to) {
    final TransfersQuery current = state.query;
    _apply(
      TransfersQuery(
        fromAccountId: current.fromAccountId,
        toAccountId: current.toAccountId,
        status: current.status,
        from: from,
        to: to,
      ),
    );
  }

  void clearFilters() {
    _apply(const TransfersQuery());
  }

  void _apply(TransfersQuery next) {
    if (next == state.query) return;
    state = PagedState<AccountTransfer, TransfersQuery>(query: next, loading: true);
    unawaited(refresh());
  }
}

/// One transfer detail; a fresh read is the server's current record.
final transferProvider = FutureProvider.autoDispose.family<AccountTransfer, String>((
  ref,
  transferId,
) {
  return ref.watch(transfersRepositoryProvider).get(transferId);
});

/// The transfer create, followed by the refreshes it makes stale.
///
/// A transfer moves both account balances, so the account lookup and account
/// list are refreshed alongside the transfer list.
final class TransferWrites {
  TransferWrites(this._ref);

  final Ref _ref;

  Future<TransferResult> create(TransferCreateWrite write, {required String idempotencyKey}) async {
    final TransferResult result = await _ref
        .read(transfersRepositoryProvider)
        .create(write, idempotencyKey: idempotencyKey);
    _ref.invalidate(accountsProvider);
    unawaited(_ref.read(financeAccountsControllerProvider.notifier).refresh());
    unawaited(_ref.read(transfersControllerProvider.notifier).refresh());
    return result;
  }
}

final transferWritesProvider = Provider<TransferWrites>(TransferWrites.new);
