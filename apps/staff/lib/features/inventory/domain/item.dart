/// The four item kinds of `GET /v1/items` (design/04).
enum ItemType {
  rawMaterial('RAW_MATERIAL'),
  consumable('CONSUMABLE'),
  finishedGood('FINISHED_GOOD'),
  tradedGood('TRADED_GOOD');

  const ItemType(this.wireName);

  /// The contract's spelling, sent in `type` and read from every row.
  final String wireName;

  static ItemType parse(String wire) {
    for (final type in ItemType.values) {
      if (type.wireName == wire) return type;
    }
    throw FormatException('unknown item type "$wire"');
  }

  static ItemType? tryParse(String? wire) {
    if (wire == null || wire.isEmpty) return null;
    for (final type in ItemType.values) {
      if (type.wireName == wire) return type;
    }
    return null;
  }
}

/// One row of `GET /v1/items`.
///
/// The list route is the only way to read an item: the contract has no
/// `GET /v1/items/:id`. A row therefore carries what the list sends (identity,
/// kind, unit and version) and leaves the write-only fields — barcode, group,
/// category, description — null. The edit form starts those empty and the
/// `PATCH` omits them, so an edit never clears a field it could not read.
final class Item {
  const Item({
    required this.itemId,
    required this.sku,
    required this.name,
    required this.type,
    required this.unitCode,
    required this.isActive,
    required this.version,
    this.nameEn,
    this.unitName,
    this.barcode,
    this.groupCode,
    this.categoryId,
    this.minStockLevel,
    this.allowNegative,
    this.imageKey,
    this.imageUrl,
  });

  factory Item.fromJson(Map<String, Object?> json) {
    return Item(
      itemId: _string(json, 'itemId'),
      sku: _string(json, 'sku'),
      name: _string(json, 'name'),
      type: ItemType.parse(_string(json, 'type')),
      unitCode: _string(json, 'unitCode'),
      isActive: _bool(json, 'isActive'),
      version: _int(json, 'version'),
      nameEn: _optionalString(json, 'nameEn'),
      unitName: _optionalString(json, 'unitName'),
      barcode: _optionalString(json, 'barcode'),
      groupCode: _optionalString(json, 'groupCode'),
      categoryId: _optionalString(json, 'categoryId'),
      minStockLevel: _optionalString(json, 'minStockLevel'),
      allowNegative: json['allowNegative'] is bool ? json['allowNegative'] as bool : null,
      imageKey: _optionalString(json, 'imageKey'),
      imageUrl: _optionalString(json, 'imageUrl'),
    );
  }

  final String itemId;
  final String sku;
  final String name;
  final ItemType type;
  final String unitCode;
  final bool isActive;
  final int version;

  /// The Latin name, when the item has one.
  final String? nameEn;

  /// The unit's display name; the list row omits it.
  final String? unitName;

  final String? barcode;
  final String? groupCode;
  final String? categoryId;
  final String? minStockLevel;
  final bool? allowNegative;

  /// Object-store key of the item's picture, when it has one.
  final String? imageKey;

  /// Short-lived signed link to the picture, or null when there is none.
  final String? imageUrl;

  /// `Name (Name EN)` for the pickers, like the sales catalogue.
  String get label => nameEn == null || nameEn!.isEmpty ? name : '$name ($nameEn)';
}

/// One page of the catalogue.
final class ItemPage {
  const ItemPage({
    required this.items,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory ItemPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['items'];
    if (rows is! List<Object?>) {
      throw const FormatException('items must be a list');
    }
    return ItemPage(
      items: <Item>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            Item.fromJson(row)
          else
            throw const FormatException('an item row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<Item> items;
  final int total;
  final int limit;
  final int offset;
}

String _string(Map<String, Object?> json, String key) {
  final Object? value = json[key];
  if (value is String) return value;
  throw FormatException('item.$key must be a string, got $value');
}

String? _optionalString(Map<String, Object?> json, String key) {
  final Object? value = json[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('item.$key must be a string or null, got $value');
}

bool _bool(Map<String, Object?> json, String key) {
  final Object? value = json[key];
  if (value is bool) return value;
  throw FormatException('item.$key must be a boolean, got $value');
}

int _int(Map<String, Object?> json, String key) {
  final Object? value = json[key];
  if (value is int) return value;
  throw FormatException('item.$key must be an integer, got $value');
}
