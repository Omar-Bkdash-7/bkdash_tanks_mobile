import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/features/orders/domain/checkout_draft.dart';
import 'package:bkdash_customer/features/orders/domain/checkout_rules.dart';
import 'package:bkdash_customer/features/orders/domain/customer_order.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('checkout validation', () {
    test('pickup needs no address and no contact details', () {
      final Map<CheckoutField, CheckoutProblem?> errors = CheckoutRules.validate(
        method: FulfilmentMethod.pickup,
        address: null,
        contactName: null,
        contactPhone: null,
        requestedDate: null,
        factoryToday: BusinessDate(2026, 1, 1),
      );

      expect(errors.values.every((problem) => problem == null), isTrue);
    });

    test('delivery requires an address, a contact name and an E.164 phone', () {
      final Map<CheckoutField, CheckoutProblem?> errors = CheckoutRules.validate(
        method: FulfilmentMethod.delivery,
        address: '  ',
        contactName: '',
        contactPhone: '0999 123 456',
        requestedDate: null,
        factoryToday: BusinessDate(2026, 1, 1),
      );

      expect(errors[CheckoutField.address], CheckoutProblem.required);
      expect(errors[CheckoutField.contactName], CheckoutProblem.required);
      expect(errors[CheckoutField.contactPhone], CheckoutProblem.invalidPhone);

      final Map<CheckoutField, CheckoutProblem?> valid = CheckoutRules.validate(
        method: FulfilmentMethod.delivery,
        address: 'Main street 1',
        contactName: 'Ali',
        contactPhone: '+963999123456',
        requestedDate: null,
        factoryToday: BusinessDate(2026, 1, 1),
      );
      expect(valid.values.every((problem) => problem == null), isTrue);
    });

    test('a requested day before the factory day is refused', () {
      final BusinessDate today = BusinessDate(2026, 1, 2);

      expect(
        CheckoutRules.dateProblem(BusinessDate(2026, 1, 1), today),
        CheckoutProblem.dateInPast,
      );
      expect(CheckoutRules.dateProblem(today, today), isNull);
      expect(CheckoutRules.dateProblem(BusinessDate(2026, 1, 3), today), isNull);
    });
  });

  group('factory calendar', () {
    test('the day turns over at the factory midnight, not at UTC midnight', () {
      final FactoryCalendar damascus = FactoryCalendar.fromTimezone('Asia/Damascus');

      // 22:00 UTC is 01:00 the next factory day.
      expect(
        damascus.today(DateTime.utc(2026, 1, 1, 22)),
        BusinessDate(2026, 1, 2),
        reason: 'the day already changed in the factory zone',
      );
      // 20:59 UTC is still 23:59 the same factory day.
      expect(damascus.today(DateTime.utc(2026, 1, 1, 20, 59)), BusinessDate(2026, 1, 1));

      // A local form field typed just before midnight is the factory's today.
      final BusinessDate earliest = damascus.earliestRequestedDate(
        DateTime.utc(2026, 1, 1, 22, 30),
      );
      expect(
        CheckoutRules.dateProblem(BusinessDate(2026, 1, 1), earliest),
        CheckoutProblem.dateInPast,
      );
      expect(CheckoutRules.dateProblem(BusinessDate(2026, 1, 2), earliest), isNull);
    });

    test('an explicit offset is read as-is and an unknown name falls back to UTC', () {
      expect(
        FactoryCalendar.fromTimezone('+02:00').today(DateTime.utc(2026, 1, 1, 22)),
        BusinessDate(2026, 1, 2),
      );
      expect(
        FactoryCalendar.fromTimezone('Mars/Olympus').today(DateTime.utc(2026, 1, 1, 23)),
        BusinessDate(2026, 1, 1),
      );
    });
  });

  group('the order body', () {
    final List<({String itemId, String quantity})> lines = <({String itemId, String quantity})>[
      (itemId: 'item-1', quantity: '12'),
    ];

    test('contains only the whitelisted fields', () {
      final Map<String, Object?> body = CheckoutDraft(
        currency: 'SYP',
        method: FulfilmentMethod.delivery,
        address: 'Main street 1',
        contactName: 'Ali',
        contactPhone: '+963999123456',
        requestedDate: BusinessDate(2026, 1, 5),
        note: 'Leave at the gate',
        lines: lines,
      ).toRequestBody();

      expect(body.keys.toSet(), <String>{
        'currency',
        'deliveryMethod',
        'deliveryAddress',
        'deliveryContactName',
        'deliveryContactPhone',
        'requestedDeliveryDate',
        'customerNote',
        'lines',
      });
      for (final forbidden in <String>[
        'fxRate',
        'orderDate',
        'deliveryFee',
        'discountAmount',
        'taxAmount',
        'internalNote',
        'unitPrice',
        'price',
      ]) {
        expect(body.containsKey(forbidden), isFalse, reason: '$forbidden must never be sent');
      }
      expect(body['deliveryMethod'], 'DELIVERY');
      expect(body['requestedDeliveryDate'], '2026-01-05');
      expect(body['lines'], <Map<String, Object?>>[
        <String, Object?>{'itemId': 'item-1', 'quantity': '12'},
      ]);
    });

    test('pickup sends no delivery fields and omits an empty note', () {
      final Map<String, Object?> body = CheckoutDraft(
        currency: 'SYP',
        method: FulfilmentMethod.pickup,
        address: 'ignored',
        contactName: 'ignored',
        contactPhone: '+963999123456',
        note: '   ',
        lines: lines,
      ).toRequestBody();

      expect(body.keys.toSet(), <String>{'currency', 'deliveryMethod', 'lines'});
      expect(body['deliveryMethod'], 'PICKUP');
    });
  });
}
