import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';

import '../domain/invoice.dart';

/// The words an invoice's status, payment and delivery wear.
String invoiceStatusLabel(AppLocalizations l10n, InvoiceStatus status) => switch (status) {
  InvoiceStatus.draft => l10n.invoices_statusDraft,
  InvoiceStatus.confirming => l10n.invoices_statusConfirming,
  InvoiceStatus.confirmed => l10n.invoices_statusConfirmed,
  InvoiceStatus.rejected => l10n.invoices_statusRejected,
  InvoiceStatus.cancelled => l10n.invoices_statusCancelled,
};

BkdTone invoiceStatusTone(InvoiceStatus status) => switch (status) {
  InvoiceStatus.draft => BkdTone.neutral,
  InvoiceStatus.confirming => BkdTone.warning,
  InvoiceStatus.confirmed => BkdTone.success,
  InvoiceStatus.rejected => BkdTone.danger,
  InvoiceStatus.cancelled => BkdTone.neutral,
};

String invoicePaymentLabel(AppLocalizations l10n, InvoicePaymentStatus status) => switch (status) {
  InvoicePaymentStatus.unpaid => l10n.invoices_paymentUnpaid,
  InvoicePaymentStatus.partial => l10n.invoices_paymentPartial,
  InvoicePaymentStatus.paid => l10n.invoices_paymentPaid,
};

BkdTone invoicePaymentTone(InvoicePaymentStatus status) => switch (status) {
  InvoicePaymentStatus.unpaid => BkdTone.warning,
  InvoicePaymentStatus.partial => BkdTone.info,
  InvoicePaymentStatus.paid => BkdTone.success,
};

String invoiceDeliveryLabel(AppLocalizations l10n, InvoiceDeliveryStatus status) =>
    switch (status) {
      InvoiceDeliveryStatus.notRequired => l10n.invoices_deliveryNotRequired,
      InvoiceDeliveryStatus.pending => l10n.invoices_deliveryPending,
      InvoiceDeliveryStatus.delivered => l10n.invoices_deliveryDelivered,
    };
