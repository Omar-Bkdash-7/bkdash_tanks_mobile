import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';

/// Why the count exists.
enum AdjustmentType {
  opening('OPENING'),
  stocktake('STOCKTAKE'),
  manual('MANUAL');

  const AdjustmentType(this.wireName);

  final String wireName;

  static AdjustmentType parse(String wire) {
    for (final type in AdjustmentType.values) {
      if (type.wireName == wire) return type;
    }
    throw FormatException('unknown adjustment type "$wire"');
  }
}

/// Where an adjustment is in its life (design/04: draft, confirmed, cancelled).
enum AdjustmentStatus {
  draft('DRAFT'),
  confirmed('CONFIRMED'),
  cancelled('CANCELLED');

  const AdjustmentStatus(this.wireName);

  final String wireName;

  static AdjustmentStatus parse(String wire) {
    for (final status in AdjustmentStatus.values) {
      if (status.wireName == wire) return status;
    }
    throw FormatException('unknown adjustment status "$wire"');
  }

  static AdjustmentStatus? tryParse(String? wire) {
    if (wire == null || wire.isEmpty) return null;
    for (final status in AdjustmentStatus.values) {
      if (status.wireName == wire) return status;
    }
    return null;
  }
}

/// One counted line, as the server stores it.
final class AdjustmentLine {
  const AdjustmentLine({
    required this.lineId,
    required this.itemId,
    required this.lineNo,
    required this.systemQty,
    required this.deltaQty,
    this.countedQty,
    this.unitCostBase,
    this.note,
  });

  factory AdjustmentLine.fromJson(Map<String, Object?> json) {
    return AdjustmentLine(
      lineId: _string(json, 'lineId'),
      itemId: _string(json, 'itemId'),
      lineNo: _int(json, 'lineNo'),
      systemQty: Quantity.fromJson(json['systemQty']),
      deltaQty: Quantity.fromJson(json['deltaQty']),
      countedQty: json['countedQty'] == null ? null : Quantity.fromJson(json['countedQty']),
      unitCostBase: _optionalString(json, 'unitCostBase'),
      note: _optionalString(json, 'note'),
    );
  }

  final String lineId;
  final String itemId;
  final int lineNo;
  final Quantity systemQty;
  final Quantity deltaQty;
  final Quantity? countedQty;
  final String? unitCostBase;
  final String? note;
}

/// One adjustment document of `POST/GET/PATCH /v1/stock-adjustments`.
final class StockAdjustment {
  const StockAdjustment({
    required this.adjustmentId,
    required this.docNo,
    required this.type,
    required this.status,
    required this.businessDate,
    required this.version,
    required this.lines,
    this.reason,
    this.confirmedAt,
    this.cancelledAt,
    this.cancelReason,
  });

  factory StockAdjustment.fromJson(Map<String, Object?> json) {
    return StockAdjustment(
      adjustmentId: _string(json, 'adjustmentId'),
      docNo: _string(json, 'docNo'),
      type: AdjustmentType.parse(_string(json, 'type')),
      status: AdjustmentStatus.parse(_string(json, 'status')),
      businessDate: BusinessDate.parse(_string(json, 'businessDate')),
      version: _int(json, 'version'),
      lines: <AdjustmentLine>[
        for (final row in (json['lines'] as List<Object?>? ?? const <Object?>[]))
          if (row is Map<String, Object?>)
            AdjustmentLine.fromJson(row)
          else
            throw const FormatException('an adjustment line must be an object'),
      ],
      reason: _optionalString(json, 'reason'),
      confirmedAt: json['confirmedAt'] == null ? null : DateTime.tryParse('${json['confirmedAt']}'),
      cancelledAt: json['cancelledAt'] == null ? null : DateTime.tryParse('${json['cancelledAt']}'),
      cancelReason: _optionalString(json, 'cancelReason'),
    );
  }

  final String adjustmentId;
  final String docNo;
  final AdjustmentType type;
  final AdjustmentStatus status;
  final BusinessDate businessDate;
  final int version;
  final List<AdjustmentLine> lines;
  final String? reason;
  final DateTime? confirmedAt;
  final DateTime? cancelledAt;
  final String? cancelReason;

  /// Lines that add stock, and lines that remove it.
  int get increaseCount => lines.where((line) => line.deltaQty.value > Decimal.zero).length;

  int get decreaseCount => lines.where((line) => line.deltaQty.value < Decimal.zero).length;

  Quantity get totalIncrease => Quantity(
    lines
        .where((line) => line.deltaQty.value > Decimal.zero)
        .fold(Decimal.zero, (sum, line) => sum + line.deltaQty.value),
  );

  Quantity get totalDecrease => Quantity(
    lines
        .where((line) => line.deltaQty.value < Decimal.zero)
        .fold(Decimal.zero, (sum, line) => sum + line.deltaQty.value),
  );
}

/// One page of adjustment documents.
final class AdjustmentPage {
  const AdjustmentPage({
    required this.adjustments,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory AdjustmentPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['adjustments'];
    if (rows is! List<Object?>) {
      throw const FormatException('adjustments must be a list');
    }
    return AdjustmentPage(
      adjustments: <StockAdjustment>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            StockAdjustment.fromJson(row)
          else
            throw const FormatException('an adjustment row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<StockAdjustment> adjustments;
  final int total;
  final int limit;
  final int offset;
}

/// One line of a write: a count, a delta or both, per the document type.
final class AdjustmentLineWrite {
  const AdjustmentLineWrite({
    required this.itemId,
    required this.lineNo,
    this.countedQty,
    this.deltaQty,
    this.note,
  });

  final String itemId;
  final int lineNo;
  final Quantity? countedQty;
  final Quantity? deltaQty;
  final String? note;

  Map<String, Object?> toJson() => <String, Object?>{
    'itemId': itemId,
    'lineNo': lineNo,
    'countedQty': ?countedQty?.toApiString(),
    'deltaQty': ?deltaQty?.toApiString(),
    'note': ?(note == null || note!.trim().isEmpty ? null : note!.trim()),
  };
}

/// The create body of `POST /v1/stock-adjustments`.
final class AdjustmentCreate {
  const AdjustmentCreate({
    required this.type,
    required this.businessDate,
    required this.lines,
    this.reason,
  });

  final AdjustmentType type;
  final BusinessDate businessDate;
  final List<AdjustmentLineWrite> lines;
  final String? reason;

  Map<String, Object?> toJson() => <String, Object?>{
    'type': type.wireName,
    'businessDate': businessDate.iso8601,
    'reason': ?(reason == null || reason!.trim().isEmpty ? null : reason!.trim()),
    'lines': <Map<String, Object?>>[for (final line in lines) line.toJson()],
  };
}

/// The edit body of `PATCH /v1/stock-adjustments/:id`.
///
/// [expectedVersion] is what makes a lost race visible: the server answers
/// `version_conflict` instead of overwriting a count another user already
/// changed.
final class AdjustmentUpdate {
  const AdjustmentUpdate({
    required this.expectedVersion,
    required this.lines,
    this.businessDate,
    this.reason,
  });

  final int expectedVersion;
  final List<AdjustmentLineWrite> lines;
  final BusinessDate? businessDate;
  final String? reason;

  Map<String, Object?> toJson() => <String, Object?>{
    'expectedVersion': expectedVersion,
    'businessDate': ?businessDate?.iso8601,
    'reason': ?(reason == null || reason!.trim().isEmpty ? null : reason!.trim()),
    'lines': <Map<String, Object?>>[for (final line in lines) line.toJson()],
  };
}

/// One line the clerk counted on the device, before the draft exists.
///
/// It keeps the item's label and the system quantity read at scan time, so the
/// difference can be shown without another request and the draft survives an
/// app kill.
final class StocktakeLine {
  const StocktakeLine({
    required this.itemId,
    required this.sku,
    required this.name,
    required this.unitCode,
    required this.systemQty,
    this.countedQty,
    this.note,
  });

  factory StocktakeLine.fromJson(Map<String, Object?> json) {
    return StocktakeLine(
      itemId: _string(json, 'itemId'),
      sku: _string(json, 'sku'),
      name: _string(json, 'name'),
      unitCode: _string(json, 'unitCode'),
      systemQty: Quantity.fromJson(json['systemQty']),
      countedQty: json['countedQty'] == null ? null : Quantity.fromJson(json['countedQty']),
      note: _optionalString(json, 'note'),
    );
  }

  final String itemId;
  final String sku;
  final String name;
  final String unitCode;
  final Quantity systemQty;
  final Quantity? countedQty;
  final String? note;

  /// The difference the count makes; null until the clerk counted the item.
  Quantity? get difference {
    final counted = countedQty;
    if (counted == null) return null;
    return Quantity(counted.value - systemQty.value);
  }

  StocktakeLine copyWith({Quantity? countedQty, String? note}) => StocktakeLine(
    itemId: itemId,
    sku: sku,
    name: name,
    unitCode: unitCode,
    systemQty: systemQty,
    countedQty: countedQty ?? this.countedQty,
    note: note ?? this.note,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'itemId': itemId,
    'sku': sku,
    'name': name,
    'unitCode': unitCode,
    'systemQty': systemQty.toApiString(),
    'countedQty': ?countedQty?.toApiString(),
    'note': ?note,
  };
}

String _string(Map<String, Object?> json, String key) {
  final Object? value = json[key];
  if (value is String) return value;
  throw FormatException('adjustment.$key must be a string, got $value');
}

String? _optionalString(Map<String, Object?> json, String key) {
  final Object? value = json[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('adjustment.$key must be a string or null, got $value');
}

int _int(Map<String, Object?> json, String key) {
  final Object? value = json[key];
  if (value is int) return value;
  throw FormatException('adjustment.$key must be an integer, got $value');
}
