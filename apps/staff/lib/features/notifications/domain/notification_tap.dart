import '../../../app/routes.dart';

/// Where tapping a push notification should take the staff user.
///
/// [location] is always a signed-in app route; the router's redirect chain
/// still applies (login, onboarding, role and per-module permissions), so a
/// tap never bypasses a guard.
final class NotificationTapTarget {
  const NotificationTapTarget({required this.location});

  final String location;

  @override
  bool operator ==(Object other) => other is NotificationTapTarget && other.location == location;

  @override
  int get hashCode => location.hashCode;

  @override
  String toString() => 'NotificationTapTarget($location)';
}

const int _maxIdLength = 128;

bool _validId(Object? value) {
  if (value is! String) return false;
  final String trimmed = value.trim();
  if (trimmed.isEmpty || trimmed.length > _maxIdLength) return false;
  if (trimmed != value) return false;
  return !trimmed.contains(RegExp(r'[\s/\\]'));
}

/// Reads the `data` map of a staff notification into an in-app target.
///
/// The wire contract is the backend's push consumer: `ORDER_REQUESTED`
/// carries `orderId` and opens that order, `INVOICE_REJECTED` carries
/// `invoiceId` and opens that invoice. Anything else is ignored.
NotificationTapTarget? parseStaffNotificationTap(Map<String, Object?> data) {
  switch (data['type']) {
    case 'ORDER_REQUESTED':
      final Object? orderId = data['orderId'];
      if (!_validId(orderId)) return null;
      return NotificationTapTarget(location: AppRoutes.order(orderId! as String));
    case 'INVOICE_REJECTED':
      final Object? invoiceId = data['invoiceId'];
      if (!_validId(invoiceId)) return null;
      return NotificationTapTarget(location: AppRoutes.invoice(invoiceId! as String));
    default:
      return null;
  }
}
