import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/item_write.dart';
import 'inventory_providers.dart';

/// The active categories, read once per session.
///
/// The forms and the filter chips share this one answer, so a category created
/// elsewhere reaches both with one invalidation. An archived category stays out
/// of every picker (S4.4).
final itemCategoriesProvider = FutureProvider<List<ItemCategory>>((ref) async {
  final CategoryPage page = await ref.watch(referenceRepositoryProvider).categories();
  return <ItemCategory>[
    for (final category in page.categories)
      if (category.isActive) category,
  ];
});

/// The measurement units; read-only by contract (design/04).
final measurementUnitsProvider = FutureProvider<List<MeasurementUnit>>((ref) {
  return ref.watch(referenceRepositoryProvider).units();
});

/// The category a filter chip names, or null when it is unknown.
ItemCategory? categoryById(List<ItemCategory> categories, String categoryId) {
  for (final category in categories) {
    if (category.categoryId == categoryId) return category;
  }
  return null;
}
