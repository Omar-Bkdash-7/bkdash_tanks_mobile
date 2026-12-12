/// The order lifecycle of design/03, as the app branches on it.
enum OrderStatus {
  draft,
  requested,
  confirmed,
  partiallyInvoiced,
  invoiced,
  rejected,
  cancelled,

  /// A status a newer gateway added; treated as non-terminal and shown as is.
  unknown;

  /// Reads the contract's status string.
  static OrderStatus fromWire(String? value) => switch (value) {
    'DRAFT' => OrderStatus.draft,
    'REQUESTED' => OrderStatus.requested,
    'CONFIRMED' => OrderStatus.confirmed,
    'PARTIALLY_INVOICED' => OrderStatus.partiallyInvoiced,
    'INVOICED' => OrderStatus.invoiced,
    'REJECTED' => OrderStatus.rejected,
    'CANCELLED' => OrderStatus.cancelled,
    _ => OrderStatus.unknown,
  };

  /// The wire value, for the list's `status` filter.
  String? get wire => switch (this) {
    OrderStatus.draft => 'DRAFT',
    OrderStatus.requested => 'REQUESTED',
    OrderStatus.confirmed => 'CONFIRMED',
    OrderStatus.partiallyInvoiced => 'PARTIALLY_INVOICED',
    OrderStatus.invoiced => 'INVOICED',
    OrderStatus.rejected => 'REJECTED',
    OrderStatus.cancelled => 'CANCELLED',
    OrderStatus.unknown => null,
  };

  /// No order in this state can change any more, so auto-refresh can stop.
  bool get isTerminal =>
      this == OrderStatus.invoiced || this == OrderStatus.rejected || this == OrderStatus.cancelled;
}

/// The asynchronous stock reservation of design/03.
enum ReservationStatus {
  notRequired,
  pending,
  applied,
  failed,

  /// A value a newer gateway added.
  unknown;

  static ReservationStatus fromWire(String? value) => switch (value) {
    'NOT_REQUIRED' => ReservationStatus.notRequired,
    'PENDING' => ReservationStatus.pending,
    'APPLIED' => ReservationStatus.applied,
    'FAILED' => ReservationStatus.failed,
    _ => ReservationStatus.unknown,
  };
}

/// How the order reaches the customer.
enum FulfilmentMethod {
  pickup,
  delivery,
  unknown;

  static FulfilmentMethod fromWire(String? value) => switch (value) {
    'PICKUP' => FulfilmentMethod.pickup,
    'DELIVERY' => FulfilmentMethod.delivery,
    _ => FulfilmentMethod.unknown,
  };
}

/// One priced line of an order.
///
/// Amounts stay as the contract's decimal strings; the screen parses them
/// through `bkdash_money` with the deployment's scale, so no double is ever
/// built on the way to the screen.
final class OrderLine {
  const OrderLine({
    required this.itemId,
    required this.sku,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    this.invoicedQuantity = '0',
  });

  factory OrderLine.fromJson(Map<String, Object?> json) {
    return OrderLine(
      itemId: json['itemId'] as String,
      sku: json['itemSku'] as String,
      name: json['itemName'] as String,
      quantity: json['quantity'] as String,
      unitPrice: json['unitPrice'] as String,
      lineTotal: json['lineTotal'] as String,
      invoicedQuantity: json['invoicedQty'] as String? ?? '0',
    );
  }

  final String itemId;
  final String sku;
  final String name;
  final String quantity;
  final String unitPrice;
  final String lineTotal;
  final String invoicedQuantity;
}

/// One of the customer's own orders, from the list, the create answer or the
/// detail endpoint — the three carry the same shape.
final class CustomerOrder {
  const CustomerOrder({
    required this.orderId,
    required this.orderNo,
    required this.status,
    required this.reservationStatus,
    required this.currency,
    required this.orderDate,
    required this.deliveryMethod,
    required this.deliveryFee,
    required this.subtotal,
    required this.discountAmount,
    required this.taxAmount,
    required this.total,
    required this.lines,
    this.requestedDeliveryDate,
    this.deliveryAddress,
    this.deliveryContactName,
    this.deliveryContactPhone,
    this.customerNote,
    this.rejectReason,
    this.version = 0,
  });

  factory CustomerOrder.fromJson(Map<String, Object?> json) {
    return CustomerOrder(
      orderId: json['orderId'] as String,
      orderNo: json['orderNo'] as String,
      status: OrderStatus.fromWire(json['status'] as String?),
      reservationStatus: ReservationStatus.fromWire(json['reservationStatus'] as String?),
      currency: json['currency'] as String,
      orderDate: json['orderDate'] as String,
      requestedDeliveryDate: json['requestedDeliveryDate'] as String?,
      deliveryMethod: FulfilmentMethod.fromWire(json['deliveryMethod'] as String?),
      deliveryAddress: json['deliveryAddress'] as String?,
      deliveryContactName: json['deliveryContactName'] as String?,
      deliveryContactPhone: json['deliveryContactPhone'] as String?,
      deliveryFee: json['deliveryFee'] as String,
      subtotal: json['subtotal'] as String,
      discountAmount: json['discountAmount'] as String,
      taxAmount: json['taxAmount'] as String,
      total: json['total'] as String,
      customerNote: json['customerNote'] as String?,
      rejectReason: json['rejectReason'] as String?,
      version: json['version'] as int? ?? 0,
      lines: <OrderLine>[
        for (final line in json['lines'] as List<Object?>? ?? const <Object?>[])
          OrderLine.fromJson(line as Map<String, Object?>),
      ],
    );
  }

  final String orderId;
  final String orderNo;
  final OrderStatus status;
  final ReservationStatus reservationStatus;
  final String currency;
  final String orderDate;
  final String? requestedDeliveryDate;
  final FulfilmentMethod deliveryMethod;
  final String? deliveryAddress;
  final String? deliveryContactName;
  final String? deliveryContactPhone;
  final String deliveryFee;
  final String subtotal;
  final String discountAmount;
  final String taxAmount;
  final String total;
  final String? customerNote;
  final String? rejectReason;
  final int version;
  final List<OrderLine> lines;

  bool get isTerminal => status.isTerminal;
}

/// One page of the orders list.
final class OrdersPage {
  const OrdersPage({
    required this.orders,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory OrdersPage.fromJson(Map<String, Object?> json) {
    return OrdersPage(
      orders: <CustomerOrder>[
        for (final order in json['orders'] as List<Object?>)
          CustomerOrder.fromJson(order as Map<String, Object?>),
      ],
      total: json['total'] as int,
      limit: json['limit'] as int,
      offset: json['offset'] as int,
    );
  }

  final List<CustomerOrder> orders;
  final int total;
  final int limit;
  final int offset;

  bool get hasMore => offset + orders.length < total;
}
