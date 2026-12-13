import 'package:bkdash_customer/features/orders/domain/customer_order.dart';
import 'package:bkdash_customer/features/orders/domain/order_changes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/order_fixture.dart';

CustomerOrder order({String id = 'order-1', String status = 'REQUESTED'}) {
  return CustomerOrder.fromJson(orderJson(orderId: id, status: status));
}

void main() {
  test('a snapshot keys each order by its wire status', () {
    final snapshot = orderStatusSnapshot(<CustomerOrder>[
      order(id: 'a', status: 'CONFIRMED'),
      order(id: 'b', status: 'INVOICED'),
    ]);

    expect(snapshot, <String, String>{'a': 'CONFIRMED', 'b': 'INVOICED'});
  });

  test('a status a newer gateway added keeps its enum name, not null', () {
    final CustomerOrder unknown = CustomerOrder.fromJson(
      orderJson(status: 'RETURNED_BY_A_NEWER_GATEWAY'),
    );

    expect(orderStatusKey(unknown.status), 'UNKNOWN');
    expect(orderStatusSnapshot(<CustomerOrder>[unknown]), <String, String>{'order-1': 'UNKNOWN'});
  });

  test('a merge keeps the orders a filtered page did not cover', () {
    final merged = mergeOrderStatuses(
      <String, String>{'a': 'REQUESTED', 'b': 'REQUESTED'},
      <CustomerOrder>[order(id: 'b', status: 'CONFIRMED')],
    );

    expect(merged, <String, String>{'a': 'REQUESTED', 'b': 'CONFIRMED'});
  });

  test('only a moved status changes; a new order does not', () {
    final changed = changedOrderIds(
      <String, String>{'a': 'REQUESTED', 'b': 'REQUESTED'},
      <String, String>{'a': 'CONFIRMED', 'b': 'REQUESTED', 'new': 'REQUESTED'},
    );

    expect(changed, <String>{'a'});
  });

  test('an empty baseline reports nothing', () {
    expect(changedOrderIds(const <String, String>{}, <String, String>{'a': 'CONFIRMED'}), isEmpty);
  });
}
