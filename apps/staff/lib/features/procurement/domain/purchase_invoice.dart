import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';

/// The three states of a purchase invoice (`PURCHASE_INVOICE_STATE_MATRIX`).
enum PurchaseInvoiceStatus {
  draft('DRAFT'),
  confirmed('CONFIRMED'),
  cancelled('CANCELLED');

  const PurchaseInvoiceStatus(this.wireName);

  final String wireName;

  static PurchaseInvoiceStatus parse(Object? value) {
    for (final status in PurchaseInvoiceStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown purchase invoice status: $value');
  }
}

/// Whether the stock behind a confirmed invoice has arrived.
///
/// `PENDING` is the saga still working; `FAILED` carries the reason and offers
/// the retry of S5.2.
enum PurchaseInventoryStatus {
  notRequired('NOT_REQUIRED'),
  pending('PENDING'),
  applied('APPLIED'),
  failed('FAILED');

  const PurchaseInventoryStatus(this.wireName);

  final String wireName;

  static PurchaseInventoryStatus parse(Object? value) {
    for (final status in PurchaseInventoryStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown inventory status: $value');
  }
}

enum PurchasePaymentStatus {
  unpaid('UNPAID'),
  partial('PARTIAL'),
  paid('PAID');

  const PurchasePaymentStatus(this.wireName);

  final String wireName;

  static PurchasePaymentStatus parse(Object? value) {
    for (final status in PurchasePaymentStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown purchase payment status: $value');
  }
}

/// One line as the server priced it.
final class PurchaseInvoiceLine {
  const PurchaseInvoiceLine({
    required this.lineId,
    required this.lineNo,
    required this.itemId,
    required this.itemSku,
    required this.itemName,
    required this.unitCode,
    required this.quantity,
    required this.unitCost,
    required this.discountAmount,
    required this.lineTotal,
    this.unitCostBase,
  });

  factory PurchaseInvoiceLine.fromJson(Map<String, Object?> json) {
    return PurchaseInvoiceLine(
      lineId: _string(json, 'lineId'),
      lineNo: _int(json, 'lineNo'),
      itemId: _string(json, 'itemId'),
      itemSku: _string(json, 'itemSku'),
      itemName: _string(json, 'itemName'),
      unitCode: _string(json, 'unitCode'),
      quantity: Quantity.fromJson(json['quantity']),
      unitCost: _string(json, 'unitPrice'),
      discountAmount: _string(json, 'discountAmount'),
      lineTotal: _string(json, 'lineTotal'),
      unitCostBase: _optionalString(json, 'unitCostBase'),
    );
  }

  final String lineId;
  final int lineNo;
  final String itemId;
  final String itemSku;
  final String itemName;
  final String unitCode;
  final Quantity quantity;

  /// The supplier's price of one unit, under the contract's `unitPrice` key.
  final String unitCost;
  final String discountAmount;
  final String lineTotal;

  /// The cost in the base currency; shown only to a caller with `costs:read`.
  final String? unitCostBase;
}

/// One purchase invoice: the list row and the detail are the same shape.
final class PurchaseInvoice {
  const PurchaseInvoice({
    required this.invoiceId,
    required this.docNo,
    required this.supplierId,
    required this.status,
    required this.inventoryStatus,
    required this.paymentStatus,
    required this.invoiceDate,
    required this.currency,
    required this.fxRate,
    required this.subtotal,
    required this.taxAmount,
    required this.total,
    required this.totalBase,
    required this.paidAmount,
    required this.version,
    required this.lines,
    this.supplierInvoiceNo,
    this.inventoryError,
    this.dueDate,
    this.note,
  });

  factory PurchaseInvoice.fromJson(Map<String, Object?> json) {
    final Object? rows = json['lines'];
    if (rows is! List<Object?>) {
      throw const FormatException('purchase invoice.lines must be a list');
    }
    return PurchaseInvoice(
      invoiceId: _string(json, 'invoiceId'),
      docNo: _string(json, 'docNo'),
      supplierInvoiceNo: _optionalString(json, 'supplierInvoiceNo'),
      supplierId: _string(json, 'supplierId'),
      status: PurchaseInvoiceStatus.parse(json['status']),
      inventoryStatus: PurchaseInventoryStatus.parse(json['inventoryStatus']),
      inventoryError: _optionalString(json, 'inventoryError'),
      invoiceDate: BusinessDate.parse(_string(json, 'invoiceDate')),
      dueDate: _optionalDate(json['dueDate']),
      currency: _string(json, 'currency'),
      fxRate: _string(json, 'fxRate'),
      subtotal: _string(json, 'subtotal'),
      taxAmount: _string(json, 'taxAmount'),
      total: _string(json, 'total'),
      totalBase: _string(json, 'totalBase'),
      paidAmount: _string(json, 'paidAmount'),
      paymentStatus: PurchasePaymentStatus.parse(json['paymentStatus']),
      note: _optionalString(json, 'note'),
      version: _int(json, 'version'),
      lines: <PurchaseInvoiceLine>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            PurchaseInvoiceLine.fromJson(row)
          else
            throw const FormatException('a purchase invoice line must be an object'),
      ],
    );
  }

  final String invoiceId;
  final String docNo;
  final String? supplierInvoiceNo;
  final String supplierId;
  final PurchaseInvoiceStatus status;
  final PurchaseInventoryStatus inventoryStatus;

  /// The saga's own reason for a `FAILED` stock posting.
  final String? inventoryError;
  final BusinessDate invoiceDate;
  final BusinessDate? dueDate;
  final String currency;
  final String fxRate;
  final String subtotal;
  final String taxAmount;
  final String total;
  final String totalBase;
  final String paidAmount;
  final PurchasePaymentStatus paymentStatus;
  final String? note;
  final int version;
  final List<PurchaseInvoiceLine> lines;

  bool get isDraft => status == PurchaseInvoiceStatus.draft;

  /// True when the stock posting failed and the retry of S5.2 applies.
  bool get canRetry => inventoryStatus == PurchaseInventoryStatus.failed;
}

/// One page of purchase invoices.
final class PurchaseInvoicePage {
  const PurchaseInvoicePage({
    required this.invoices,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory PurchaseInvoicePage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['invoices'];
    if (rows is! List<Object?>) {
      throw const FormatException('purchase invoices must be a list');
    }
    return PurchaseInvoicePage(
      invoices: <PurchaseInvoice>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            PurchaseInvoice.fromJson(row)
          else
            throw const FormatException('a purchase invoice row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<PurchaseInvoice> invoices;
  final int total;
  final int limit;
  final int offset;
}

/// One line of a create or an update.
final class PurchaseInvoiceLineInput {
  const PurchaseInvoiceLineInput({
    required this.itemId,
    required this.quantity,
    required this.unitCost,
    this.discountAmount,
  });

  final String itemId;

  /// The counted quantity as the contract's decimal string.
  final String quantity;
  final String unitCost;
  final String? discountAmount;

  Map<String, Object?> toJson() => <String, Object?>{
    'itemId': itemId,
    'quantity': quantity,
    'unitPrice': unitCost,
    if (discountAmount != null) 'discountAmount': discountAmount,
  };
}

/// The create body of a `DRAFT` invoice.
///
/// The update route carries no `supplierId`: the supplier of a draft does not
/// change, and the gateway validates its body strictly.
final class PurchaseInvoiceWrite {
  const PurchaseInvoiceWrite({
    required this.supplierId,
    required this.invoiceDate,
    required this.currency,
    required this.fxRate,
    required this.lines,
    this.supplierInvoiceNo,
    this.dueDate,
    this.taxAmount,
    this.note,
  });

  final String supplierId;
  final String? supplierInvoiceNo;
  final BusinessDate invoiceDate;
  final BusinessDate? dueDate;
  final String currency;
  final String fxRate;
  final String? taxAmount;
  final String? note;
  final List<PurchaseInvoiceLineInput> lines;

  Map<String, Object?> toJson() => <String, Object?>{
    'supplierId': supplierId,
    'supplierInvoiceNo': ?supplierInvoiceNo,
    'invoiceDate': invoiceDate.iso8601,
    'dueDate': ?dueDate?.iso8601,
    'currency': currency,
    'fxRate': fxRate,
    'taxAmount': ?taxAmount,
    'note': ?note,
    'lines': <Map<String, Object?>>[for (final line in lines) line.toJson()],
  };

  /// The same write without the supplier, plus the version the editor read.
  Map<String, Object?> toUpdateJson(int expectedVersion) {
    final Map<String, Object?> body = toJson()..remove('supplierId');
    return <String, Object?>{...body, 'expectedVersion': expectedVersion};
  }
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('purchase invoice.$key must be a non-empty string, got $value');
}

String? _optionalString(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('purchase invoice.$key must be a string or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('purchase invoice.$key must be an integer, got $value');
}

BusinessDate? _optionalDate(Object? value) {
  if (value == null) return null;
  if (value is String) return BusinessDate.parse(value);
  throw FormatException('purchase invoice date must be a string or null, got $value');
}
