import 'package:bkdash_l10n/bkdash_l10n.dart';

import '../domain/supplier_statement.dart';

/// The label of one supplier ledger entry kind.
String supplierEntryLabel(AppLocalizations l10n, SupplierEntryType type) => switch (type) {
  SupplierEntryType.openingBalance => l10n.suppliers_entryOpeningBalance,
  SupplierEntryType.invoice => l10n.suppliers_entryInvoice,
  SupplierEntryType.invoiceCancel => l10n.suppliers_entryInvoiceCancel,
  SupplierEntryType.payment => l10n.suppliers_entryPayment,
  SupplierEntryType.paymentVoid => l10n.suppliers_entryPaymentVoid,
  SupplierEntryType.adjustment => l10n.suppliers_entryAdjustment,
};
