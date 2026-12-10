import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';

/// The order states of the contract (`ORDER_STATE_MATRIX`).
enum OrderStatus {
  draft('DRAFT'),
  requested('REQUESTED'),
  confirmed('CONFIRMED'),
  partiallyInvoiced('PARTIALLY_INVOICED'),
  invoiced('INVOICED'),
  cancelled('CANCELLED'),
  rejected('REJECTED');

  const OrderStatus(this.wireName);

  final String wireName;

  static OrderStatus parse(Object? value) {
    for (final status in OrderStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown order status: $value');
  }

  static OrderStatus? tryParse(Object? value) {
    for (final status in OrderStatus.values) {
      if (status.wireName == value) return status;
    }
    return null;
  }
}

/// Who created the order; a `CUSTOMER_APP` row is the one staff must answer.
enum OrderSource {
  staff('STAFF'),
  customerApp('CUSTOMER_APP');

  const OrderSource(this.wireName);

  final String wireName;

  static OrderSource parse(Object? value) {
    for (final source in OrderSource.values) {
      if (source.wireName == value) return source;
    }
    throw FormatException('unknown order source: $value');
  }

  static OrderSource? tryParse(Object? value) {
    for (final source in OrderSource.values) {
      if (source.wireName == value) return source;
    }
    return null;
  }
}

/// The inventory reservation the confirm saga reports.
enum ReservationStatus {
  notRequired('NOT_REQUIRED'),
  pending('PENDING'),
  applied('APPLIED'),
  failed('FAILED');

  const ReservationStatus(this.wireName);

  final String wireName;

  static ReservationStatus parse(Object? value) {
    for (final status in ReservationStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown reservation status: $value');
  }
}

enum DeliveryMethod {
  pickup('PICKUP'),
  delivery('DELIVERY');

  const DeliveryMethod(this.wireName);

  final String wireName;

  static DeliveryMethod parse(Object? value) {
    for (final method in DeliveryMethod.values) {
      if (method.wireName == value) return method;
    }
    throw FormatException('unknown delivery method: $value');
  }
}

/// The transitions design/03 allows the staff app to offer. The server's state
/// matrix stays authoritative; this list only decides which buttons render.
enum OrderAction { confirm, cancel, reject }

final class OrderLine {
  const OrderLine({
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
    required this.invoicedQty,
  });

  factory OrderLine.fromJson(Map<String, Object?> json) {
    return OrderLine(
      lineId: _string(json, 'lineId'),
      lineNo: _int(json, 'lineNo'),
      itemId: _string(json, 'itemId'),
      itemSku: _string(json, 'itemSku'),
      itemName: _string(json, 'itemName'),
      unitCode: _string(json, 'unitCode'),
      quantity: Quantity.fromJson(json['quantity']),
      unitPrice: UnitPrice.fromJson(json['unitPrice'], _string(json, 'currency')),
      discountAmount: _string(json, 'discountAmount'),
      lineTotal: _string(json, 'lineTotal'),
      invoicedQty: Quantity.fromJson(json['invoicedQty']),
    );
  }

  final String lineId;
  final int lineNo;
  final String itemId;
  final String itemSku;
  final String itemName;
  final String unitCode;
  final Quantity quantity;
  final UnitPrice unitPrice;
  final String discountAmount;
  final String lineTotal;
  final Quantity invoicedQty;
}

final class SalesOrder {
  const SalesOrder({
    required this.orderId,
    required this.orderNo,
    required this.customerId,
    required this.status,
    required this.source,
    required this.reservationStatus,
    required this.currency,
    required this.fxRate,
    required this.orderDate,
    required this.deliveryMethod,
    required this.deliveryFee,
    required this.subtotal,
    required this.discountAmount,
    required this.taxAmount,
    required this.total,
    required this.totalBase,
    required this.version,
    required this.lines,
    this.requestedDeliveryDate,
    this.deliveryAddress,
    this.deliveryContactName,
    this.deliveryContactPhone,
    this.customerNote,
    this.internalNote,
    this.rejectReason,
  });

  factory SalesOrder.fromJson(Map<String, Object?> json) {
    final Object? rows = json['lines'];
    if (rows is! List<Object?>) {
      throw const FormatException('order.lines must be a list');
    }
    final String currency = _string(json, 'currency');
    return SalesOrder(
      orderId: _string(json, 'orderId'),
      orderNo: _string(json, 'orderNo'),
      customerId: _string(json, 'customerId'),
      status: OrderStatus.parse(json['status']),
      source: OrderSource.parse(json['source']),
      reservationStatus: ReservationStatus.parse(json['reservationStatus']),
      currency: currency,
      fxRate: _string(json, 'fxRate'),
      orderDate: BusinessDate.parse(_string(json, 'orderDate')),
      requestedDeliveryDate: _optionalDate(json['requestedDeliveryDate']),
      deliveryMethod: DeliveryMethod.parse(json['deliveryMethod']),
      deliveryAddress: _optionalString(json, 'deliveryAddress'),
      deliveryContactName: _optionalString(json, 'deliveryContactName'),
      deliveryContactPhone: _optionalString(json, 'deliveryContactPhone'),
      deliveryFee: _string(json, 'deliveryFee'),
      subtotal: _string(json, 'subtotal'),
      discountAmount: _string(json, 'discountAmount'),
      taxAmount: _string(json, 'taxAmount'),
      total: _string(json, 'total'),
      totalBase: _string(json, 'totalBase'),
      customerNote: _optionalString(json, 'customerNote'),
      internalNote: _optionalString(json, 'internalNote'),
      rejectReason: _optionalString(json, 'rejectReason'),
      version: _int(json, 'version'),
      lines: <OrderLine>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            OrderLine.fromJson(<String, Object?>{...row, 'currency': currency})
          else
            throw const FormatException('an order line must be an object'),
      ],
    );
  }

  final String orderId;
  final String orderNo;
  final String customerId;
  final OrderStatus status;
  final OrderSource source;
  final ReservationStatus reservationStatus;
  final String currency;
  final String fxRate;
  final BusinessDate orderDate;
  final BusinessDate? requestedDeliveryDate;
  final DeliveryMethod deliveryMethod;
  final String? deliveryAddress;
  final String? deliveryContactName;
  final String? deliveryContactPhone;
  final String deliveryFee;
  final String subtotal;
  final String discountAmount;
  final String taxAmount;
  final String total;
  final String totalBase;
  final String? customerNote;
  final String? internalNote;
  final String? rejectReason;
  final int version;
  final List<OrderLine> lines;

  /// The actions design/03 and the state matrix offer from this status.
  List<OrderAction> get availableActions => switch (status) {
    OrderStatus.draft => const <OrderAction>[OrderAction.confirm, OrderAction.cancel],
    OrderStatus.requested => const <OrderAction>[
      OrderAction.confirm,
      OrderAction.cancel,
      OrderAction.reject,
    ],
    OrderStatus.confirmed => const <OrderAction>[OrderAction.cancel],
    _ => const <OrderAction>[],
  };

  bool get isCustomerApp => source == OrderSource.customerApp;
}

final class OrderPage {
  const OrderPage({
    required this.orders,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory OrderPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['orders'];
    if (rows is! List<Object?>) {
      throw const FormatException('orders must be a list');
    }
    return OrderPage(
      orders: <SalesOrder>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            SalesOrder.fromJson(row)
          else
            throw const FormatException('an order row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<SalesOrder> orders;
  final int total;
  final int limit;
  final int offset;
}

/// One line of a create request.
final class OrderLineInput {
  const OrderLineInput({
    required this.itemId,
    required this.quantity,
    this.unitPrice,
    this.discountAmount,
  });

  final String itemId;
  final Quantity quantity;

  /// Present only when the user overrode the list price.
  final UnitPrice? unitPrice;
  final String? discountAmount;

  Map<String, Object?> toJson() => <String, Object?>{
    'itemId': itemId,
    'quantity': quantity.toApiString(),
    if (unitPrice != null) 'unitPrice': unitPrice!.toApiString(),
    if (discountAmount != null) 'discountAmount': discountAmount,
  };
}

/// The create body shared by `POST /v1/orders` and `POST /v1/invoices`.
final class SalesDocumentDraft {
  const SalesDocumentDraft({
    required this.customerId,
    required this.currency,
    required this.deliveryMethod,
    required this.lines,
    this.fxRate,
    this.orderDate,
    this.requestedDeliveryDate,
    this.deliveryAddress,
    this.deliveryContactName,
    this.deliveryContactPhone,
    this.deliveryFee,
    this.discountAmount,
    this.taxAmount,
    this.customerNote,
    this.internalNote,
  });

  final String customerId;
  final String currency;
  final String? fxRate;
  final BusinessDate? orderDate;
  final BusinessDate? requestedDeliveryDate;
  final DeliveryMethod deliveryMethod;
  final String? deliveryAddress;
  final String? deliveryContactName;
  final String? deliveryContactPhone;
  final String? deliveryFee;
  final String? discountAmount;
  final String? taxAmount;
  final String? customerNote;
  final String? internalNote;
  final List<OrderLineInput> lines;

  Map<String, Object?> toOrderJson() => <String, Object?>{
    'customerId': customerId,
    'currency': currency,
    'fxRate': ?fxRate,
    'orderDate': ?orderDate?.iso8601,
    'requestedDeliveryDate': ?requestedDeliveryDate?.iso8601,
    'deliveryMethod': deliveryMethod.wireName,
    'deliveryAddress': ?deliveryAddress,
    'deliveryContactName': ?deliveryContactName,
    'deliveryContactPhone': ?deliveryContactPhone,
    'deliveryFee': ?deliveryFee,
    'discountAmount': ?discountAmount,
    'taxAmount': ?taxAmount,
    'customerNote': ?customerNote,
    'internalNote': ?internalNote,
    'lines': <Map<String, Object?>>[for (final line in lines) line.toJson()],
  };
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('order.$key must be a non-empty string, got $value');
}

String? _optionalString(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('order.$key must be a string or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('order.$key must be an integer, got $value');
}

BusinessDate? _optionalDate(Object? value) {
  if (value == null) return null;
  if (value is String) return BusinessDate.parse(value);
  throw FormatException('order date must be a string or null, got $value');
}
