import 'item.dart';
import 'stock.dart';

/// The shape of a tank (`tank_specs.shape`).
enum TankShape {
  verticalCylinder('VERTICAL_CYLINDER'),
  horizontalCylinder('HORIZONTAL_CYLINDER'),
  rectangular('RECTANGULAR'),
  conical('CONICAL'),
  other('OTHER');

  const TankShape(this.wireName);

  /// The contract's spelling, sent in `tankSpec.shape`.
  final String wireName;
}

/// The tank specification a `FINISHED_GOOD` carries (`tankSpec`).
///
/// The gateway requires [capacityLiters], [shape] and [color] on every
/// finished-good create; the remaining dimensions are optional and omitted
/// when null.
final class TankSpecWrite {
  const TankSpecWrite({
    required this.capacityLiters,
    required this.shape,
    required this.color,
    this.layers,
    this.heightMm,
    this.diameterMm,
    this.lengthMm,
    this.widthMm,
    this.weightKg,
    this.warrantyMonths,
  });

  final int capacityLiters;
  final TankShape shape;
  final String color;
  final int? layers;
  final int? heightMm;
  final int? diameterMm;
  final int? lengthMm;
  final int? widthMm;
  final String? weightKg;
  final int? warrantyMonths;

  Map<String, Object?> toJson() => <String, Object?>{
    'capacityLiters': capacityLiters,
    'shape': shape.wireName,
    'color': color,
    if (layers != null) 'layers': layers,
    if (heightMm != null) 'heightMm': heightMm,
    if (diameterMm != null) 'diameterMm': diameterMm,
    if (lengthMm != null) 'lengthMm': lengthMm,
    if (widthMm != null) 'widthMm': widthMm,
    if (weightKg != null) 'weightKg': weightKg,
    if (warrantyMonths != null) 'warrantyMonths': warrantyMonths,
  };
}

/// The writable shape of an item (`POST /v1/items` and `PATCH /v1/items/:id`).
///
/// One value object serves both routes, and [toJson] decides what travels:
///
/// * a create sends every set field and omits the rest, because the service
///   applies its own defaults;
/// * an edit sends only the fields the clerk filled, so a field the app could
///   not read (the contract has no `GET /v1/items/:id`) is never cleared by a
///   `PATCH` that did not mean to touch it.
///
/// The item's kind and unit are sent on an edit only when they differ from
/// [baseline], so an untouched form is not a write at all.
final class ItemWrite {
  const ItemWrite({
    required this.sku,
    required this.type,
    required this.name,
    required this.unitCode,
    this.barcode,
    this.nameEn,
    this.description,
    this.categoryId,
    this.groupCode,
    this.minStockLevel,
    this.tankSpec,
    this.imageKey,
  });

  final String sku;
  final ItemType type;
  final String name;
  final String unitCode;
  final String? barcode;
  final String? nameEn;
  final String? description;
  final String? categoryId;
  final String? groupCode;

  /// A decimal string at up to three places, or null for "no level".
  final String? minStockLevel;

  /// Required by the contract when [type] is [ItemType.finishedGood] and
  /// forbidden for every other kind.
  final TankSpecWrite? tankSpec;

  /// The stored image key: set to attach, null on an edit to clear it.
  final String? imageKey;

  /// The create body: every set field, nothing empty.
  Map<String, Object?> toCreateJson() => <String, Object?>{
    'sku': sku,
    'type': type.wireName,
    'name': name,
    'unitCode': unitCode,
    'barcode': ?_value(barcode),
    'nameEn': ?_value(nameEn),
    'description': ?_value(description),
    'categoryId': ?_value(categoryId),
    'groupCode': ?_value(groupCode),
    'minStockLevel': ?_value(minStockLevel),
    'tankSpec': ?tankSpec?.toJson(),
    'imageKey': ?_value(imageKey),
  };

  /// The edit body: the same fields, minus the ones [baseline] already holds.
  ///
  /// A field the clerk emptied cannot be cleared through this route, because
  /// the app cannot tell "empty" from "not read"; the form says so where it
  /// matters instead of sending a null the server would act on.
  Map<String, Object?> toPatchJson(ItemIdentity baseline) => <String, Object?>{
    if (sku != baseline.sku) 'sku': sku,
    if (type != baseline.type) 'type': type.wireName,
    if (name != baseline.name) 'name': name,
    if (unitCode != baseline.unitCode) 'unitCode': unitCode,
    if (_value(barcode) != null) 'barcode': _value(barcode),
    if (_value(nameEn) != null) 'nameEn': _value(nameEn),
    if (_value(description) != null) 'description': _value(description),
    if (_value(categoryId) != null) 'categoryId': _value(categoryId),
    if (_value(groupCode) != null) 'groupCode': _value(groupCode),
    if (_value(minStockLevel) != null) 'minStockLevel': _value(minStockLevel),
    if (tankSpec != null) 'tankSpec': tankSpec!.toJson(),
    if (_value(imageKey) != baseline.imageKey) 'imageKey': _value(imageKey),
  };

  static String? _value(String? raw) {
    final String trimmed = raw?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}

/// The identity an edit compares against: what the form opened with.
///
/// The contract has no `GET /v1/items/:id`, so the edit reads its starting
/// values from the item's balance row. Comparing against this value keeps an
/// untouched form from sending a `PATCH` at all.
final class ItemIdentity {
  const ItemIdentity({
    required this.sku,
    required this.type,
    required this.name,
    required this.unitCode,
    this.imageKey,
  });

  factory ItemIdentity.of(Item item) => ItemIdentity(
    sku: item.sku,
    type: item.type,
    name: item.name,
    unitCode: item.unitCode,
    imageKey: item.imageKey,
  );

  factory ItemIdentity.ofBalance(StockBalance balance) => ItemIdentity(
    sku: balance.sku,
    type: balance.type,
    name: balance.name,
    unitCode: balance.unitCode,
    imageKey: balance.imageKey,
  );

  final String sku;
  final ItemType type;
  final String name;
  final String unitCode;

  /// The image the item had when the form opened, so a PATCH sends only a
  /// replaced or cleared image.
  final String? imageKey;
}

/// A category of `GET /v1/categories`.
///
/// A category carries the tank capacities (liters, ascending) the finished-good
/// form offers and an optional picture.
final class ItemCategory {
  const ItemCategory({
    required this.categoryId,
    required this.name,
    required this.sortOrder,
    required this.isActive,
    this.nameEn,
    this.sizes = const <int>[],
    this.imageKey,
    this.imageUrl,
  });

  factory ItemCategory.fromJson(Map<String, Object?> json) {
    final Object? categoryId = json['categoryId'];
    final Object? name = json['name'];
    final Object? nameEn = json['nameEn'];
    final Object? sortOrder = json['sortOrder'];
    final Object? isActive = json['isActive'];
    final Object? sizes = json['sizes'];
    final Object? imageKey = json['imageKey'];
    final Object? imageUrl = json['imageUrl'];
    if (categoryId is! String ||
        name is! String ||
        sortOrder is! int ||
        isActive is! bool ||
        (nameEn != null && nameEn is! String) ||
        (imageKey != null && imageKey is! String) ||
        (imageUrl != null && imageUrl is! String)) {
      throw const FormatException('a category needs categoryId, name, sortOrder and isActive');
    }
    List<int> parsedSizes = const <int>[];
    if (sizes != null) {
      if (sizes is! List<Object?> || sizes.any((size) => size is! int)) {
        throw const FormatException('a category needs categoryId, name, sortOrder and isActive');
      }
      parsedSizes = List<int>.unmodifiable(sizes.cast<int>());
    }
    return ItemCategory(
      categoryId: categoryId,
      name: name,
      nameEn: nameEn as String?,
      sortOrder: sortOrder,
      isActive: isActive,
      sizes: parsedSizes,
      imageKey: imageKey as String?,
      imageUrl: imageUrl as String?,
    );
  }

  final String categoryId;
  final String name;
  final String? nameEn;
  final int sortOrder;
  final bool isActive;

  /// Tank capacities in liters, ascending and unique.
  final List<int> sizes;
  final String? imageKey;
  final String? imageUrl;

  String get label => nameEn == null || nameEn!.isEmpty ? name : '$name ($nameEn)';
}

/// One page of categories.
final class CategoryPage {
  const CategoryPage({required this.categories, required this.total});

  factory CategoryPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['categories'];
    if (rows is! List<Object?>) {
      throw const FormatException('categories must be a list');
    }
    return CategoryPage(
      categories: <ItemCategory>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            ItemCategory.fromJson(row)
          else
            throw const FormatException('a category row must be an object'),
      ],
      total: json['total'] is int ? json['total']! as int : 0,
    );
  }

  final List<ItemCategory> categories;
  final int total;
}

/// The create body of a category.
final class CategoryWrite {
  const CategoryWrite({
    required this.name,
    this.nameEn,
    this.sortOrder = 0,
    this.sizes = const <int>[],
    this.imageKey,
  });

  final String name;
  final String? nameEn;
  final int sortOrder;
  final List<int> sizes;
  final String? imageKey;

  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    if (nameEn != null && nameEn!.trim().isNotEmpty) 'nameEn': nameEn!.trim(),
    'sortOrder': sortOrder,
    if (sizes.isNotEmpty) 'sizes': sizes,
    if (imageKey != null) 'imageKey': imageKey,
  };
}

/// The edit body of `PATCH /v1/categories/:id`.
///
/// Every editable field travels, so clearing the English name or the picture
/// arrives as an explicit null.
final class CategoryUpdate {
  const CategoryUpdate({
    required this.name,
    required this.sortOrder,
    this.nameEn,
    this.sizes = const <int>[],
    this.imageKey,
  });

  final String name;
  final String? nameEn;
  final int sortOrder;
  final List<int> sizes;
  final String? imageKey;

  Map<String, Object?> toJson() {
    final String? english = nameEn?.trim();
    return <String, Object?>{
      'name': name.trim(),
      'nameEn': english == null || english.isEmpty ? null : english,
      'sortOrder': sortOrder,
      'sizes': sizes,
      'imageKey': imageKey,
    };
  }
}

/// One unit of `GET /v1/units`. Units are read-only (design/04).
final class MeasurementUnit {
  const MeasurementUnit({required this.code, required this.name, this.nameEn});

  factory MeasurementUnit.fromJson(Map<String, Object?> json) {
    final Object? code = json['code'];
    final Object? name = json['name'];
    final Object? nameEn = json['nameEn'];
    if (code is! String || name is! String || (nameEn != null && nameEn is! String)) {
      throw const FormatException('a unit needs code and name');
    }
    return MeasurementUnit(code: code, name: name, nameEn: nameEn as String?);
  }

  final String code;
  final String name;
  final String? nameEn;

  String get label =>
      nameEn == null || nameEn!.isEmpty ? '$name ($code)' : '$name / $nameEn ($code)';
}
