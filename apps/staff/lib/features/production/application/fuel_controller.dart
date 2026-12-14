import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../inventory/application/paged_list.dart';
import '../data/fuel_repository.dart';
import '../domain/fuel_log.dart';

final fuelRepositoryProvider = Provider<FuelSource>((ref) {
  return FuelRepository(ref.watch(authStackProvider).http.dio);
});

/// The fuel list: one equipment scope and one state at a time.
final class FuelQuery {
  const FuelQuery({this.equipmentId, this.status});

  final String? equipmentId;
  final FuelStatus? status;

  @override
  bool operator ==(Object other) =>
      other is FuelQuery && other.equipmentId == equipmentId && other.status == status;

  @override
  int get hashCode => Object.hash(equipmentId, status);
}

final fuelControllerProvider = NotifierProvider<FuelController, PagedState<FuelLog, FuelQuery>>(
  FuelController.new,
);

/// The fuel list (S6.4) on the app's shared paging engine.
final class FuelController extends PagedController<FuelLog, FuelQuery> {
  FuelController() : super(const FuelQuery());

  @override
  String get listLabel => 'the fuel list';

  @override
  Object keyOf(FuelLog item) => item.usageId;

  @override
  Future<PagedPage<FuelLog>> fetchPage({
    required FuelQuery query,
    required int limit,
    required int offset,
  }) async {
    final FuelPage page = await ref
        .read(fuelRepositoryProvider)
        .list(equipmentId: query.equipmentId, status: query.status, limit: limit, offset: offset);
    return PagedPage<FuelLog>(items: page.logs, total: page.total);
  }

  /// Scopes the list to one piece of equipment (the detail's fuel action).
  void scopeToEquipment(String? equipmentId) {
    if (state.query.equipmentId == equipmentId) return;
    state = PagedState<FuelLog, FuelQuery>(
      query: FuelQuery(equipmentId: equipmentId, status: state.query.status),
      loading: true,
    );
    unawaited(refresh());
  }

  /// A `status:` chip picks the fuel state; `all` clears the filter.
  void applyFilters(Set<String> selected) {
    final String? id = selected.where((value) => value.startsWith('status:')).firstOrNull;
    final FuelQuery next = FuelQuery(
      equipmentId: state.query.equipmentId,
      status: id == null ? null : FuelStatus.parse(id.substring(7)),
    );
    if (next == state.query) return;
    state = PagedState<FuelLog, FuelQuery>(query: next, loading: true);
    unawaited(refresh());
  }
}

/// One fuel record; a write re-reads it.
final fuelProvider = FutureProvider.autoDispose.family<FuelLog, String>((ref, usageId) {
  return ref.watch(fuelRepositoryProvider).get(usageId);
});

/// The fuel writes, each followed by a list and detail refresh.
final class FuelWrites {
  FuelWrites(this._ref);

  final Ref _ref;

  Future<FuelLog> record(FuelWrite write, {required String idempotencyKey}) async {
    final FuelLog log = await _ref
        .read(fuelRepositoryProvider)
        .create(write, idempotencyKey: idempotencyKey);
    _after(log.usageId);
    return log;
  }

  Future<FuelLog> voidUsage(
    String usageId, {
    String? reason,
    required String idempotencyKey,
  }) async {
    final FuelLog log = await _ref
        .read(fuelRepositoryProvider)
        .voidUsage(usageId, reason: reason, idempotencyKey: idempotencyKey);
    _after(usageId);
    return log;
  }

  void _after(String usageId) {
    _ref.invalidate(fuelProvider(usageId));
    unawaited(_ref.read(fuelControllerProvider.notifier).refresh());
  }
}

final fuelWritesProvider = Provider<FuelWrites>(FuelWrites.new);
