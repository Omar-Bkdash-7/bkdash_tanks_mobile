import 'customer_order.dart';

/// The status key stored for one order.
///
/// Known states use the contract's wire string, so the record survives a rename
/// of the Dart enum; a newer gateway's unknown state keeps the enum's own name
/// rather than collapsing to null.
String orderStatusKey(OrderStatus status) => status.wire ?? status.name.toUpperCase();

/// The status of every order in [orders], as the last-seen record stores it.
Map<String, String> orderStatusSnapshot(Iterable<CustomerOrder> orders) {
  return <String, String>{for (final order in orders) order.orderId: orderStatusKey(order.status)};
}

/// [latest] updated with the statuses of [orders]; other orders stay.
///
/// The merge matters when a filter or a later page only covers part of the
/// list: visiting a filtered view must not forget the statuses it could not
/// show.
Map<String, String> mergeOrderStatuses(Map<String, String> latest, Iterable<CustomerOrder> orders) {
  return <String, String>{...latest, ...orderStatusSnapshot(orders)};
}

/// The ids in [latest] whose status differs from [seen].
///
/// An order absent from [seen] is new, not changed: it is not reported. The
/// badge is about a moved status, and the customer either placed the new order
/// here or will meet it the first time the list is opened.
Set<String> changedOrderIds(Map<String, String> seen, Map<String, String> latest) {
  final changed = <String>{};
  for (final MapEntry<String, String> entry in latest.entries) {
    final String? last = seen[entry.key];
    if (last != null && last != entry.value) changed.add(entry.key);
  }
  return changed;
}
