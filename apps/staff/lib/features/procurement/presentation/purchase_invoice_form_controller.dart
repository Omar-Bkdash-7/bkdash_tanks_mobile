import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter/widgets.dart' show TextEditingController;

import '../../inventory/domain/item.dart';
import '../domain/purchase_invoice.dart';

/// One editable line of the purchase invoice form: an item, a quantity and
/// the unit cost.
final class PurchaseInvoiceLineDraft {
  PurchaseInvoiceLineDraft({
    required this.itemId,
    required this.itemName,
    required this.unitCode,
    String quantity = '1',
    String unitCost = '',
  }) : quantity = TextEditingController(text: quantity),
       unitCost = TextEditingController(text: unitCost);

  factory PurchaseInvoiceLineDraft.of(PurchaseInvoiceLine line) => PurchaseInvoiceLineDraft(
    itemId: line.itemId,
    itemName: line.itemName,
    unitCode: line.unitCode,
    quantity: line.quantity.toApiString(),
    unitCost: line.unitCost,
  );

  final String itemId;
  final String itemName;
  final String unitCode;
  final TextEditingController quantity;
  final TextEditingController unitCost;

  void dispose() {
    quantity.dispose();
    unitCost.dispose();
  }
}

/// A required or optional decimal field as the purchase contract's patterns
/// allow.
///
/// [allowZero] separates a quantity, which must be positive, from a free
/// line's unit cost, which the contract allows to be zero.
String? validatePurchaseDecimal(
  String message,
  String? value, {
  required int integerDigits,
  required int decimals,
  bool allowZero = false,
}) {
  final String text = value?.trim() ?? '';
  if (text.isEmpty) return message;
  if (text.startsWith('-')) return message;
  final RegExp pattern = RegExp('^\\d{1,$integerDigits}(\\.\\d{1,$decimals})?\$');
  if (!pattern.hasMatch(text)) return message;
  if (!allowZero && double.tryParse(text) == 0) return message;
  return null;
}

/// An optional non-negative amount of at most 15 integer digits.
String? validatePurchaseOptionalAmount(String message, String? value, {required int decimals}) {
  final String text = value?.trim() ?? '';
  if (text.isEmpty) return null;
  final RegExp pattern = RegExp('^\\d{1,15}(\\.\\d{1,$decimals})?\$');
  return pattern.hasMatch(text) ? null : message;
}

/// The state, validation and draft building of the purchase invoice form.
///
/// The screen keeps the widgets and navigation; this controller owns the text
/// controllers, the selected values and the conversion to
/// [PurchaseInvoiceWrite], so the rules can be tested without pumping a widget.
final class PurchaseInvoiceFormController {
  PurchaseInvoiceFormController({
    PurchaseInvoice? invoice,
    String? initialSupplierId,
    DateTime? today,
  }) : invoice = invoice,
       supplierId = invoice?.supplierId ?? initialSupplierId,
       supplierInvoiceNo = TextEditingController(text: invoice?.supplierInvoiceNo),
       fxRate = TextEditingController(text: invoice?.fxRate ?? ''),
       tax = TextEditingController(text: invoice?.taxAmount),
       note = TextEditingController(text: invoice?.note),
       currency = invoice?.currency,
       date = invoice == null
           ? (today == null ? DateTime.now() : BusinessDate.fromDateTime(today).asUtcInstant)
           : invoice.invoiceDate.asUtcInstant,
       due = invoice?.dueDate?.asUtcInstant,
       lines = <PurchaseInvoiceLineDraft>[
         for (final line in invoice?.lines ?? const <PurchaseInvoiceLine>[])
           PurchaseInvoiceLineDraft.of(line),
       ];

  /// The draft being edited; null on the create form.
  final PurchaseInvoice? invoice;

  final TextEditingController supplierInvoiceNo;
  final TextEditingController fxRate;
  final TextEditingController tax;
  final TextEditingController note;
  final List<PurchaseInvoiceLineDraft> lines;

  String? supplierId;
  String? supplierName;
  String? currency;
  String? rateCurrency;
  DateTime date;
  DateTime? due;

  bool get isEdit => invoice != null;

  void setSupplier(String id, String name) {
    supplierId = id;
    supplierName = name;
  }

  void selectCurrency(String value, String baseCurrency) {
    if (value == currency) return;
    currency = value;
    rateCurrency = null;
    fxRate.text = value == baseCurrency ? '1' : '';
    if (value == baseCurrency) rateCurrency = value;
  }

  /// Prefills the official rate once per currency, and again if the official
  /// rates arrive after the currency was picked. A typed rate is kept.
  void syncOfficialRate({required String currency, required String? officialRate}) {
    if (rateCurrency == currency || officialRate == null || fxRate.text.trim().isNotEmpty) {
      return;
    }
    fxRate.text = officialRate;
    rateCurrency = currency;
  }

  void addItem(Item item) {
    lines.add(
      PurchaseInvoiceLineDraft(itemId: item.itemId, itemName: item.name, unitCode: item.unitCode),
    );
  }

  void removeLine(PurchaseInvoiceLineDraft line) {
    lines.remove(line);
    line.dispose();
  }

  String? validateFxRate(String message, String? value) =>
      validatePurchaseDecimal(message, value, integerDigits: 10, decimals: 6);

  String? validateTax(String message, String? value) =>
      validatePurchaseOptionalAmount(message, value, decimals: 2);

  bool hasValidLines({required String quantityMessage, required String costMessage}) {
    for (final PurchaseInvoiceLineDraft line in lines) {
      if (validatePurchaseDecimal(
                quantityMessage,
                line.quantity.text,
                integerDigits: 15,
                decimals: 3,
              ) !=
              null ||
          validatePurchaseDecimal(
                costMessage,
                line.unitCost.text,
                integerDigits: 10,
                decimals: 6,
                allowZero: true,
              ) !=
              null) {
        return false;
      }
    }
    return true;
  }

  /// Builds the draft the form currently holds for [currency].
  PurchaseInvoiceWrite buildWrite({required String currency}) {
    final String taxText = tax.text.trim();
    final String noteText = note.text.trim();
    final String supplierInvoiceNoText = supplierInvoiceNo.text.trim();
    return PurchaseInvoiceWrite(
      supplierId: supplierId!,
      invoiceDate: BusinessDate.fromDateTime(date),
      dueDate: due == null ? null : BusinessDate.fromDateTime(due!),
      currency: currency,
      fxRate: fxRate.text.trim(),
      taxAmount: taxText.isEmpty ? null : taxText,
      note: noteText.isEmpty ? null : noteText,
      supplierInvoiceNo: supplierInvoiceNoText.isEmpty ? null : supplierInvoiceNoText,
      lines: <PurchaseInvoiceLineInput>[
        for (final PurchaseInvoiceLineDraft line in lines)
          PurchaseInvoiceLineInput(
            itemId: line.itemId,
            quantity: line.quantity.text.trim(),
            unitCost: line.unitCost.text.trim(),
          ),
      ],
    );
  }

  void dispose() {
    for (final PurchaseInvoiceLineDraft line in lines) {
      line.dispose();
    }
    supplierInvoiceNo.dispose();
    fxRate.dispose();
    tax.dispose();
    note.dispose();
  }
}
