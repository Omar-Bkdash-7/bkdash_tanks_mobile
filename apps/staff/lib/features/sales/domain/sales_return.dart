/// A sales return as `GET /v1/returns` and its detail route send it
/// (design/03).
library;

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';

/// The return's own state.
enum ReturnStatus {
  draft('DRAFT'),
  confirmed('CONFIRMED'),
  cancelled('CANCELLED');

  const ReturnStatus(this.wireName);

  final String wireName;

  static ReturnStatus parse(Object? value) {
    for (final status in ReturnStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown return status: $value');
  }

  static ReturnStatus? tryParse(Object? value) {
    for (final status in ReturnStatus.values) {
      if (status.wireName == value) return status;
    }
    return null;
  }
}

/// How far the restock of the return got. `FAILED` is retryable (S3.4).
enum ReturnInventoryStatus {
  notRequired('NOT_REQUIRED'),
  pending('PENDING'),
  applied('APPLIED'),
  failed('FAILED');

  const ReturnInventoryStatus(this.wireName);

  final String wireName;

  static ReturnInventoryStatus parse(Object? value) {
    for (final status in ReturnInventoryStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown return inventory status: $value');
  }

  static ReturnInventoryStatus? tryParse(Object? value) {
    for (final status in ReturnInventoryStatus.values) {
      if (status.wireName == value) return status;
    }
    return null;
  }
}

/// What happens to a returned line: back to the shelf, or written off.
enum ReturnCondition {
  restock('RESTOCK'),
  scrap('SCRAP');

  const ReturnCondition(this.wireName);

  final String wireName;

  static ReturnCondition parse(Object? value) {
    for (final condition in ReturnCondition.values) {
      if (condition.wireName == value) return condition;
    }
    throw FormatException('unknown return condition: $value');
  }
}

/// One returned line as the server valued it.
final class ReturnLine {
  const ReturnLine({
    required this.lineId,
    required this.invoiceLineId,
    required this.itemId,
    required this.itemSku,
    required this.itemName,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    required this.condition,
  });

  factory ReturnLine.fromJson(Map<String, Object?> json, String currency) => ReturnLine(
    lineId: _string(json, 'lineId'),
    invoiceLineId: _string(json, 'invoiceLineId'),
    itemId: _string(json, 'itemId'),
    itemSku: _string(json, 'itemSku'),
    itemName: _string(json, 'itemName'),
    quantity: Quantity.fromJson(json['quantity']),
    unitPrice: UnitPrice.fromJson(json['unitPrice'], currency),
    lineTotal: _string(json, 'lineTotal'),
    condition: ReturnCondition.parse(json['condition']),
  );

  final String lineId;
  final String invoiceLineId;
  final String itemId;
  final String itemSku;
  final String itemName;
  final Quantity quantity;
  final UnitPrice unitPrice;
  final String lineTotal;
  final ReturnCondition condition;
}

/// One return: the list row and the detail are the same shape.
final class SalesReturn {
  const SalesReturn({
    required this.returnId,
    required this.returnNo,
    required this.invoiceId,
    required this.customerId,
    required this.status,
    required this.inventoryStatus,
    required this.reason,
    required this.returnDate,
    required this.currency,
    required this.fxRate,
    required this.total,
    required this.totalBase,
    required this.version,
    required this.lines,
  });

  factory SalesReturn.fromJson(Map<String, Object?> json) {
    final Object? rows = json['lines'];
    if (rows is! List<Object?>) {
      throw const FormatException('return.lines must be a list');
    }
    final String currency = _string(json, 'currency');
    return SalesReturn(
      returnId: _string(json, 'returnId'),
      returnNo: _string(json, 'returnNo'),
      invoiceId: _string(json, 'invoiceId'),
      customerId: _string(json, 'customerId'),
      status: ReturnStatus.parse(json['status']),
      inventoryStatus: ReturnInventoryStatus.parse(json['inventoryStatus']),
      reason: _string(json, 'reason'),
      returnDate: BusinessDate.parse(_string(json, 'returnDate')),
      currency: currency,
      fxRate: _string(json, 'fxRate'),
      total: _string(json, 'total'),
      totalBase: _string(json, 'totalBase'),
      version: _int(json, 'version'),
      lines: <ReturnLine>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            ReturnLine.fromJson(row, currency)
          else
            throw const FormatException('a return line must be an object'),
      ],
    );
  }

  final String returnId;
  final String returnNo;
  final String invoiceId;
  final String customerId;
  final ReturnStatus status;
  final ReturnInventoryStatus inventoryStatus;
  final String reason;
  final BusinessDate returnDate;
  final String currency;
  final String fxRate;
  final String total;
  final String totalBase;
  final int version;
  final List<ReturnLine> lines;

  /// True when the restock can be asked for again (S3.4).
  bool get canRetry =>
      status == ReturnStatus.confirmed && inventoryStatus == ReturnInventoryStatus.failed;
}

/// One page of returns.
final class ReturnPage {
  const ReturnPage({
    required this.returns,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory ReturnPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['returns'];
    if (rows is! List<Object?>) {
      throw const FormatException('returns must be a list');
    }
    return ReturnPage(
      returns: <SalesReturn>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            SalesReturn.fromJson(row)
          else
            throw const FormatException('a return row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<SalesReturn> returns;
  final int total;
  final int limit;
  final int offset;
}

/// One line the user is returning: an invoice line, a quantity and a
/// condition.
final class ReturnDraftLine {
  const ReturnDraftLine({
    required this.invoiceLineId,
    required this.quantity,
    required this.condition,
  });

  final String invoiceLineId;
  final Quantity quantity;
  final ReturnCondition condition;

  Map<String, Object?> toJson() => <String, Object?>{
    'invoiceLineId': invoiceLineId,
    'quantity': quantity.toApiString(),
    'condition': condition.wireName,
  };
}

/// The `POST /v1/returns` body. A return is created confirmed, so it always
/// carries its lines and its reason.
final class ReturnDraft {
  const ReturnDraft({
    required this.invoiceId,
    required this.reason,
    required this.lines,
    this.returnDate,
  });

  final String invoiceId;
  final String reason;
  final BusinessDate? returnDate;
  final List<ReturnDraftLine> lines;

  Map<String, Object?> toJson() => <String, Object?>{
    'invoiceId': invoiceId,
    'reason': reason,
    'returnDate': ?returnDate?.iso8601,
    'lines': <Map<String, Object?>>[for (final line in lines) line.toJson()],
  };
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('return.$key must be a non-empty string, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('return.$key must be an integer, got $value');
}
