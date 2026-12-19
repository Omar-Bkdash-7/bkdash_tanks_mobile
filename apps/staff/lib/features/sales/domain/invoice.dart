import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';

import 'sales_order.dart' show DeliveryMethod;

/// The invoice states of the contract (`INVOICE_STATE_MATRIX`).
///
/// `CONFIRMING` is the saga's own state: the server accepted the confirm and the
/// inventory answer is still on its way (S2.6).
enum InvoiceStatus {
  draft('DRAFT'),
  confirming('CONFIRMING'),
  confirmed('CONFIRMED'),
  rejected('REJECTED'),
  cancelled('CANCELLED');

  const InvoiceStatus(this.wireName);

  final String wireName;

  static InvoiceStatus parse(Object? value) {
    for (final status in InvoiceStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown invoice status: $value');
  }

  static InvoiceStatus? tryParse(Object? value) {
    for (final status in InvoiceStatus.values) {
      if (status.wireName == value) return status;
    }
    return null;
  }
}

enum InvoicePaymentStatus {
  unpaid('UNPAID'),
  partial('PARTIAL'),
  paid('PAID');

  const InvoicePaymentStatus(this.wireName);

  final String wireName;

  static InvoicePaymentStatus parse(Object? value) {
    for (final status in InvoicePaymentStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown invoice payment status: $value');
  }
}

enum InvoiceDeliveryStatus {
  notRequired('NOT_REQUIRED'),
  pending('PENDING'),
  delivered('DELIVERED');

  const InvoiceDeliveryStatus(this.wireName);

  final String wireName;

  static InvoiceDeliveryStatus parse(Object? value) {
    for (final status in InvoiceDeliveryStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown invoice delivery status: $value');
  }
}

/// One invoice line as the server priced it.
final class InvoiceLine {
  const InvoiceLine({
    required this.lineId,
    required this.lineNo,
    required this.itemId,
    required this.itemSku,
    required this.itemName,
    required this.unitCode,
    required this.quantity,
    required this.unitPrice,
    required this.discountAmount,
    required this.lineTotal,
    required this.returnedQty,
    this.orderLineId,
    this.unitCostBase,
  });

  factory InvoiceLine.fromJson(Map<String, Object?> json, String currency) {
    return InvoiceLine(
      lineId: _string(json, 'lineId'),
      orderLineId: _optionalString(json, 'orderLineId'),
      lineNo: _int(json, 'lineNo'),
      itemId: _string(json, 'itemId'),
      itemSku: _string(json, 'itemSku'),
      itemName: _string(json, 'itemName'),
      unitCode: _string(json, 'unitCode'),
      quantity: Quantity.fromJson(json['quantity']),
      unitPrice: UnitPrice.fromJson(json['unitPrice'], currency),
      discountAmount: _string(json, 'discountAmount'),
      lineTotal: _string(json, 'lineTotal'),
      unitCostBase: _optionalString(json, 'unitCostBase'),
      returnedQty: Quantity.fromJson(json['returnedQty']),
    );
  }

  final String lineId;
  final String? orderLineId;
  final int lineNo;
  final String itemId;
  final String itemSku;
  final String itemName;
  final String unitCode;
  final Quantity quantity;
  final UnitPrice unitPrice;
  final String discountAmount;
  final String lineTotal;

  /// Null without `costs:read`; the server hides it rather than sending zero.
  final String? unitCostBase;
  final Quantity returnedQty;
}

/// One invoice: the list row and the detail are the same shape.
final class Invoice {
  const Invoice({
    required this.invoiceId,
    required this.invoiceNo,
    required this.customerId,
    required this.customerName,
    required this.status,
    required this.paymentStatus,
    required this.deliveryStatus,
    required this.currency,
    required this.fxRate,
    required this.invoiceDate,
    required this.deliveryMethod,
    required this.deliveryFee,
    required this.subtotal,
    required this.discountAmount,
    required this.taxAmount,
    required this.total,
    required this.totalBase,
    required this.paidAmount,
    required this.version,
    required this.lines,
    this.orderId,
    this.customerPhone,
    this.dueDate,
    this.deliveryAddress,
    this.deliveredAt,
    this.cogsBase,
    this.stockError,
    this.note,
  });

  factory Invoice.fromJson(Map<String, Object?> json) {
    final Object? rows = json['lines'];
    if (rows is! List<Object?>) {
      throw const FormatException('invoice.lines must be a list');
    }
    final String currency = _string(json, 'currency');
    return Invoice(
      invoiceId: _string(json, 'invoiceId'),
      invoiceNo: _string(json, 'invoiceNo'),
      orderId: _optionalString(json, 'orderId'),
      customerId: _string(json, 'customerId'),
      customerName: _string(json, 'customerName'),
      customerPhone: _optionalString(json, 'customerPhone'),
      status: InvoiceStatus.parse(json['status']),
      paymentStatus: InvoicePaymentStatus.parse(json['paymentStatus']),
      deliveryStatus: InvoiceDeliveryStatus.parse(json['deliveryStatus']),
      stockError: _optionalString(json, 'stockError'),
      currency: currency,
      fxRate: _string(json, 'fxRate'),
      invoiceDate: BusinessDate.parse(_string(json, 'invoiceDate')),
      dueDate: _optionalDate(json['dueDate']),
      deliveryMethod: DeliveryMethod.parse(json['deliveryMethod']),
      deliveryAddress: _optionalString(json, 'deliveryAddress'),
      deliveryFee: _string(json, 'deliveryFee'),
      deliveredAt: _optionalString(json, 'deliveredAt'),
      subtotal: _string(json, 'subtotal'),
      discountAmount: _string(json, 'discountAmount'),
      taxAmount: _string(json, 'taxAmount'),
      total: _string(json, 'total'),
      totalBase: _string(json, 'totalBase'),
      cogsBase: _optionalString(json, 'cogsBase'),
      paidAmount: _string(json, 'paidAmount'),
      note: _optionalString(json, 'note'),
      version: _int(json, 'version'),
      lines: <InvoiceLine>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            InvoiceLine.fromJson(row, currency)
          else
            throw const FormatException('an invoice line must be an object'),
      ],
    );
  }

  final String invoiceId;
  final String invoiceNo;

  /// The order this invoice was raised from, when it was not a direct sale.
  final String? orderId;
  final String customerId;
  final String customerName;
  final String? customerPhone;
  final InvoiceStatus status;
  final InvoicePaymentStatus paymentStatus;
  final InvoiceDeliveryStatus deliveryStatus;

  /// The server's own refusal from the inventory saga, when it sent one.
  final String? stockError;
  final String currency;
  final String fxRate;
  final BusinessDate invoiceDate;
  final BusinessDate? dueDate;
  final DeliveryMethod deliveryMethod;
  final String? deliveryAddress;
  final String deliveryFee;
  final String? deliveredAt;
  final String subtotal;
  final String discountAmount;
  final String taxAmount;
  final String total;
  final String totalBase;

  /// Null without `costs:read`.
  final String? cogsBase;
  final String paidAmount;
  final String? note;
  final int version;
  final List<InvoiceLine> lines;

  bool get isDraft => status == InvoiceStatus.draft;

  /// True when the inventory saga refused the confirm; the reason is in
  /// [stockError] and S2.6 offers the fix.
  bool get isRejected => status == InvoiceStatus.rejected;
}

/// One page of invoices.
final class InvoicePage {
  const InvoicePage({
    required this.invoices,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory InvoicePage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['invoices'];
    if (rows is! List<Object?>) {
      throw const FormatException('invoices must be a list');
    }
    return InvoicePage(
      invoices: <Invoice>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            Invoice.fromJson(row)
          else
            throw const FormatException('an invoice row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<Invoice> invoices;
  final int total;
  final int limit;
  final int offset;
}

/// One line of a create request.
///
/// [unitPrice] is present only when the user typed a price, which the contract
/// allows only with `sales:override-price`.
final class InvoiceLineInput {
  const InvoiceLineInput({
    required this.itemId,
    required this.quantity,
    this.unitPrice,
    this.discountAmount,
  });

  final String itemId;
  final Quantity quantity;
  final UnitPrice? unitPrice;
  final String? discountAmount;

  Map<String, Object?> toJson() => <String, Object?>{
    'itemId': itemId,
    'quantity': quantity.toApiString(),
    'unitPrice': ?unitPrice?.toApiString(),
    'discountAmount': ?discountAmount,
  };
}

/// The `POST /v1/invoices` body: direct, or from an order.
final class InvoiceDraft {
  const InvoiceDraft({
    required this.currency,
    required this.deliveryMethod,
    required this.lines,
    this.orderId,
    this.customerId,
    this.customerName,
    this.customerPhone,
    this.fxRate,
    this.invoiceDate,
    this.dueDate,
    this.deliveryAddress,
    this.deliveryFee,
    this.discountAmount,
    this.taxAmount,
    this.note,
  });

  final String? orderId;
  final String? customerId;
  final String? customerName;
  final String? customerPhone;
  final String currency;
  final String? fxRate;
  final BusinessDate? invoiceDate;
  final BusinessDate? dueDate;
  final DeliveryMethod deliveryMethod;
  final String? deliveryAddress;
  final String? deliveryFee;
  final String? discountAmount;
  final String? taxAmount;
  final String? note;
  final List<InvoiceLineInput> lines;

  Map<String, Object?> toJson() => <String, Object?>{
    'orderId': ?orderId,
    'customerId': ?customerId,
    'customerName': ?customerName,
    'customerPhone': ?customerPhone,
    'currency': currency,
    'fxRate': ?fxRate,
    'invoiceDate': ?invoiceDate?.iso8601,
    'dueDate': ?dueDate?.iso8601,
    'deliveryMethod': deliveryMethod.wireName,
    'deliveryAddress': ?deliveryAddress,
    'deliveryFee': ?deliveryFee,
    'discountAmount': ?discountAmount,
    'taxAmount': ?taxAmount,
    'note': ?note,
    // From an order the server copies the remaining order lines itself and
    // answers `lines_not_allowed` when the body carries them too.
    if (orderId == null) 'lines': <Map<String, Object?>>[for (final line in lines) line.toJson()],
  };
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('invoice.$key must be a non-empty string, got $value');
}

String? _optionalString(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('invoice.$key must be a string or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('invoice.$key must be an integer, got $value');
}

BusinessDate? _optionalDate(Object? value) {
  if (value == null) return null;
  if (value is String) return BusinessDate.parse(value);
  throw FormatException('invoice date must be a string or null, got $value');
}
