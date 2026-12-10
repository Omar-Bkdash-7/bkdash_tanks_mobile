import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';

import '../domain/sales_order.dart';

/// The words an order's status, source, reservation and actions wear.
///
/// They live in one place so the list, the detail and the dialogs cannot name
/// the same state differently.
String orderStatusLabel(AppLocalizations l10n, OrderStatus status) => switch (status) {
  OrderStatus.draft => l10n.orders_statusDraft,
  OrderStatus.requested => l10n.orders_statusRequested,
  OrderStatus.confirmed => l10n.orders_statusConfirmed,
  OrderStatus.partiallyInvoiced => l10n.orders_statusPartiallyInvoiced,
  OrderStatus.invoiced => l10n.orders_statusInvoiced,
  OrderStatus.cancelled => l10n.orders_statusCancelled,
  OrderStatus.rejected => l10n.orders_statusRejected,
};

/// A requested order is the one staff must answer; a rejected one is a warning.
BkdTone orderStatusTone(OrderStatus status) => switch (status) {
  OrderStatus.draft => BkdTone.neutral,
  OrderStatus.requested => BkdTone.warning,
  OrderStatus.confirmed => BkdTone.success,
  OrderStatus.partiallyInvoiced => BkdTone.info,
  OrderStatus.invoiced => BkdTone.success,
  OrderStatus.cancelled => BkdTone.neutral,
  OrderStatus.rejected => BkdTone.danger,
};

String orderSourceLabel(AppLocalizations l10n, OrderSource source) => switch (source) {
  OrderSource.staff => l10n.orders_sourceStaff,
  OrderSource.customerApp => l10n.orders_sourceCustomerApp,
};

/// The reservation in plain language (design/03).
String reservationLabel(AppLocalizations l10n, ReservationStatus status) => switch (status) {
  ReservationStatus.notRequired => l10n.orders_reservationNotRequired,
  ReservationStatus.pending => l10n.orders_reservationPending,
  ReservationStatus.applied => l10n.orders_reservationApplied,
  ReservationStatus.failed => l10n.orders_reservationFailed,
};

/// What to do about a failed reservation; null for every other state.
String? reservationHint(AppLocalizations l10n, ReservationStatus status) =>
    status == ReservationStatus.failed ? l10n.orders_reservationFailedHint : null;

String orderActionLabel(AppLocalizations l10n, OrderAction action) => switch (action) {
  OrderAction.confirm => l10n.orders_confirm,
  OrderAction.reject => l10n.orders_reject,
  OrderAction.cancel => l10n.orders_cancel,
};

String deliveryMethodLabel(AppLocalizations l10n, DeliveryMethod method) => switch (method) {
  DeliveryMethod.pickup => l10n.orders_pickup,
  DeliveryMethod.delivery => l10n.orders_deliver,
};
