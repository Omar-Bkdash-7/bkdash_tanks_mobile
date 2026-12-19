import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/item.dart';
import 'inventory_providers.dart';
import 'paged_list.dart';

/// The items matching a scan or search term, one page for the pickers and
/// the availability check.
typedef ItemSearch = Future<List<Item>> Function(String term, {int limit});

final itemSearchProvider = Provider<ItemSearch>((ref) {
  return (String term, {int limit = 20}) async {
    final ItemPage page = await ref
        .read(itemsRepositoryProvider)
        .list(search: term.trim(), limit: limit);
    return page.items;
  };
});

/// The filters the items list sends.
final class ItemsQuery {
  const ItemsQuery({this.search = '', this.type, this.categoryId});

  final String search;
  final ItemType? type;
  final String? categoryId;

  ItemsQuery copyWith({
    String? search,
    ItemType? type,
    String? categoryId,
    bool clearType = false,
  }) {
    return ItemsQuery(
      search: search ?? this.search,
      type: clearType ? null : type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ItemsQuery &&
      other.search == search &&
      other.type == type &&
      other.categoryId == categoryId;

  @override
  int get hashCode => Object.hash(search, type, categoryId);
}

final itemsControllerProvider = NotifierProvider<ItemsController, PagedState<Item, ItemsQuery>>(
  ItemsController.new,
);

/// The items list of design/04 (S4.1): one search field, type and category
/// chips, and the usual paging rules.
///
/// The search is debounced by the list widget, not here: a controller that also
/// waited would double every pause.
final class ItemsController extends PagedController<Item, ItemsQuery> {
  ItemsController() : super(const ItemsQuery());

  @override
  String get listLabel => 'the items list';

  @override
  Object keyOf(Item item) => item.itemId;

  @override
  Future<PagedPage<Item>> fetchPage({
    required ItemsQuery query,
    required int limit,
    required int offset,
  }) async {
    final ItemPage page = await ref
        .read(itemsRepositoryProvider)
        .list(
          search: query.search,
          type: query.type,
          categoryId: query.categoryId,
          limit: limit,
          offset: offset,
        );
    return PagedPage<Item>(items: page.items, total: page.total);
  }

  /// Applies the type and category a deep link carried.
  ///
  /// The first read is still queued on a fresh controller, so it adopts the
  /// route's filters instead of reading an unfiltered page the user would see
  /// for a moment.
  void applyRouteFilters({ItemType? type, String? categoryId}) {
    final ItemsQuery next = ItemsQuery(
      search: state.query.search,
      type: type,
      categoryId: categoryId,
    );
    if (next == state.query) return;
    unawaited(_apply(next));
  }

  /// The search field, trimmed before it reaches the contract.
  void search(String text) {
    final ItemsQuery next = state.query.copyWith(search: text.trim());
    if (next == state.query) return;
    unawaited(_apply(next));
  }

  /// The chips: `type:<WIRE>` and `category:<id>`, one request.
  void applyFilters(Set<String> ids) {
    ItemType? type;
    String? categoryId;
    for (final id in ids) {
      if (id.startsWith('type:')) {
        type = ItemType.tryParse(id.substring('type:'.length));
      } else if (id.startsWith('category:')) {
        categoryId = id.substring('category:'.length);
      }
    }
    final ItemsQuery next = ItemsQuery(
      search: state.query.search,
      type: type,
      categoryId: categoryId,
    );
    if (next == state.query) return;
    unawaited(_apply(next));
  }

  /// A changed query drops the rows of the old one: a list that does not match
  /// the field is worse than a skeleton.
  Future<void> _apply(ItemsQuery next) async {
    if (bootPending) {
      state = state.copyWith(query: next, loading: true);
      return;
    }
    state = PagedState<Item, ItemsQuery>(query: next, loading: true);
    await refresh();
  }
}
