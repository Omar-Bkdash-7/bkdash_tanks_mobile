import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../inventory/application/inventory_providers.dart';
import '../../inventory/domain/item.dart';

/// Searches inventory items for the production picker sheets.
typedef ProductionItemSearch = Future<List<Item>> Function(String term);

final productionItemSearchProvider = Provider<ProductionItemSearch>((ref) {
  final source = ref.watch(itemsRepositoryProvider);
  return (String term) async {
    final ItemPage page = await source.list(search: term.trim(), limit: 20);
    return page.items;
  };
});
