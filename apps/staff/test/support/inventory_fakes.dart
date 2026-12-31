import 'dart:typed_data';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_staff/features/inventory/data/adjustments_repository.dart';
import 'package:bkdash_staff/features/inventory/data/items_repository.dart';
import 'package:bkdash_staff/features/inventory/data/reference_repository.dart';
import 'package:bkdash_staff/features/inventory/data/stock_repository.dart';
import 'package:bkdash_staff/features/inventory/data/stocktake_draft_store.dart';
import 'package:bkdash_staff/features/inventory/domain/item.dart';
import 'package:bkdash_staff/features/inventory/domain/item_image.dart';
import 'package:bkdash_staff/features/inventory/domain/item_write.dart';
import 'package:bkdash_staff/features/inventory/domain/stock.dart';
import 'package:bkdash_staff/features/inventory/domain/stock_adjustment.dart';

/// One item row as `GET /v1/items` sends it.
Map<String, Object?> itemRow({
  String id = 'i-1',
  String sku = 'TANK-1000',
  String name = 'Tank 1000 L',
  String type = 'FINISHED_GOOD',
  bool isActive = true,
  String unitCode = 'PCS',
  String? imageKey,
  String? imageUrl,
}) => <String, Object?>{
  'itemId': id,
  'sku': sku,
  'name': name,
  'type': type,
  'unitCode': unitCode,
  'imageKey': imageKey,
  'imageUrl': imageUrl,
  'isActive': isActive,
  'version': 1,
};

/// One balance row, with the three quantities of design/04.
Map<String, Object?> balanceRow({
  String id = 'i-1',
  String sku = 'TANK-1000',
  String name = 'Tank 1000 L',
  String onHand = '10',
  String reserved = '0',
  String available = '10',
  bool lowStock = false,
  String? valueBase = '1500000',
  String? imageKey,
  String? imageUrl,
}) => <String, Object?>{
  'itemId': id,
  'sku': sku,
  'name': name,
  'nameEn': null,
  'type': 'FINISHED_GOOD',
  'unitCode': 'PCS',
  'unitName': 'Piece',
  'imageKey': imageKey,
  'imageUrl': imageUrl,
  'onHand': onHand,
  'reserved': reserved,
  'available': available,
  'minStockLevel': '2',
  'lowStock': lowStock,
  'lastMovementAt': '2026-11-30T09:15:00.000Z',
  'avgCostBase': valueBase == null ? null : '150000',
  'valueBase': valueBase,
};

/// One ledger row; a sale is negative.
Map<String, Object?> movementRow({
  String id = 'm-1',
  String quantity = '-3',
  String type = 'SALE',
  String balanceAfter = '7',
  String? valueBase,
  String? note,
}) => <String, Object?>{
  'movementId': id,
  'itemId': 'i-1',
  'sku': 'TANK-1000',
  'name': 'Tank 1000 L',
  'type': type,
  'quantity': quantity,
  'balanceAfter': balanceAfter,
  'sourceType': 'SALES_INVOICE',
  'sourceId': 's-1',
  'sourceLineId': null,
  'reversalOfId': null,
  'businessDate': '2026-12-01',
  'occurredAt': '2026-12-01T10:00:00.000Z',
  'unitCostBase': valueBase == null ? null : '150000',
  'valueBase': valueBase,
  'note': note,
};

/// One adjustment document with [lineCount] lines.
Map<String, Object?> adjustmentRow({
  String id = 'a-1',
  String docNo = 'ADJ-1',
  String status = 'DRAFT',
  int version = 1,
  int lineCount = 1,
}) => <String, Object?>{
  'adjustmentId': id,
  'docNo': docNo,
  'type': 'STOCKTAKE',
  'status': status,
  'reason': 'monthly count',
  'businessDate': '2026-12-01',
  'version': version,
  'confirmedAt': null,
  'confirmedBy': null,
  'cancelledAt': null,
  'cancelledBy': null,
  'cancelReason': null,
  'lines': <Map<String, Object?>>[
    for (var index = 0; index < lineCount; index++)
      <String, Object?>{
        'lineId': 'l-$index',
        'itemId': 'i-1',
        'lineNo': index + 1,
        'systemQty': '10',
        'countedQty': '8',
        'deltaQty': '-2',
        'unitCostBase': null,
        'note': null,
      },
  ],
};

/// A source that slices fixed rows and records the last query it received.
class FakeItems implements ItemsSource {
  FakeItems({List<Map<String, Object?>>? rows, this.failure})
    : rows = rows ?? <Map<String, Object?>>[itemRow()];

  final List<Map<String, Object?>> rows;
  AppFailure? failure;

  int calls = 0;
  String? lastSearch;
  ItemType? lastType;
  String? lastCategoryId;
  int lastOffset = 0;

  ItemWrite? lastCreate;
  ItemWrite? lastUpdate;
  ItemIdentity? lastBaseline;
  String? archivedId;
  final List<String> keys = <String>[];
  AppFailure? writeFailure;

  Uint8List? lastUploadBytes;
  String? lastUploadContentType;
  ItemImageUpload? lastUpload;
  String? uploadIdempotencyKey;
  AppFailure? uploadFailure;
  int uploadCalls = 0;

  @override
  Future<ItemImageUpload> uploadImage(
    Uint8List bytes,
    String contentType, {
    required String idempotencyKey,
  }) async {
    uploadCalls++;
    lastUploadBytes = bytes;
    lastUploadContentType = contentType;
    uploadIdempotencyKey = idempotencyKey;
    keys.add(idempotencyKey);
    if (uploadFailure != null) throw uploadFailure!;
    lastUpload = const ItemImageUpload(
      imageKey: 'items/test-image.png',
      imageUrl: 'https://media.example/items/test-image.png',
    );
    return lastUpload!;
  }

  @override
  Future<ItemPage> list({
    String? search,
    ItemType? type,
    String? categoryId,
    bool includeArchived = false,
    int limit = 20,
    int offset = 0,
  }) async {
    calls++;
    lastSearch = search;
    lastType = type;
    lastCategoryId = categoryId;
    lastOffset = offset;
    if (failure != null) throw failure!;
    return ItemPage.fromJson(<String, Object?>{
      'items': rows.skip(offset).take(limit).toList(),
      'total': rows.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<Item> create(ItemWrite write, {required String idempotencyKey}) async {
    if (writeFailure != null) throw writeFailure!;
    lastCreate = write;
    keys.add(idempotencyKey);
    return Item.fromJson(
      itemRow(id: 'i-new', sku: write.sku, name: write.name, imageKey: write.imageKey),
    );
  }

  @override
  Future<Item> update(
    String itemId,
    ItemWrite write, {
    required ItemIdentity baseline,
    required String idempotencyKey,
  }) async {
    if (writeFailure != null) throw writeFailure!;
    lastUpdate = write;
    lastBaseline = baseline;
    keys.add(idempotencyKey);
    return Item.fromJson(itemRow(id: itemId, name: write.name, imageKey: write.imageKey));
  }

  @override
  Future<Item> archive(String itemId, {required String idempotencyKey}) async {
    if (writeFailure != null) throw writeFailure!;
    archivedId = itemId;
    keys.add(idempotencyKey);
    return Item.fromJson(itemRow(id: itemId, isActive: false));
  }
}

/// Balances, the ledger and the quick check in one fake.
class FakeStock implements StockSource {
  FakeStock({
    List<Map<String, Object?>>? balances,
    List<Map<String, Object?>>? movements,
    this.costsVisible = true,
    this.failure,
  }) : balancesRows = balances ?? <Map<String, Object?>>[balanceRow()],
       movementRows = movements ?? <Map<String, Object?>>[movementRow()];

  final List<Map<String, Object?>> balancesRows;
  final List<Map<String, Object?>> movementRows;
  bool costsVisible;
  AppFailure? failure;

  String? lastItemId;
  bool lastLowStockOnly = false;
  MovementType? lastMovementType;
  int lastOffset = 0;
  List<AvailabilityRequestLine> lastAvailability = const <AvailabilityRequestLine>[];
  bool allSufficient = true;

  @override
  Future<StockBalancePage> balances({
    bool lowStockOnly = false,
    int limit = 20,
    int offset = 0,
  }) async {
    if (failure != null) throw failure!;
    lastLowStockOnly = lowStockOnly;
    lastOffset = offset;
    final List<Map<String, Object?>> rows = lowStockOnly
        ? <Map<String, Object?>>[
            for (final row in balancesRows)
              if (row['lowStock'] == true) row,
          ]
        : balancesRows;
    return StockBalancePage.fromJson(<String, Object?>{
      'balances': rows.skip(offset).take(limit).toList(),
      'total': rows.length,
      'limit': limit,
      'offset': offset,
      'costsVisible': costsVisible,
    });
  }

  @override
  Future<MovementPage> ledger({
    String? itemId,
    MovementType? type,
    BusinessDate? from,
    BusinessDate? to,
    int limit = 20,
    int offset = 0,
  }) async {
    if (failure != null) throw failure!;
    lastItemId = itemId;
    lastMovementType = type;
    lastOffset = offset;
    return MovementPage.fromJson(<String, Object?>{
      'movements': movementRows.skip(offset).take(limit).toList(),
      'total': movementRows.length,
      'limit': limit,
      'offset': offset,
      'costsVisible': costsVisible,
    });
  }

  @override
  Future<AvailabilityResult> availability(List<AvailabilityRequestLine> lines) async {
    if (failure != null) throw failure!;
    lastAvailability = lines;
    final Map<String, Map<String, Object?>> known = <String, Map<String, Object?>>{
      for (final row in balancesRows) row['itemId']! as String: row,
    };
    for (final line in lines) {
      if (!known.containsKey(line.itemId)) {
        throw const BusinessFailure('unknown_item');
      }
    }
    return AvailabilityResult.fromJson(<String, Object?>{
      'lines': <Map<String, Object?>>[
        for (final line in lines)
          <String, Object?>{
            'itemId': line.itemId,
            'sku': known[line.itemId]!['sku'],
            'onHand': known[line.itemId]!['onHand'],
            'reserved': known[line.itemId]!['reserved'],
            'available': known[line.itemId]!['available'],
            'requested': line.quantity.toApiString(),
            'sufficient':
                line.quantity.value <= Quantity.fromJson(known[line.itemId]!['available']).value,
          },
      ],
      'allSufficient': allSufficient,
    });
  }
}

/// Categories, units and the category writes.
class FakeReference implements ReferenceSource {
  FakeReference({this.categoriesUnreadable = false});

  bool categoriesUnreadable;
  CategoryWrite? lastCategory;
  String? lastUpdateId;
  CategoryUpdate? lastUpdate;
  String? lastDeleteId;
  AppFailure? deleteFailure;
  AppFailure? writeFailure;
  Uint8List? lastUploadBytes;
  String? lastUploadContentType;
  UnitWrite? lastUnit;
  String? lastUnitUpdateCode;
  UnitUpdate? lastUnitUpdate;

  @override
  Future<CategoryPage> categories({bool includeInactive = false, int limit = 100}) async {
    if (categoriesUnreadable) throw const ForbiddenFailure(message: 'no inventory:read');
    return CategoryPage.fromJson(<String, Object?>{
      'categories': <Map<String, Object?>>[
        <String, Object?>{
          'categoryId': 'cat-1',
          'name': 'Tanks',
          'nameEn': 'Tanks',
          'itemType': 'FINISHED_GOOD',
          'sortOrder': 1,
          'isActive': true,
          'sizes': <int>[500, 1000],
        },
        <String, Object?>{
          'categoryId': 'cat-2',
          'name': 'Old',
          'nameEn': null,
          'sortOrder': 2,
          'isActive': false,
        },
        <String, Object?>{
          'categoryId': 'cat-3',
          'name': 'Red material',
          'nameEn': 'Red material',
          'itemType': 'RAW_MATERIAL',
          'sortOrder': 3,
          'isActive': true,
        },
      ],
      'total': 3,
      'limit': limit,
      'offset': 0,
    });
  }

  @override
  Future<ItemCategory> createCategory(CategoryWrite write, {required String idempotencyKey}) async {
    if (writeFailure != null) throw writeFailure!;
    lastCategory = write;
    return ItemCategory.fromJson(<String, Object?>{
      'categoryId': 'cat-3',
      'name': write.name,
      'nameEn': write.nameEn,
      'sortOrder': write.sortOrder,
      'isActive': true,
      'itemType': write.itemType?.wireName,
      'sizes': write.sizes,
      'imageKey': write.imageKey,
    });
  }

  @override
  Future<ItemCategory> updateCategory(
    String categoryId,
    CategoryUpdate write, {
    required String idempotencyKey,
  }) async {
    if (writeFailure != null) throw writeFailure!;
    lastUpdateId = categoryId;
    lastUpdate = write;
    return ItemCategory.fromJson(<String, Object?>{
      'categoryId': categoryId,
      'name': write.name,
      'nameEn': write.nameEn,
      'sortOrder': write.sortOrder,
      'isActive': true,
      'itemType': write.itemType?.wireName,
      'sizes': write.sizes,
      'imageKey': write.imageKey,
    });
  }

  @override
  Future<void> deleteCategory(String categoryId, {required String idempotencyKey}) async {
    if (deleteFailure != null) throw deleteFailure!;
    lastDeleteId = categoryId;
  }

  @override
  Future<ItemImageUpload> uploadCategoryImage(
    Uint8List bytes,
    String contentType, {
    required String idempotencyKey,
  }) async {
    if (writeFailure != null) throw writeFailure!;
    lastUploadBytes = bytes;
    lastUploadContentType = contentType;
    return const ItemImageUpload(
      imageKey: 'categories/test-image.png',
      imageUrl: 'https://media.example/categories/test-image.png',
    );
  }

  @override
  Future<List<MeasurementUnit>> units() async => <MeasurementUnit>[
    const MeasurementUnit(
      code: 'PCS',
      name: 'Piece',
      nameEn: 'Piece',
      kind: UnitKind.count,
      itemTypes: <ItemType>[ItemType.finishedGood, ItemType.tradedGood],
    ),
    const MeasurementUnit(
      code: 'KG',
      name: 'Kilogram',
      nameEn: 'Kilogram',
      kind: UnitKind.weight,
      itemTypes: <ItemType>[ItemType.rawMaterial, ItemType.consumable],
    ),
  ];

  @override
  Future<MeasurementUnit> createUnit(UnitWrite write, {required String idempotencyKey}) async {
    if (writeFailure != null) throw writeFailure!;
    lastUnit = write;
    return MeasurementUnit(
      code: write.code,
      name: write.name,
      nameEn: write.nameEn,
      kind: write.kind,
      itemTypes: write.itemTypes,
    );
  }

  @override
  Future<MeasurementUnit> updateUnit(
    String code,
    UnitUpdate write, {
    required String idempotencyKey,
  }) async {
    if (writeFailure != null) throw writeFailure!;
    lastUnitUpdateCode = code;
    lastUnitUpdate = write;
    return MeasurementUnit(
      code: code,
      name: write.name,
      nameEn: write.nameEn,
      kind: write.kind,
      itemTypes: write.itemTypes,
    );
  }
}

/// Adjustments: list, one document, and the three writes.
class FakeAdjustments implements AdjustmentsSource {
  FakeAdjustments({List<Map<String, Object?>>? rows, this.failure, this.conflict = false})
    : rows = rows ?? <Map<String, Object?>>[adjustmentRow()];

  List<Map<String, Object?>> rows;
  AppFailure? failure;

  /// Answers `version_conflict` to an update, like a lost race.
  bool conflict;

  AdjustmentStatus? lastStatus;
  AdjustmentType? lastType;
  AdjustmentCreate? lastCreate;
  AdjustmentUpdate? lastUpdate;
  String? confirmedId;
  String? cancelledId;
  String? cancelReason;
  final List<String> keys = <String>[];

  @override
  Future<AdjustmentPage> list({
    AdjustmentStatus? status,
    AdjustmentType? type,
    int limit = 20,
    int offset = 0,
  }) async {
    if (failure != null) throw failure!;
    lastStatus = status;
    lastType = type;
    return AdjustmentPage.fromJson(<String, Object?>{
      'adjustments': rows.skip(offset).take(limit).toList(),
      'total': rows.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<StockAdjustment> get(String adjustmentId) async {
    if (failure != null) throw failure!;
    return StockAdjustment.fromJson(rows.first);
  }

  @override
  Future<StockAdjustment> create(AdjustmentCreate draft, {required String idempotencyKey}) async {
    if (failure != null) throw failure!;
    lastCreate = draft;
    keys.add(idempotencyKey);
    rows = <Map<String, Object?>>[adjustmentRow(id: 'a-new', docNo: 'ADJ-NEW')];
    return StockAdjustment.fromJson(rows.first);
  }

  @override
  Future<StockAdjustment> update(
    String adjustmentId,
    AdjustmentUpdate update, {
    required String idempotencyKey,
  }) async {
    if (conflict) {
      throw const ConflictFailure(ConflictReason.versionConflict, message: 'the draft changed');
    }
    if (failure != null) throw failure!;
    lastUpdate = update;
    keys.add(idempotencyKey);
    rows = <Map<String, Object?>>[
      adjustmentRow(id: adjustmentId, version: update.expectedVersion + 1),
    ];
    return StockAdjustment.fromJson(rows.first);
  }

  @override
  Future<StockAdjustment> confirm(String adjustmentId, {required String idempotencyKey}) async {
    if (failure != null) throw failure!;
    confirmedId = adjustmentId;
    keys.add(idempotencyKey);
    rows = <Map<String, Object?>>[adjustmentRow(id: adjustmentId, status: 'CONFIRMED')];
    return StockAdjustment.fromJson(rows.first);
  }

  @override
  Future<StockAdjustment> cancel(
    String adjustmentId, {
    required String reason,
    required String idempotencyKey,
  }) async {
    if (failure != null) throw failure!;
    cancelledId = adjustmentId;
    cancelReason = reason;
    keys.add(idempotencyKey);
    rows = <Map<String, Object?>>[adjustmentRow(id: adjustmentId, status: 'CANCELLED')];
    return StockAdjustment.fromJson(rows.first);
  }
}

/// A draft store that keeps the record in memory, like the device would.
final class MemoryStocktakeDraftStore implements StocktakeDraftStore {
  final Map<String, StocktakeDraftRecord> records = <String, StocktakeDraftRecord>{};

  @override
  Future<StocktakeDraftRecord?> read(String userId) async => records[userId];

  @override
  Future<void> write(String userId, StocktakeDraftRecord record) async {
    records[userId] = record;
  }

  @override
  Future<void> clear(String userId) async {
    records.remove(userId);
  }
}
