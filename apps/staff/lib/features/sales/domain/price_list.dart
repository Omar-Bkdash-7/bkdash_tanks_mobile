import 'package:bkdash_money/bkdash_money.dart';

/// A price list header (`GET /v1/price-lists`).
final class PriceList {
  const PriceList({
    required this.priceListId,
    required this.code,
    required this.name,
    required this.isDefault,
    required this.isActive,
  });

  factory PriceList.fromJson(Map<String, Object?> json) {
    return PriceList(
      priceListId: _string(json, 'priceListId'),
      code: _string(json, 'code'),
      name: _string(json, 'name'),
      isDefault: _bool(json, 'isDefault'),
      isActive: _bool(json, 'isActive'),
    );
  }

  final String priceListId;
  final String code;
  final String name;
  final bool isDefault;
  final bool isActive;
}

/// One `(item, currency, minQty)` tier.
///
/// [minQty] is a [Quantity] and [unitPrice] a [UnitPrice], so a six-decimal
/// price round-trips as the string the server sent and a tier is ordered by the
/// exact decimal, never by a `double`.
final class PriceListItem {
  const PriceListItem({
    required this.itemId,
    required this.itemSku,
    required this.itemName,
    required this.currency,
    required this.minQty,
    required this.unitPrice,
    required this.updatedAt,
  });

  factory PriceListItem.fromJson(Map<String, Object?> json) {
    final String currency = _string(json, 'currency');
    return PriceListItem(
      itemId: _string(json, 'itemId'),
      itemSku: _string(json, 'itemSku'),
      itemName: _string(json, 'itemName'),
      currency: currency,
      minQty: Quantity.fromJson(json['minQty']),
      unitPrice: UnitPrice.fromJson(json['unitPrice'], currency),
      updatedAt: DateTime.parse(_string(json, 'updatedAt')),
    );
  }

  final String itemId;
  final String itemSku;
  final String itemName;
  final String currency;
  final Quantity minQty;
  final UnitPrice unitPrice;
  final DateTime updatedAt;

  /// The identity of a tier: one price per item, currency and floor.
  String get key => '$itemId|$currency|${minQty.toApiString()}';
}

/// A price list with every tier it holds.
final class PriceListDetail {
  const PriceListDetail({required this.list, required this.items});

  factory PriceListDetail.fromJson(Map<String, Object?> json) {
    final Object? rows = json['items'];
    if (rows is! List<Object?>) {
      throw const FormatException('price list items must be a list');
    }
    return PriceListDetail(
      list: PriceList.fromJson(json),
      items: <PriceListItem>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            PriceListItem.fromJson(row)
          else
            throw const FormatException('a price-list tier must be an object'),
      ],
    );
  }

  final PriceList list;
  final List<PriceListItem> items;

  /// The tiers in the order a person reads them: SKU, currency, then quantity
  /// ascending, so "the highest tier at or below" is a visible rule.
  List<PriceListItem> get orderedItems {
    final sorted = List<PriceListItem>.of(items)
      ..sort((a, b) {
        final int bySku = a.itemSku.compareTo(b.itemSku);
        if (bySku != 0) return bySku;
        final int byCurrency = a.currency.compareTo(b.currency);
        if (byCurrency != 0) return byCurrency;
        return a.minQty.compareTo(b.minQty);
      });
    return List<PriceListItem>.unmodifiable(sorted);
  }

  /// The highest tier at or below [quantity] for one item and currency.
  PriceListItem? priceAt(String itemId, String currency, Quantity quantity) {
    PriceListItem? match;
    for (final tier in items) {
      if (tier.itemId != itemId || tier.currency != currency) continue;
      if (tier.minQty.compareTo(quantity) > 0) continue;
      if (match == null || tier.minQty.compareTo(match.minQty) > 0) match = tier;
    }
    return match;
  }

  /// The tiers of one item, in the order they apply.
  List<PriceListItem> tiersOf(String itemId) {
    final rows = items.where((tier) => tier.itemId == itemId).toList()
      ..sort((a, b) {
        final int byCurrency = a.currency.compareTo(b.currency);
        if (byCurrency != 0) return byCurrency;
        return a.minQty.compareTo(b.minQty);
      });
    return List<PriceListItem>.unmodifiable(rows);
  }
}

/// One page of price lists.
final class PriceListPage {
  const PriceListPage({
    required this.priceLists,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory PriceListPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['priceLists'];
    if (rows is! List<Object?>) {
      throw const FormatException('priceLists must be a list');
    }
    return PriceListPage(
      priceLists: <PriceList>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            PriceList.fromJson(row)
          else
            throw const FormatException('a price list row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<PriceList> priceLists;
  final int total;
  final int limit;
  final int offset;
}

/// The tier input of `POST /price-lists/:id/items`.
final class PriceListItemInput {
  const PriceListItemInput({
    required this.itemId,
    required this.currency,
    required this.minQty,
    required this.unitPrice,
  });

  final String itemId;
  final String currency;
  final Quantity minQty;
  final UnitPrice unitPrice;

  Map<String, Object?> toJson() => <String, Object?>{
    'itemId': itemId,
    'currency': currency,
    'minQty': minQty.toApiString(),
    'unitPrice': unitPrice.toApiString(),
  };
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('priceList.$key must be a non-empty string, got $value');
}

bool _bool(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is bool) return value;
  throw FormatException('priceList.$key must be a boolean, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('priceList.$key must be an integer, got $value');
}
