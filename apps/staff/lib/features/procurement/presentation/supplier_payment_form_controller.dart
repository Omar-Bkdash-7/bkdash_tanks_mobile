import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter/widgets.dart' show TextEditingController;

import '../domain/supplier_payment.dart';

/// The state, validation and draft building of the supplier payment form.
///
/// The screen keeps the widgets and navigation; this controller owns the text
/// controllers, the selected values and the conversion to
/// [SupplierPaymentWrite], so the rules can be tested without pumping a widget.
final class SupplierPaymentFormController {
  SupplierPaymentFormController({this.supplierId, String? invoiceId}) {
    if (invoiceId != null) {
      allocate = true;
      allocations[invoiceId] = TextEditingController();
    }
  }

  final TextEditingController tenderAmount = TextEditingController();
  final TextEditingController settleAmount = TextEditingController();
  final TextEditingController fxRate = TextEditingController();
  final TextEditingController reference = TextEditingController();
  final TextEditingController note = TextEditingController();

  /// The per-invoice amounts the user typed, by invoice id.
  final Map<String, TextEditingController> allocations = <String, TextEditingController>{};

  String? supplierId;
  String? supplierName;
  String? accountId;
  SupplierPaymentMethod method = SupplierPaymentMethod.cash;
  String? tenderCurrency;
  String? settleCurrency;
  String? rateCurrency;
  DateTime? date;
  bool allocate = false;

  /// The controller for one invoice amount, created on first lookup.
  TextEditingController allocationController(String invoiceId) =>
      allocations.putIfAbsent(invoiceId, TextEditingController.new);

  /// Selects the supplier and returns the allocation controllers retired by a
  /// change of supplier, for the caller to dispose after its rebuild.
  List<TextEditingController> selectSupplier(String id, String name) {
    if (id == supplierId) {
      supplierName = name;
      return const <TextEditingController>[];
    }
    supplierId = id;
    supplierName = name;
    // An allocation names one supplier's invoice, so a different supplier
    // starts with no manually typed amounts.
    final List<TextEditingController> retired = allocations.values.toList(growable: false);
    allocations.clear();
    return retired;
  }

  /// The tender currency the switch shows, falling back to the base currency.
  String resolveTender(List<String> currencies, String baseCurrency) =>
      currencies.contains(tenderCurrency) ? tenderCurrency! : baseCurrency;

  /// The settlement currency, falling back to the tender currency.
  String resolveSettle(List<String> currencies, String tender) =>
      currencies.contains(settleCurrency) ? settleCurrency! : tender;

  /// Switching the tender resets the rate to the new currency's official rate.
  void selectTender(String value, {required String? officialRate}) {
    tenderCurrency = value;
    rateCurrency = officialRate == null ? null : value;
    fxRate.text = officialRate ?? '';
  }

  /// Prefills the official rate once per tender, and again if the official
  /// rates arrive after the currency was picked. A typed rate is kept.
  void syncOfficialRate({required String tender, required String? officialRate}) {
    if (rateCurrency == tender || officialRate == null || fxRate.text.trim().isNotEmpty) {
      return;
    }
    fxRate.text = officialRate;
    rateCurrency = tender;
  }

  /// A required positive amount with at most 15 integer and 2 decimal digits.
  String? validateAmount(String message, String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return message;
    if (!RegExp(r'^\d{1,15}(\.\d{1,2})?$').hasMatch(text)) return message;
    if (double.tryParse(text) == 0) return message;
    return null;
  }

  /// An optional settlement amount; when present it must be greater than zero.
  String? validateOptionalAmount(String message, String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!RegExp(r'^\d{1,15}(\.\d{1,2})?$').hasMatch(text)) return message;
    return double.tryParse(text) == 0 ? message : null;
  }

  /// The contract pins a base tender's rate to 1, or accepts it omitted.
  String? validateFx(
    String message,
    String? value, {
    required String tender,
    required String baseCurrency,
  }) {
    final String text = value?.trim() ?? '';
    if (tender == baseCurrency) {
      if (text.isEmpty) return null;
      return text == '1' ? null : message;
    }
    if (text.isEmpty) return message;
    if (!RegExp(r'^\d{1,10}(\.\d{1,6})?$').hasMatch(text)) return message;
    return double.tryParse(text) == 0 ? message : null;
  }

  /// One optional allocation amount; when present it must be greater than zero.
  String? validateAllocation(String message, String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!RegExp(r'^\d{1,15}(\.\d{1,2})?$').hasMatch(text)) return message;
    return double.tryParse(text) == 0 ? message : null;
  }

  /// True when any typed allocation fails [validateAllocation].
  bool hasInvalidAllocation(String message) {
    if (!allocate) return false;
    for (final TextEditingController amount in allocations.values) {
      if (validateAllocation(message, amount.text) != null) return true;
    }
    return false;
  }

  /// The manual allocations to send while the switch is on; amounts from an
  /// earlier toggle are left out, and an all-empty result sends none.
  List<SupplierPaymentAllocationInput>? selectedAllocations() {
    if (!allocate) return null;
    final List<SupplierPaymentAllocationInput> rows = <SupplierPaymentAllocationInput>[
      for (final MapEntry<String, TextEditingController> entry in allocations.entries)
        if (entry.value.text.trim().isNotEmpty)
          SupplierPaymentAllocationInput(invoiceId: entry.key, amount: entry.value.text.trim()),
    ];
    return rows.isEmpty ? null : rows;
  }

  /// Builds the payment the form currently holds.
  SupplierPaymentWrite buildWrite({
    required String supplierId,
    required String tenderCurrency,
    required String settleCurrency,
    DateTime? today,
  }) {
    final String settle = settleAmount.text.trim();
    final String fx = fxRate.text.trim();
    final String referenceText = reference.text.trim();
    final String noteText = note.text.trim();
    return SupplierPaymentWrite(
      supplierId: supplierId,
      paymentDate: BusinessDate.fromDateTime(date ?? today ?? DateTime.now()),
      tenderCurrency: tenderCurrency,
      tenderAmount: tenderAmount.text.trim(),
      settleCurrency: settleCurrency,
      settleAmount: settle.isEmpty ? null : settle,
      fxRate: fx.isEmpty ? null : fx,
      method: method,
      accountId: accountId,
      reference: referenceText.isEmpty ? null : referenceText,
      note: noteText.isEmpty ? null : noteText,
      allocations: selectedAllocations(),
    );
  }

  void dispose() {
    tenderAmount.dispose();
    settleAmount.dispose();
    fxRate.dispose();
    reference.dispose();
    note.dispose();
    for (final TextEditingController controller in allocations.values) {
      controller.dispose();
    }
    allocations.clear();
  }
}
