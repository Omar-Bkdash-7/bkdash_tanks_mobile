import 'package:bkdash_customer/app/routes.dart';
import 'package:bkdash_customer/features/notifications/domain/notification_tap.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseCustomerNotificationTap', () {
    test('an order status notice opens that order', () {
      final NotificationTapTarget? target = parseCustomerNotificationTap(const <String, Object?>{
        'type': 'ORDER_STATUS_CHANGED',
        'orderId': 'order-1',
      });

      expect(target, NotificationTapTarget(location: AppRoutes.orderFor('order-1')));
      expect(target!.refreshAccount, isFalse);
    });

    test('an approval notice refreshes the gate and opens the orders tab', () {
      final NotificationTapTarget? target = parseCustomerNotificationTap(const <String, Object?>{
        'type': 'CUSTOMER_APPROVED',
      });

      expect(target, const NotificationTapTarget(location: AppRoutes.orders, refreshAccount: true));
    });

    test('a malformed or unknown payload is ignored', () {
      for (final Map<String, Object?> data in <Map<String, Object?>>[
        const <String, Object?>{'type': 'ORDER_STATUS_CHANGED'},
        const <String, Object?>{'type': 'ORDER_STATUS_CHANGED', 'orderId': ''},
        const <String, Object?>{'type': 'ORDER_STATUS_CHANGED', 'orderId': ' o-1'},
        const <String, Object?>{'type': 'ORDER_STATUS_CHANGED', 'orderId': 'o/1'},
        const <String, Object?>{'type': 'ORDER_STATUS_CHANGED', 'orderId': 'o\\1'},
        const <String, Object?>{'type': 'ORDER_STATUS_CHANGED', 'orderId': 42},
        <String, Object?>{'type': 'ORDER_STATUS_CHANGED', 'orderId': 'x' * 129},
        const <String, Object?>{'type': 'ORDER_REQUESTED', 'orderId': 'o-1'},
        const <String, Object?>{'type': 'UNKNOWN'},
        const <String, Object?>{},
      ]) {
        expect(parseCustomerNotificationTap(data), isNull, reason: '$data');
      }
    });

    test('the longest accepted id still opens its order', () {
      final String id = 'x' * 128;
      expect(
        parseCustomerNotificationTap(<String, Object?>{
          'type': 'ORDER_STATUS_CHANGED',
          'orderId': id,
        }),
        NotificationTapTarget(location: AppRoutes.orderFor(id)),
      );
    });
  });
}
