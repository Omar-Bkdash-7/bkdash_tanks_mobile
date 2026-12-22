import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';

import 'item.dart';

/// One row of `GET /v1/stock/balances`: what is on hand, held and free.
///
/// The row is also the item detail's source: it is the only route that carries
/// an item's three quantities together with its identity.
final class StockBalance {
  const StockBalance({
    required this.itemId,
    required this.sku,
    required this.name,
    required this.type,
    required this.unitCode,
    required this.unitName,
    required this.onHand,
    required this.reserved,
    required this.available,
    required this.lowStock,
    this.nameEn,
    this.minStockLevel,
    this.lastMovementAt,
    this.avgCostBase,
    this.valueBase,
    this.imageKey,
    this.imageUrl,
  });

  factory StockBalance.fromJson(Map<String, Object?> json) {
    return StockBalance(
      itemId: _string(json, 'itemId'),
      sku: _string(json, 'sku'),
      name: _string(json, 'name'),
      type: ItemType.parse(_string(json, 'type')),
      unitCode: _string(json, 'unitCode'),
      unitName: _string(json, 'unitName'),
      onHand: Quantity.fromJson(json['onHand']),
      reserved: Quantity.fromJson(json['reserved']),
      available: Quantity.fromJson(json['available']),
      lowStock: _bool(json, 'lowStock'),
      nameEn: _optionalString(json, 'nameEn'),
      minStockLevel: _optionalString(json, 'minStockLevel'),
      lastMovementAt: json['lastMovementAt'] == null
          ? null
          : DateTime.tryParse('${json['lastMovementAt']}'),
      avgCostBase: _optionalString(json, 'avgCostBase'),
      valueBase: _optionalString(json, 'valueBase'),
      imageKey: _optionalString(json, 'imageKey'),
      imageUrl: _optionalString(json, 'imageUrl'),
    );
  }

  final String itemId;
  final String sku;
  final String name;
  final ItemType type;
  final String unitCode;
  final String unitName;
  final Quantity onHand;
  final Quantity reserved;
  final Quantity available;
  final bool lowStock;
  final String? nameEn;
  final String? minStockLevel;
  final DateTime? lastMovementAt;

  /// Base-currency cost of one unit; null when the answer hid costs.
  final String? avgCostBase;

  /// Base-currency value of [onHand]; null when the answer hid costs.
  final String? valueBase;

  /// Object-store key of the item's picture, when it has one.
  final String? imageKey;

  /// Short-lived signed link to the picture, or null when there is none.
  final String? imageUrl;

  String get label => nameEn == null || nameEn!.isEmpty ? name : '$name ($nameEn)';
}

/// One page of balances; [costsVisible] says whether cost fields are real.
final class StockBalancePage {
  const StockBalancePage({
    required this.balances,
    required this.total,
    required this.limit,
    required this.offset,
    required this.costsVisible,
  });

  factory StockBalancePage.fromJson(Map<String, Object?> json) {
    return StockBalancePage(
      balances: _rows(json, 'balances', StockBalance.fromJson),
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
      costsVisible: _bool(json, 'costsVisible'),
    );
  }

  final List<StockBalance> balances;
  final int total;
  final int limit;
  final int offset;
  final bool costsVisible;

  /// The row of one item in a single-item query, if the server returned it.
  StockBalance? single(String itemId) {
    for (final balance in balances) {
      if (balance.itemId == itemId) return balance;
    }
    return null;
  }
}

/// Why stock moved (`GET /v1/stock/ledger`).
enum MovementType {
  opening('OPENING'),
  purchase('PURCHASE'),
  productionConsume('PRODUCTION_CONSUME'),
  productionOutput('PRODUCTION_OUTPUT'),
  fuelConsumption('FUEL_CONSUMPTION'),
  sale('SALE'),
  saleReturn('SALE_RETURN'),
  adjustment('ADJUSTMENT');

  const MovementType(this.wireName);

  final String wireName;

  static MovementType parse(String wire) {
    for (final type in MovementType.values) {
      if (type.wireName == wire) return type;
    }
    throw FormatException('unknown movement type "$wire"');
  }

  static MovementType? tryParse(String? wire) {
    if (wire == null || wire.isEmpty) return null;
    for (final type in MovementType.values) {
      if (type.wireName == wire) return type;
    }
    return null;
  }
}

/// The document a movement came from.
enum MovementSource {
  purchaseInvoice('PURCHASE_INVOICE'),
  productionRun('PRODUCTION_RUN'),
  fuelUsage('FUEL_USAGE'),
  salesInvoice('SALES_INVOICE'),
  salesReturn('SALES_RETURN'),
  stockAdjustment('STOCK_ADJUSTMENT');

  const MovementSource(this.wireName);

  final String wireName;

  static MovementSource parse(String wire) {
    for (final source in MovementSource.values) {
      if (source.wireName == wire) return source;
    }
    throw FormatException('unknown movement source "$wire"');
  }
}

/// One signed row of the stock ledger.
///
/// [quantity] keeps its sign: a sale is negative, a receipt positive. The
/// presentation layer decides how to show the sign; the value is never
/// rewritten, so a total can be summed without a rule about direction.
final class StockMovement {
  const StockMovement({
    required this.movementId,
    required this.itemId,
    required this.sku,
    required this.name,
    required this.type,
    required this.quantity,
    required this.balanceAfter,
    required this.source,
    required this.sourceId,
    required this.businessDate,
    required this.occurredAt,
    this.note,
    this.unitCostBase,
    this.valueBase,
  });

  factory StockMovement.fromJson(Map<String, Object?> json) {
    return StockMovement(
      movementId: _string(json, 'movementId'),
      itemId: _string(json, 'itemId'),
      sku: _string(json, 'sku'),
      name: _string(json, 'name'),
      type: MovementType.parse(_string(json, 'type')),
      quantity: Quantity.fromJson(json['quantity']),
      balanceAfter: Quantity.fromJson(json['balanceAfter']),
      source: MovementSource.parse(_string(json, 'sourceType')),
      sourceId: _string(json, 'sourceId'),
      businessDate: BusinessDate.parse(_string(json, 'businessDate')),
      occurredAt: DateTime.parse(_string(json, 'occurredAt')),
      note: _optionalString(json, 'note'),
      unitCostBase: _optionalString(json, 'unitCostBase'),
      valueBase: _optionalString(json, 'valueBase'),
    );
  }

  final String movementId;
  final String itemId;
  final String sku;
  final String name;
  final MovementType type;
  final Quantity quantity;
  final Quantity balanceAfter;
  final MovementSource source;
  final String sourceId;
  final BusinessDate businessDate;
  final DateTime occurredAt;
  final String? note;
  final String? unitCostBase;
  final String? valueBase;

  bool get isInbound => quantity.value > Decimal.zero;
}

/// One page of the ledger.
final class MovementPage {
  const MovementPage({
    required this.movements,
    required this.total,
    required this.limit,
    required this.offset,
    required this.costsVisible,
  });

  factory MovementPage.fromJson(Map<String, Object?> json) {
    return MovementPage(
      movements: _rows(json, 'movements', StockMovement.fromJson),
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
      costsVisible: _bool(json, 'costsVisible'),
    );
  }

  final List<StockMovement> movements;
  final int total;
  final int limit;
  final int offset;
  final bool costsVisible;
}

/// One request line of `POST /v1/stock/availability`.
final class AvailabilityRequestLine {
  const AvailabilityRequestLine({required this.itemId, required this.quantity});

  final String itemId;
  final Quantity quantity;

  /// The quantity travels as a decimal string, like every other quantity.
  Map<String, Object?> toJson() => <String, Object?>{
    'itemId': itemId,
    'quantity': quantity.toApiString(),
  };
}

/// One answer line: what was asked for and what the shelf holds.
final class AvailabilityLine {
  const AvailabilityLine({
    required this.itemId,
    required this.sku,
    required this.onHand,
    required this.reserved,
    required this.available,
    required this.requested,
    required this.sufficient,
  });

  factory AvailabilityLine.fromJson(Map<String, Object?> json) {
    return AvailabilityLine(
      itemId: _string(json, 'itemId'),
      sku: _string(json, 'sku'),
      onHand: Quantity.fromJson(json['onHand']),
      reserved: Quantity.fromJson(json['reserved']),
      available: Quantity.fromJson(json['available']),
      requested: Quantity.fromJson(json['requested']),
      sufficient: _bool(json, 'sufficient'),
    );
  }

  final String itemId;
  final String sku;
  final Quantity onHand;
  final Quantity reserved;
  final Quantity available;
  final Quantity requested;
  final bool sufficient;

  /// How much is missing; zero when the line is covered.
  Quantity get shortage {
    final Decimal missing = requested.value - available.value;
    return missing > Decimal.zero ? Quantity(missing) : Quantity(Decimal.zero);
  }
}

/// The whole answer of a quick check.
final class AvailabilityResult {
  const AvailabilityResult({required this.lines, required this.allSufficient});

  factory AvailabilityResult.fromJson(Map<String, Object?> json) {
    return AvailabilityResult(
      lines: _rows(json, 'lines', AvailabilityLine.fromJson),
      allSufficient: _bool(json, 'allSufficient'),
    );
  }

  final List<AvailabilityLine> lines;
  final bool allSufficient;
}

List<T> _rows<T>(Map<String, Object?> json, String key, T Function(Map<String, Object?>) parse) {
  final Object? rows = json[key];
  if (rows is! List<Object?>) throw FormatException('$key must be a list');
  return <T>[
    for (final row in rows)
      if (row is Map<String, Object?>)
        parse(row)
      else
        throw FormatException('a $key row must be an object'),
  ];
}

String _string(Map<String, Object?> json, String key) {
  final Object? value = json[key];
  if (value is String) return value;
  throw FormatException('stock.$key must be a string, got $value');
}

String? _optionalString(Map<String, Object?> json, String key) {
  final Object? value = json[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('stock.$key must be a string or null, got $value');
}

bool _bool(Map<String, Object?> json, String key) {
  final Object? value = json[key];
  if (value is bool) return value;
  throw FormatException('stock.$key must be a boolean, got $value');
}

int _int(Map<String, Object?> json, String key) {
  final Object? value = json[key];
  if (value is int) return value;
  throw FormatException('stock.$key must be an integer, got $value');
}
