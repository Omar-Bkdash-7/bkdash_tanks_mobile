/// One order in the contract's shape.
Map<String, Object?> orderJson({
  String orderId = 'order-1',
  String orderNo = 'SO-0001',
  String status = 'REQUESTED',
  String reservationStatus = 'PENDING',
  String currency = 'SYP',
  String deliveryMethod = 'PICKUP',
  String? requestedDeliveryDate,
  String? address,
  String? contactName,
  String? contactPhone,
  String? rejectReason,
  String subtotal = '180.00',
  String total = '180.00',
  List<Map<String, Object?>>? lines,
}) {
  return <String, Object?>{
    'orderId': orderId,
    'orderNo': orderNo,
    'customerId': 'customer-1',
    'status': status,
    'source': 'CUSTOMER_APP',
    'reservationStatus': reservationStatus,
    'currency': currency,
    'fxRate': '1.000000',
    'orderDate': '2026-01-01',
    'requestedDeliveryDate': requestedDeliveryDate,
    'deliveryMethod': deliveryMethod,
    'deliveryAddress': address,
    'deliveryContactName': contactName,
    'deliveryContactPhone': contactPhone,
    'deliveryFee': '0.00',
    'subtotal': subtotal,
    'discountAmount': '0.00',
    'taxAmount': '0.00',
    'total': total,
    'totalBase': total,
    'customerNote': null,
    'internalNote': null,
    'rejectReason': rejectReason,
    'version': 1,
    'lines':
        lines ??
        <Map<String, Object?>>[
          <String, Object?>{
            'lineId': 'line-1',
            'lineNo': 1,
            'itemId': 'item-1',
            'itemSku': 'CEM-50',
            'itemName': 'Cement 50 kg',
            'unitCode': 'BAG',
            'quantity': '2',
            'unitPrice': '90.000000',
            'discountAmount': '0.00',
            'lineTotal': '180.00',
            'invoicedQty': '0',
          },
        ],
  };
}

/// The `{order: …}` wrapper the create and detail routes return.
Map<String, Object?> orderResponseJson({String orderId = 'order-1', String status = 'REQUESTED'}) {
  return <String, Object?>{'order': orderJson(orderId: orderId, status: status)};
}
