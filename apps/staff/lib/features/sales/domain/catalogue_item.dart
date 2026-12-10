/// A catalogue row from `GET /v1/items` — the picker's item, never a stock row.
library;

final class CatalogueItem {
  const CatalogueItem({
    required this.itemId,
    required this.sku,
    required this.name,
    required this.unitCode,
    required this.isActive,
    this.nameEn,
  });

  factory CatalogueItem.fromJson(Map<String, Object?> json) {
    final Object? itemId = json['itemId'];
    final Object? sku = json['sku'];
    final Object? name = json['name'];
    final Object? unitCode = json['unitCode'];
    final Object? isActive = json['isActive'];
    if (itemId is! String ||
        sku is! String ||
        name is! String ||
        unitCode is! String ||
        isActive is! bool) {
      throw const FormatException('an item needs itemId, sku, name, unitCode and isActive');
    }
    final Object? nameEn = json['nameEn'];
    if (nameEn != null && nameEn is! String) {
      throw const FormatException('item.nameEn must be a string or null');
    }
    return CatalogueItem(
      itemId: itemId,
      sku: sku,
      name: name,
      nameEn: nameEn as String?,
      unitCode: unitCode,
      isActive: isActive,
    );
  }

  final String itemId;
  final String sku;
  final String name;
  final String? nameEn;
  final String unitCode;
  final bool isActive;

  String get label => nameEn == null || nameEn!.isEmpty ? name : '$name ($nameEn)';
}

final class CataloguePage {
  const CataloguePage({
    required this.items,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory CataloguePage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['items'];
    if (rows is! List<Object?>) {
      throw const FormatException('items must be a list');
    }
    return CataloguePage(
      items: <CatalogueItem>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            CatalogueItem.fromJson(row)
          else
            throw const FormatException('an item row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<CatalogueItem> items;
  final int total;
  final int limit;
  final int offset;
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('catalogue.$key must be an integer, got $value');
}
