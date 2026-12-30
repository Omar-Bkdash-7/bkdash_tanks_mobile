import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/item.dart';
import '../domain/item_image.dart';
import '../domain/item_write.dart';
import 'inventory_providers.dart';
import 'items_controller.dart';
import 'reference_controller.dart';
import 'stock_controllers.dart';

/// The item writes of S4.4, each with the caller's idempotency key.
///
/// The service re-reads what the write changed: the item's balance and the list
/// it appears in, so a screen never shows a stale row after a save.
final class ItemWrites {
  ItemWrites(this._ref);

  final Ref _ref;

  Future<Item> create(ItemWrite write, {required String idempotencyKey}) async {
    final Item item = await _ref
        .read(itemsRepositoryProvider)
        .create(write, idempotencyKey: idempotencyKey);
    _after(item.itemId);
    return item;
  }

  Future<Item> update(
    String itemId,
    ItemWrite write, {
    required ItemIdentity baseline,
    required String idempotencyKey,
  }) async {
    final Item updated = await _ref
        .read(itemsRepositoryProvider)
        .update(itemId, write, baseline: baseline, idempotencyKey: idempotencyKey);
    _after(itemId);
    return updated;
  }

  /// Uploads the bytes; the caller attaches the returned key to the item.
  Future<ItemImageUpload> uploadImage(
    Uint8List bytes,
    String contentType, {
    required String idempotencyKey,
  }) => _ref
      .read(itemsRepositoryProvider)
      .uploadImage(bytes, contentType, idempotencyKey: idempotencyKey);

  /// Archives the item: it leaves every picker and stays in the ledger.
  Future<Item> archive(String itemId, {required String idempotencyKey}) async {
    final Item archived = await _ref
        .read(itemsRepositoryProvider)
        .archive(itemId, idempotencyKey: idempotencyKey);
    _after(itemId);
    return archived;
  }

  void _after(String itemId) {
    _ref.invalidate(itemAvailabilityProvider(itemId));
    unawaited(_ref.read(itemsControllerProvider.notifier).refresh());
  }
}

final itemWritesProvider = Provider<ItemWrites>(ItemWrites.new);

/// The category writes of S4.4, each refreshing the shared category list.
final categoryWritesProvider = Provider<CategoryWrites>(CategoryWrites.new);

final class CategoryWrites {
  CategoryWrites(this._ref);

  final Ref _ref;

  Future<ItemCategory> create(CategoryWrite write, {required String idempotencyKey}) async {
    final ItemCategory category = await _ref
        .read(referenceRepositoryProvider)
        .createCategory(write, idempotencyKey: idempotencyKey);
    _ref.invalidate(itemCategoriesProvider);
    return category;
  }

  Future<ItemCategory> update(
    String categoryId,
    CategoryUpdate write, {
    required String idempotencyKey,
  }) async {
    final ItemCategory category = await _ref
        .read(referenceRepositoryProvider)
        .updateCategory(categoryId, write, idempotencyKey: idempotencyKey);
    _ref.invalidate(itemCategoriesProvider);
    return category;
  }

  Future<void> delete(String categoryId, {required String idempotencyKey}) async {
    await _ref
        .read(referenceRepositoryProvider)
        .deleteCategory(categoryId, idempotencyKey: idempotencyKey);
    _ref.invalidate(itemCategoriesProvider);
  }

  /// Uploads the bytes; the caller attaches the returned key to the category.
  Future<ItemImageUpload> uploadImage(
    Uint8List bytes,
    String contentType, {
    required String idempotencyKey,
  }) => _ref
      .read(referenceRepositoryProvider)
      .uploadCategoryImage(bytes, contentType, idempotencyKey: idempotencyKey);
}

/// The unit writes, each refreshing the shared unit list.
final unitWritesProvider = Provider<UnitWrites>(UnitWrites.new);

final class UnitWrites {
  UnitWrites(this._ref);

  final Ref _ref;

  Future<MeasurementUnit> create(UnitWrite write, {required String idempotencyKey}) async {
    final MeasurementUnit unit = await _ref
        .read(referenceRepositoryProvider)
        .createUnit(write, idempotencyKey: idempotencyKey);
    _ref.invalidate(measurementUnitsProvider);
    return unit;
  }

  Future<MeasurementUnit> update(
    String code,
    UnitUpdate write, {
    required String idempotencyKey,
  }) async {
    final MeasurementUnit unit = await _ref
        .read(referenceRepositoryProvider)
        .updateUnit(code, write, idempotencyKey: idempotencyKey);
    _ref.invalidate(measurementUnitsProvider);
    return unit;
  }
}
