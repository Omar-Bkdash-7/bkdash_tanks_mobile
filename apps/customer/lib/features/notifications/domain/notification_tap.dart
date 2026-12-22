import '../../../app/routes.dart';

/// Where tapping a push notification should take the customer.
///
/// [location] is always a signed-in app route; the router's redirect chain
/// still applies, so a signed-out tap carries the target through login and a
/// pending account stays on its gate until the refreshed profile opens it.
final class NotificationTapTarget {
  const NotificationTapTarget({required this.location, this.refreshAccount = false});

  final String location;

  /// Whether the tap means the account gate may have changed (`CUSTOMER_APPROVED`).
  final bool refreshAccount;

  @override
  bool operator ==(Object other) =>
      other is NotificationTapTarget &&
      other.location == location &&
      other.refreshAccount == refreshAccount;

  @override
  int get hashCode => Object.hash(location, refreshAccount);

  @override
  String toString() => 'NotificationTapTarget($location, refreshAccount: $refreshAccount)';
}

const int _maxIdLength = 128;

bool _validId(Object? value) {
  if (value is! String) return false;
  final String trimmed = value.trim();
  if (trimmed.isEmpty || trimmed.length > _maxIdLength) return false;
  if (trimmed != value) return false;
  return !trimmed.contains(RegExp(r'[\s/\\]'));
}

/// Reads the `data` map of a customer notification into an in-app target.
///
/// The wire contract is the backend's push consumer: `ORDER_STATUS_CHANGED`
/// carries `orderId` and opens that order, `CUSTOMER_APPROVED` refreshes the
/// account gate and opens the orders tab. Anything else (a malformed id, an
/// unknown type, a payload for the other audience) is ignored.
NotificationTapTarget? parseCustomerNotificationTap(Map<String, Object?> data) {
  switch (data['type']) {
    case 'ORDER_STATUS_CHANGED':
      final Object? orderId = data['orderId'];
      if (!_validId(orderId)) return null;
      return NotificationTapTarget(location: AppRoutes.orderFor(orderId! as String));
    case 'CUSTOMER_APPROVED':
      return const NotificationTapTarget(location: AppRoutes.orders, refreshAccount: true);
    default:
      return null;
  }
}
