import 'package:bkdash_staff/app/routes.dart';
import 'package:bkdash_staff/features/notifications/domain/notification_tap.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseStaffNotificationTap', () {
    test('an order request opens the order', () {
      final NotificationTapTarget? target = parseStaffNotificationTap(const <String, Object?>{
        'type': 'ORDER_REQUESTED',
        'orderId': 'order-1',
      });

      expect(target, NotificationTapTarget(location: AppRoutes.order('order-1')));
    });

    test('a rejected invoice opens the invoice', () {
      final NotificationTapTarget? target = parseStaffNotificationTap(const <String, Object?>{
        'type': 'INVOICE_REJECTED',
        'invoiceId': 'invoice-1',
      });

      expect(target, NotificationTapTarget(location: AppRoutes.invoice('invoice-1')));
    });

    test('a malformed or unknown payload is ignored', () {
      for (final Map<String, Object?> data in <Map<String, Object?>>[
        const <String, Object?>{'type': 'ORDER_REQUESTED'},
        const <String, Object?>{'type': 'ORDER_REQUESTED', 'orderId': ''},
        const <String, Object?>{'type': 'ORDER_REQUESTED', 'orderId': ' o-1'},
        const <String, Object?>{'type': 'ORDER_REQUESTED', 'orderId': 'o/1'},
        const <String, Object?>{'type': 'INVOICE_REJECTED', 'invoiceId': 42},
        <String, Object?>{'type': 'INVOICE_REJECTED', 'invoiceId': 'x' * 129},
        const <String, Object?>{'type': 'CUSTOMER_APPROVED'},
        const <String, Object?>{},
      ]) {
        expect(parseStaffNotificationTap(data), isNull, reason: '$data');
      }
    });

    test('the longest accepted id still opens its destination', () {
      final String id = 'x' * 128;
      expect(
        parseStaffNotificationTap(<String, Object?>{'type': 'INVOICE_REJECTED', 'invoiceId': id}),
        NotificationTapTarget(location: AppRoutes.invoice(id)),
      );
    });
  });
}
