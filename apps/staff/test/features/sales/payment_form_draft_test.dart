import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/features/sales/domain/payment.dart';
import 'package:bkdash_staff/features/sales/presentation/payment_form_draft.dart';
import 'package:flutter_test/flutter_test.dart';

const PaymentFormMessages _messages = PaymentFormMessages(
  amountInvalid: 'amount',
  rateInvalid: 'rate',
  noInvoices: 'no invoices',
);

PaymentDraft _draft({
  String tenderAmount = '100',
  String settleAmount = '',
  String fxRate = '',
  String reference = '  ',
  String note = '  ',
  bool manualAllocation = false,
  List<String> invoiceIds = const <String>[],
  Map<String, String> allocations = const <String, String>{},
}) => buildPaymentDraft(
  customerId: 'cus-1',
  date: BusinessDate(2026, 2, 3),
  tenderCurrency: 'SYP',
  settleCurrency: 'SYP',
  tenderAmount: tenderAmount,
  settleAmount: settleAmount,
  fxRate: fxRate,
  method: PaymentMethod.cash,
  reference: reference,
  note: note,
  manualAllocation: manualAllocation,
  invoiceIds: invoiceIds,
  allocationAmount: (id) => allocations[id] ?? '',
  messages: _messages,
);

void main() {
  group('payment form draft', () {
    test('builds an automatic allocation with trimmed optional fields', () {
      final PaymentDraft draft = _draft(
        settleAmount: ' 100.5 ',
        fxRate: ' 1 ',
        reference: ' REF-1 ',
        note: ' note ',
      );

      expect(draft.customerId, 'cus-1');
      expect(draft.paymentDate, BusinessDate(2026, 2, 3));
      expect(draft.tenderAmount, '100');
      expect(draft.settleAmount, '100.5');
      expect(draft.fxRate, '1');
      expect(draft.reference, 'REF-1');
      expect(draft.note, 'note');
      expect(draft.allocations, isNull);
    });

    test('omits blank optional fields', () {
      final PaymentDraft draft = _draft();

      expect(draft.settleAmount, isNull);
      expect(draft.fxRate, isNull);
      expect(draft.reference, isNull);
      expect(draft.note, isNull);
    });

    test('manual allocation keeps only rows with an amount', () {
      final PaymentDraft draft = _draft(
        manualAllocation: true,
        invoiceIds: const <String>['inv-1', 'inv-2', 'inv-3'],
        allocations: const <String, String>{'inv-1': ' 20 ', 'inv-2': ' ', 'inv-3': '30'},
      );

      expect(draft.allocations, hasLength(2));
      expect(draft.allocations![0].invoiceId, 'inv-1');
      expect(draft.allocations![0].amount, '20');
      expect(draft.allocations![1].invoiceId, 'inv-3');
      expect(draft.allocations![1].amount, '30');
    });

    test('rejects a bad amount, a bad rate and an empty manual allocation', () {
      expect(
        () => _draft(tenderAmount: '0x'),
        throwsA(isA<PaymentFormException>().having((e) => e.message, 'message', 'amount')),
      );
      expect(
        () => _draft(settleAmount: '1.1234567'),
        throwsA(isA<PaymentFormException>().having((e) => e.message, 'message', 'amount')),
      );
      expect(
        () => _draft(fxRate: '1.123456789'),
        throwsA(isA<PaymentFormException>().having((e) => e.message, 'message', 'rate')),
      );
      expect(
        () => _draft(
          manualAllocation: true,
          invoiceIds: const <String>['inv-1'],
          allocations: const <String, String>{'inv-1': ' '},
        ),
        throwsA(isA<PaymentFormException>().having((e) => e.message, 'message', 'no invoices')),
      );
      expect(
        () => _draft(
          manualAllocation: true,
          invoiceIds: const <String>['inv-1'],
          allocations: const <String, String>{'inv-1': '0x'},
        ),
        throwsA(isA<PaymentFormException>().having((e) => e.message, 'message', 'amount')),
      );
    });
  });
}
