import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';

import '../domain/purchase_invoice.dart';
import '../domain/supplier_payment.dart';

/// The label of one purchase invoice state.
String purchaseStatusLabel(AppLocalizations l10n, PurchaseInvoiceStatus status) => switch (status) {
  PurchaseInvoiceStatus.draft => l10n.purchase_statusDraft,
  PurchaseInvoiceStatus.confirmed => l10n.purchase_statusConfirmed,
  PurchaseInvoiceStatus.cancelled => l10n.purchase_statusCancelled,
};

BkdTone purchaseStatusTone(PurchaseInvoiceStatus status) => switch (status) {
  PurchaseInvoiceStatus.draft => BkdTone.neutral,
  PurchaseInvoiceStatus.confirmed => BkdTone.success,
  PurchaseInvoiceStatus.cancelled => BkdTone.danger,
};

/// The label of the stock posting behind a confirmed invoice.
String purchaseInventoryLabel(AppLocalizations l10n, PurchaseInventoryStatus status) =>
    switch (status) {
      PurchaseInventoryStatus.notRequired => l10n.purchase_inventoryNotRequired,
      PurchaseInventoryStatus.pending => l10n.purchase_inventoryPending,
      PurchaseInventoryStatus.applied => l10n.purchase_inventoryApplied,
      PurchaseInventoryStatus.failed => l10n.purchase_inventoryFailed,
    };

BkdTone purchaseInventoryTone(PurchaseInventoryStatus status) => switch (status) {
  PurchaseInventoryStatus.notRequired => BkdTone.neutral,
  PurchaseInventoryStatus.pending => BkdTone.processing,
  PurchaseInventoryStatus.applied => BkdTone.success,
  PurchaseInventoryStatus.failed => BkdTone.danger,
};

/// The label of how much of a purchase invoice is paid.
String purchasePaymentLabel(AppLocalizations l10n, PurchasePaymentStatus status) =>
    switch (status) {
      PurchasePaymentStatus.unpaid => l10n.purchase_paymentUnpaid,
      PurchasePaymentStatus.partial => l10n.purchase_paymentPartial,
      PurchasePaymentStatus.paid => l10n.purchase_paymentPaid,
    };

BkdTone purchasePaymentTone(PurchasePaymentStatus status) => switch (status) {
  PurchasePaymentStatus.unpaid => BkdTone.warning,
  PurchasePaymentStatus.partial => BkdTone.processing,
  PurchasePaymentStatus.paid => BkdTone.success,
};

/// The label of a supplier payment's state.
String supplierPaymentStatusLabel(AppLocalizations l10n, SupplierPaymentStatus status) =>
    switch (status) {
      SupplierPaymentStatus.confirmed => l10n.supplierPayments_statusConfirmed,
      SupplierPaymentStatus.voided => l10n.supplierPayments_statusVoided,
    };

BkdTone supplierPaymentStatusTone(SupplierPaymentStatus status) => switch (status) {
  SupplierPaymentStatus.confirmed => BkdTone.success,
  SupplierPaymentStatus.voided => BkdTone.danger,
};

/// The label of a supplier payment's method.
String supplierPaymentMethodLabel(AppLocalizations l10n, SupplierPaymentMethod method) =>
    switch (method) {
      SupplierPaymentMethod.cash => l10n.supplierPayments_methodCash,
      SupplierPaymentMethod.bankTransfer => l10n.supplierPayments_methodBankTransfer,
      SupplierPaymentMethod.other => l10n.supplierPayments_methodOther,
    };
