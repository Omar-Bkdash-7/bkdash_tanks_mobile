import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';

import '../domain/customer.dart';

/// The words a customer's kind and status wear on the list and the detail.
///
/// They live in one place so a row, a filter chip and the detail page cannot
/// name the same status differently.
String customerTypeLabel(AppLocalizations l10n, CustomerType type) => switch (type) {
  CustomerType.wholesale => l10n.customers_typeWholesale,
  CustomerType.retail => l10n.customers_typeRetail,
  CustomerType.walkIn => l10n.customers_typeWalkIn,
};

String customerStatusLabel(AppLocalizations l10n, CustomerStatus status) => switch (status) {
  CustomerStatus.pendingApproval => l10n.customers_statusPending,
  CustomerStatus.active => l10n.customers_statusActive,
  CustomerStatus.blocked => l10n.customers_statusBlocked,
  CustomerStatus.merged => l10n.customers_statusMerged,
};

/// The tone of a status chip: pending is a task, blocked is a warning.
BkdTone customerStatusTone(CustomerStatus status) => switch (status) {
  CustomerStatus.pendingApproval => BkdTone.warning,
  CustomerStatus.active => BkdTone.success,
  CustomerStatus.blocked => BkdTone.danger,
  CustomerStatus.merged => BkdTone.neutral,
};
