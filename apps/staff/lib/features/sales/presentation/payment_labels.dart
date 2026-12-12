import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';

import '../domain/payment.dart';

/// The localised receipt status.
String paymentStatusLabel(AppLocalizations l10n, PaymentStatus status) => switch (status) {
  PaymentStatus.confirmed => l10n.payments_statusConfirmed,
  PaymentStatus.voided => l10n.payments_statusVoided,
};

/// The chip tone of a receipt status: a voided receipt reads as cancelled.
BkdTone paymentStatusTone(PaymentStatus status) => switch (status) {
  PaymentStatus.confirmed => BkdTone.success,
  PaymentStatus.voided => BkdTone.neutral,
};

/// The localised tender method.
String paymentMethodLabel(AppLocalizations l10n, PaymentMethod method) => switch (method) {
  PaymentMethod.cash => l10n.payments_methodCash,
  PaymentMethod.bankTransfer => l10n.payments_methodBankTransfer,
  PaymentMethod.other => l10n.payments_methodOther,
};
