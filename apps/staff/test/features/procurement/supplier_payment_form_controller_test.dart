import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/features/procurement/domain/supplier_payment.dart';
import 'package:bkdash_staff/features/procurement/presentation/supplier_payment_form_controller.dart';
import 'package:flutter/widgets.dart' show TextEditingController;
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('supplier payment form controller', () {
    test('an invoice link starts the allocation switch and its one line', () {
      final SupplierPaymentFormController controller = SupplierPaymentFormController(
        supplierId: 'sup-1',
        invoiceId: 'pi-1',
      );
      addTearDown(controller.dispose);

      expect(controller.supplierId, 'sup-1');
      expect(controller.allocate, isTrue);
      expect(controller.allocations.keys, <String>['pi-1']);
    });

    test('a different supplier retires the allocation controllers', () {
      final SupplierPaymentFormController controller = SupplierPaymentFormController(
        supplierId: 'sup-1',
        invoiceId: 'pi-1',
      );
      addTearDown(controller.dispose);

      final List<TextEditingController> kept = controller.selectSupplier('sup-1', 'Renamed');
      expect(kept, isEmpty);
      expect(controller.supplierName, 'Renamed');
      expect(controller.allocations, hasLength(1));

      final List<TextEditingController> retired = controller.selectSupplier('sup-2', 'Other');
      expect(retired, hasLength(1));
      expect(controller.supplierId, 'sup-2');
      expect(controller.supplierName, 'Other');
      expect(controller.allocations, isEmpty);
      for (final TextEditingController one in retired) {
        one.dispose();
      }
    });

    test('resolves currencies back to the configuration', () {
      final SupplierPaymentFormController controller = SupplierPaymentFormController();
      addTearDown(controller.dispose);
      const List<String> currencies = <String>['SYP', 'USD'];

      expect(controller.resolveTender(currencies, 'SYP'), 'SYP');
      expect(controller.resolveSettle(currencies, 'SYP'), 'SYP');

      controller.tenderCurrency = 'USD';
      expect(controller.resolveTender(currencies, 'SYP'), 'USD');
      expect(controller.resolveSettle(currencies, 'USD'), 'USD');

      controller.tenderCurrency = 'EUR';
      controller.settleCurrency = 'GBP';
      expect(controller.resolveTender(currencies, 'SYP'), 'SYP');
      expect(controller.resolveSettle(currencies, 'SYP'), 'SYP');
    });

    test('a tender switch resets the rate and keeps a typed rate', () {
      final SupplierPaymentFormController controller = SupplierPaymentFormController();
      addTearDown(controller.dispose);

      controller.selectTender('USD', officialRate: '12500');
      expect(controller.fxRate.text, '12500');
      controller.fxRate.text = '13000';
      controller.syncOfficialRate(tender: 'USD', officialRate: '12500');
      expect(controller.fxRate.text, '13000');

      controller.selectTender('EUR', officialRate: null);
      expect(controller.rateCurrency, isNull);
      expect(controller.fxRate.text, '');
      controller.syncOfficialRate(tender: 'EUR', officialRate: '14000');
      expect(controller.fxRate.text, '14000');

      controller.selectTender('SYP', officialRate: '1');
      expect(controller.fxRate.text, '1');
    });

    test('validates amounts and fx rates at the contract limits', () {
      final SupplierPaymentFormController controller = SupplierPaymentFormController();
      addTearDown(controller.dispose);

      expect(controller.validateAmount('bad', ''), 'bad');
      expect(controller.validateAmount('bad', '0'), 'bad');
      expect(controller.validateAmount('bad', '1.234'), 'bad');
      expect(controller.validateAmount('bad', '123456789012345.12'), isNull);

      expect(controller.validateOptionalAmount('bad', ''), isNull);
      expect(controller.validateOptionalAmount('bad', '0'), 'bad');
      expect(controller.validateOptionalAmount('bad', '1.25'), isNull);

      expect(controller.validateFx('bad', '', tender: 'SYP', baseCurrency: 'SYP'), isNull);
      expect(controller.validateFx('bad', '1', tender: 'SYP', baseCurrency: 'SYP'), isNull);
      expect(controller.validateFx('bad', '2', tender: 'SYP', baseCurrency: 'SYP'), 'bad');
      expect(controller.validateFx('bad', '', tender: 'USD', baseCurrency: 'SYP'), 'bad');
      expect(controller.validateFx('bad', '0', tender: 'USD', baseCurrency: 'SYP'), 'bad');
      expect(controller.validateFx('bad', '1.1234567', tender: 'USD', baseCurrency: 'SYP'), 'bad');
      expect(controller.validateFx('bad', '1.25', tender: 'USD', baseCurrency: 'SYP'), isNull);

      expect(controller.validateAllocation('bad', ''), isNull);
      expect(controller.validateAllocation('bad', '0'), 'bad');
      expect(controller.validateAllocation('bad', '2'), isNull);
    });

    test('checks typed allocations only while the switch is on', () {
      final SupplierPaymentFormController controller = SupplierPaymentFormController(
        supplierId: 'sup-1',
      );
      addTearDown(controller.dispose);
      controller.allocationController('pi-1').text = '0';

      expect(controller.hasInvalidAllocation('bad'), isFalse);
      controller.allocate = true;
      expect(controller.hasInvalidAllocation('bad'), isTrue);
      controller.allocations['pi-1']!.text = '';
      expect(controller.hasInvalidAllocation('bad'), isFalse);
    });

    test('builds the write with trimmed optional fields and manual allocations', () {
      final SupplierPaymentFormController controller = SupplierPaymentFormController(
        supplierId: 'sup-1',
      );
      addTearDown(controller.dispose);
      controller
        ..allocate = true
        ..accountId = 'acc-1'
        ..method = SupplierPaymentMethod.bankTransfer
        ..date = DateTime(2026, 2, 3)
        ..tenderAmount.text = ' 100 '
        ..settleAmount.text = ' '
        ..fxRate.text = ' 1 '
        ..reference.text = '  REF-1 '
        ..note.text = ' paid '
        ..allocationController('pi-1').text = ' 40 '
        ..allocationController('pi-2').text = ' ';

      final List<SupplierPaymentAllocationInput>? selected = controller.selectedAllocations();
      expect(selected, hasLength(1));
      expect(selected!.single.invoiceId, 'pi-1');
      expect(selected.single.amount, '40');
      final SupplierPaymentWrite write = controller.buildWrite(
        supplierId: controller.supplierId!,
        tenderCurrency: 'SYP',
        settleCurrency: 'SYP',
      );
      expect(write.paymentDate, BusinessDate(2026, 2, 3));
      expect(write.tenderAmount, '100');
      expect(write.settleAmount, isNull);
      expect(write.fxRate, '1');
      expect(write.method, SupplierPaymentMethod.bankTransfer);
      expect(write.accountId, 'acc-1');
      expect(write.reference, 'REF-1');
      expect(write.note, 'paid');
      expect(write.allocations, hasLength(1));

      controller.allocate = false;
      expect(controller.selectedAllocations(), isNull);
      expect(
        controller
            .buildWrite(supplierId: 'sup-1', tenderCurrency: 'SYP', settleCurrency: 'SYP')
            .allocations,
        isNull,
      );
    });
  });
}
