import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/features/inventory/domain/item.dart';
import 'package:bkdash_staff/features/procurement/domain/purchase_invoice.dart';
import 'package:bkdash_staff/features/procurement/presentation/purchase_invoice_form_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/procurement_harness.dart';

void main() {
  group('purchase invoice form controller', () {
    test('starts a create form on the supplier and base-currency defaults', () {
      final PurchaseInvoiceFormController controller = PurchaseInvoiceFormController(
        initialSupplierId: 'sup-1',
        today: DateTime(2026, 2, 1),
      );
      addTearDown(controller.dispose);

      expect(controller.isEdit, isFalse);
      expect(controller.supplierId, 'sup-1');
      expect(controller.date, DateTime.utc(2026, 2, 1));
      expect(controller.lines, isEmpty);
      expect(controller.fxRate.text, '');
      expect(controller.tax.text, '');
    });

    test('loads an edit form from the invoice', () {
      final PurchaseInvoice invoice = PurchaseInvoice.fromJson(purchaseBody(version: 7));
      final PurchaseInvoiceFormController controller = PurchaseInvoiceFormController(
        invoice: invoice,
      );
      addTearDown(controller.dispose);

      expect(controller.isEdit, isTrue);
      expect(controller.supplierId, 'sup-1');
      expect(controller.currency, 'SYP');
      expect(controller.date, DateTime.utc(2026, 2, 1));
      expect(controller.due, DateTime.utc(2026, 3, 1));
      expect(controller.supplierInvoiceNo.text, 'SUP-INV-7');
      expect(controller.fxRate.text, '1');
      expect(controller.lines, hasLength(1));
      expect(controller.lines.single.itemId, 'item-1');
      expect(controller.lines.single.quantity.text, '2');
      expect(controller.lines.single.unitCost.text, '1500.00');
    });

    test('switching currency resets the rate and prefills the official one once', () {
      final PurchaseInvoiceFormController controller = PurchaseInvoiceFormController(
        initialSupplierId: 'sup-1',
      );
      addTearDown(controller.dispose);

      controller.selectCurrency('USD', 'SYP');
      expect(controller.currency, 'USD');
      expect(controller.fxRate.text, '');
      controller.syncOfficialRate(currency: 'USD', officialRate: '12500');
      expect(controller.fxRate.text, '12500');

      // A later rebuild keeps a typed rate.
      controller.fxRate.text = '13000';
      controller.syncOfficialRate(currency: 'USD', officialRate: '12500');
      expect(controller.fxRate.text, '13000');

      controller.selectCurrency('SYP', 'SYP');
      expect(controller.currency, 'SYP');
      expect(controller.fxRate.text, '1');
      expect(controller.rateCurrency, 'SYP');
    });

    test('validates decimals with the contract digit limits', () {
      expect(validatePurchaseDecimal('bad', '0', integerDigits: 10, decimals: 6), 'bad');
      expect(
        validatePurchaseDecimal('bad', '0', integerDigits: 10, decimals: 6, allowZero: true),
        isNull,
      );
      expect(validatePurchaseDecimal('bad', '1.1234567', integerDigits: 10, decimals: 6), 'bad');
      expect(validatePurchaseDecimal('bad', '1.123456', integerDigits: 10, decimals: 6), isNull);
      expect(validatePurchaseDecimal('bad', '12345678901', integerDigits: 10, decimals: 6), 'bad');
      expect(validatePurchaseOptionalAmount('bad', '', decimals: 2), isNull);
      expect(validatePurchaseOptionalAmount('bad', '12.345', decimals: 2), 'bad');
    });

    test('checks a line quantity and allows a zero unit cost', () {
      final PurchaseInvoiceFormController controller = PurchaseInvoiceFormController();
      addTearDown(controller.dispose);
      controller.addItem(
        const Item(
          itemId: 'item-1',
          sku: 'SKU-1',
          name: 'Steel bar',
          type: ItemType.rawMaterial,
          unitCode: 'KG',
          isActive: true,
          version: 1,
        ),
      );

      controller.lines.single.quantity.text = '2.5';
      controller.lines.single.unitCost.text = '0';
      expect(controller.hasValidLines(quantityMessage: 'quantity', costMessage: 'cost'), isTrue);

      controller.lines.single.quantity.text = '0';
      expect(controller.hasValidLines(quantityMessage: 'quantity', costMessage: 'cost'), isFalse);

      controller.lines.single.quantity.text = '2';
      controller.lines.single.unitCost.text = '';
      expect(controller.hasValidLines(quantityMessage: 'quantity', costMessage: 'cost'), isFalse);
    });

    test('builds the write with trimmed optional fields and selected dates', () {
      final PurchaseInvoiceFormController controller = PurchaseInvoiceFormController(
        initialSupplierId: 'sup-1',
        today: DateTime(2026, 2, 1),
      );
      addTearDown(controller.dispose);
      controller
        ..supplierInvoiceNo.text = '  SUP-9  '
        ..fxRate.text = ' 1 '
        ..tax.text = ' '
        ..note.text = '  call first  '
        ..date = DateTime.utc(2026, 2, 2)
        ..due = DateTime.utc(2026, 3, 2)
        ..addItem(
          const Item(
            itemId: 'item-1',
            sku: 'SKU-1',
            name: 'Steel bar',
            type: ItemType.rawMaterial,
            unitCode: 'KG',
            isActive: true,
            version: 1,
          ),
        );
      controller.lines.single
        ..quantity.text = ' 2.500 '
        ..unitCost.text = ' 1500 ';

      final PurchaseInvoiceWrite write = controller.buildWrite(currency: 'SYP');
      expect(write.supplierId, 'sup-1');
      expect(write.supplierInvoiceNo, 'SUP-9');
      expect(write.invoiceDate, BusinessDate(2026, 2, 2));
      expect(write.dueDate, BusinessDate(2026, 3, 2));
      expect(write.currency, 'SYP');
      expect(write.fxRate, '1');
      expect(write.taxAmount, isNull);
      expect(write.note, 'call first');
      expect(write.lines.single.toJson(), <String, Object?>{
        'itemId': 'item-1',
        'quantity': '2.500',
        'unitPrice': '1500',
      });
    });

    test('removing a line disposes its text controllers', () {
      final PurchaseInvoiceFormController controller = PurchaseInvoiceFormController();
      addTearDown(controller.dispose);
      controller.addItem(
        const Item(
          itemId: 'item-1',
          sku: 'SKU-1',
          name: 'Steel bar',
          type: ItemType.rawMaterial,
          unitCode: 'KG',
          isActive: true,
          version: 1,
        ),
      );
      final PurchaseInvoiceLineDraft line = controller.lines.single;
      controller.removeLine(line);

      expect(controller.lines, isEmpty);
    });
  });
}
