import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../inventory/application/paged_list.dart';
import '../data/equipment_repository.dart';
import '../domain/equipment.dart';

final equipmentRepositoryProvider = Provider<EquipmentSource>((ref) {
  return EquipmentRepository(ref.watch(authStackProvider).http.dio);
});

/// The equipment list reads one search term, one type and the retired flag.
final class EquipmentQuery {
  const EquipmentQuery({this.search = '', this.type, this.includeRetired = false});

  final String search;
  final EquipmentType? type;
  final bool includeRetired;

  @override
  bool operator ==(Object other) =>
      other is EquipmentQuery &&
      other.search == search &&
      other.type == type &&
      other.includeRetired == includeRetired;

  @override
  int get hashCode => Object.hash(search, type, includeRetired);
}

final equipmentControllerProvider =
    NotifierProvider<EquipmentController, PagedState<Equipment, EquipmentQuery>>(
      EquipmentController.new,
    );

/// The equipment list (S6.1) on the shared paging engine of the app's lists.
final class EquipmentController extends PagedController<Equipment, EquipmentQuery> {
  EquipmentController() : super(const EquipmentQuery());

  @override
  String get listLabel => 'the equipment list';

  @override
  Object keyOf(Equipment item) => item.equipmentId;

  @override
  Future<PagedPage<Equipment>> fetchPage({
    required EquipmentQuery query,
    required int limit,
    required int offset,
  }) async {
    final EquipmentPage page = await ref
        .read(equipmentRepositoryProvider)
        .list(
          search: query.search,
          type: query.type,
          includeRetired: query.includeRetired,
          limit: limit,
          offset: offset,
        );
    return PagedPage<Equipment>(items: page.equipment, total: page.total);
  }

  /// The search field, trimmed before it reaches the contract; a new term
  /// starts at the first page with the old rows dropped.
  void search(String text) {
    _apply(
      EquipmentQuery(
        search: text.trim(),
        type: state.query.type,
        includeRetired: state.query.includeRetired,
      ),
    );
  }

  /// The filter chips: any `type:` id picks one type, `retired` asks the
  /// server to include retired equipment in the same read.
  void applyFilters(Set<String> selected) {
    final String? typeId = selected.where((id) => id.startsWith('type:')).firstOrNull;
    _apply(
      EquipmentQuery(
        search: state.query.search,
        type: typeId == null ? null : EquipmentType.tryParse(typeId.substring(5)),
        includeRetired: selected.contains('retired'),
      ),
    );
  }

  void _apply(EquipmentQuery next) {
    if (next == state.query) return;
    state = PagedState<Equipment, EquipmentQuery>(query: next, loading: true);
    unawaited(refresh());
  }
}

/// One piece of equipment; a write re-reads it.
final equipmentProvider = FutureProvider.autoDispose.family<Equipment, String>((ref, equipmentId) {
  return ref.watch(equipmentRepositoryProvider).get(equipmentId);
});

/// Searches equipment for the picker sheets.
typedef EquipmentSearch = Future<List<Equipment>> Function(String term);

final equipmentSearchProvider = Provider<EquipmentSearch>((ref) {
  final EquipmentSource source = ref.watch(equipmentRepositoryProvider);
  return (String term) async {
    final EquipmentPage page = await source.list(search: term.trim(), limit: 50);
    return page.equipment;
  };
});

/// The equipment writes, each followed by a list refresh.
final class EquipmentWrites {
  EquipmentWrites(this._ref);

  final Ref _ref;

  Future<Equipment> create(EquipmentWrite write, {required String idempotencyKey}) async {
    final Equipment equipment = await _ref
        .read(equipmentRepositoryProvider)
        .create(write, idempotencyKey: idempotencyKey);
    _refreshList();
    return equipment;
  }

  Future<Equipment> update(
    String equipmentId,
    EquipmentWrite write, {
    required String idempotencyKey,
  }) async {
    final Equipment equipment = await _ref
        .read(equipmentRepositoryProvider)
        .update(equipmentId, write, idempotencyKey: idempotencyKey);
    _refreshList();
    _ref.invalidate(equipmentProvider(equipmentId));
    return equipment;
  }

  void _refreshList() => unawaited(_ref.read(equipmentControllerProvider.notifier).refresh());
}

final equipmentWritesProvider = Provider<EquipmentWrites>(EquipmentWrites.new);
