import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../inventory/application/paged_list.dart';
import '../data/boms_repository.dart';
import '../domain/bom.dart';

final bomsRepositoryProvider = Provider<BomsSource>((ref) {
  return BomsRepository(ref.watch(authStackProvider).http.dio);
});

/// The recipe list reads one finished item and one status at a time.
final class BomsQuery {
  const BomsQuery({this.itemId, this.status});

  final String? itemId;
  final BomStatus? status;

  @override
  bool operator ==(Object other) =>
      other is BomsQuery && other.itemId == itemId && other.status == status;

  @override
  int get hashCode => Object.hash(itemId, status);
}

final bomsControllerProvider = NotifierProvider<BomsController, PagedState<Bom, BomsQuery>>(
  BomsController.new,
);

/// The recipe list (S6.2) on the shared paging engine of the app's lists.
final class BomsController extends PagedController<Bom, BomsQuery> {
  BomsController() : super(const BomsQuery());

  @override
  String get listLabel => 'the recipe list';

  @override
  Object keyOf(Bom item) => item.bomId;

  @override
  Future<PagedPage<Bom>> fetchPage({
    required BomsQuery query,
    required int limit,
    required int offset,
  }) async {
    final BomPage page = await ref
        .read(bomsRepositoryProvider)
        .list(itemId: query.itemId, status: query.status, limit: limit, offset: offset);
    return PagedPage<Bom>(items: page.boms, total: page.total);
  }

  /// The status chips; a recipe id is never a filter the user types.
  void applyStatus(BomStatus? status) {
    final BomsQuery next = BomsQuery(itemId: state.query.itemId, status: status);
    if (next == state.query) return;
    state = PagedState<Bom, BomsQuery>(query: next, loading: true);
    unawaited(refresh());
  }
}

/// One recipe; a write re-reads it.
final bomProvider = FutureProvider.autoDispose.family<Bom, String>((ref, bomId) {
  return ref.watch(bomsRepositoryProvider).get(bomId);
});

/// The active recipes the plan form's picker offers.
typedef ActiveBomSearch = Future<List<Bom>> Function();

final activeBomSearchProvider = Provider<ActiveBomSearch>((ref) {
  final BomsSource source = ref.watch(bomsRepositoryProvider);
  return () async {
    final BomPage page = await source.list(status: BomStatus.active, limit: 50);
    return page.boms;
  };
});

/// The recipe writes, each followed by a list refresh.
final class BomWrites {
  BomWrites(this._ref);

  final Ref _ref;

  Future<Bom> create(BomWrite write, {required String idempotencyKey}) async {
    final Bom bom = await _ref
        .read(bomsRepositoryProvider)
        .create(write, idempotencyKey: idempotencyKey);
    _refreshList();
    return bom;
  }

  Future<Bom> update(String bomId, BomWrite write, {required String idempotencyKey}) async {
    final Bom bom = await _ref
        .read(bomsRepositoryProvider)
        .update(bomId, write, idempotencyKey: idempotencyKey);
    _refreshList();
    _ref.invalidate(bomProvider(bomId));
    return bom;
  }

  Future<Bom> activate(String bomId, {required String idempotencyKey}) async {
    final Bom bom = await _ref
        .read(bomsRepositoryProvider)
        .activate(bomId, idempotencyKey: idempotencyKey);
    _refreshList();
    _ref.invalidate(bomProvider(bomId));
    return bom;
  }

  void _refreshList() => unawaited(_ref.read(bomsControllerProvider.notifier).refresh());
}

final bomWritesProvider = Provider<BomWrites>(BomWrites.new);
