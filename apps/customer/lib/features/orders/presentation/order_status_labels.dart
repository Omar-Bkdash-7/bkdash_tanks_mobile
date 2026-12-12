import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../domain/customer_order.dart';

/// The localized label of one order status.
String orderStatusLabel(AppLocalizations l10n, OrderStatus status) => switch (status) {
  OrderStatus.draft => l10n.orders_statusDraft,
  OrderStatus.requested => l10n.orders_statusRequested,
  OrderStatus.confirmed => l10n.orders_statusConfirmed,
  OrderStatus.partiallyInvoiced => l10n.orders_statusPartiallyInvoiced,
  OrderStatus.invoiced => l10n.orders_statusInvoiced,
  OrderStatus.rejected => l10n.orders_statusRejected,
  OrderStatus.cancelled => l10n.orders_statusCancelled,
  OrderStatus.unknown => l10n.orders_statusRequested,
};

/// The design system's tone for a status: one mapping for chips and timeline.
BkdDocumentStatus documentStatusOf(OrderStatus status) => switch (status) {
  OrderStatus.draft => BkdDocumentStatus.draft,
  OrderStatus.requested => BkdDocumentStatus.pending,
  OrderStatus.confirmed => BkdDocumentStatus.approved,
  OrderStatus.partiallyInvoiced => BkdDocumentStatus.processing,
  OrderStatus.invoiced => BkdDocumentStatus.completed,
  OrderStatus.rejected => BkdDocumentStatus.rejected,
  OrderStatus.cancelled => BkdDocumentStatus.cancelled,
  OrderStatus.unknown => BkdDocumentStatus.pending,
};

/// A status pill: colour, icon and text together, never colour alone.
class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BkdStatusChip.forStatus(documentStatusOf(status), label: orderStatusLabel(l10n, status));
  }
}

/// The customer-facing sentence for the asynchronous stock reservation.
///
/// design/03: `FAILED` is not an error the person can fix; it is "we will
/// contact you about availability", and the app never promises stock.
String reservationLabel(AppLocalizations l10n, ReservationStatus status) => switch (status) {
  ReservationStatus.notRequired => l10n.orderDetail_reservationNotRequired,
  ReservationStatus.pending => l10n.orderDetail_reservationPending,
  ReservationStatus.applied => l10n.orderDetail_reservationApplied,
  ReservationStatus.failed => l10n.orderDetail_reservationFailed,
  ReservationStatus.unknown => l10n.orderDetail_reservationNotRequired,
};

/// The timeline steps of one order.
///
/// A rejected or cancelled order keeps only the steps it actually reached: the
/// terminal step replaces the rest instead of showing a future the order will
/// never have.
List<BkdTimelineStep> orderTimeline(AppLocalizations l10n, CustomerOrder order) {
  final String placed = order.orderDate;
  if (order.status == OrderStatus.rejected || order.status == OrderStatus.cancelled) {
    final bool rejected = order.status == OrderStatus.rejected;
    return <BkdTimelineStep>[
      BkdTimelineStep(
        label: l10n.orderDetail_timelineRequested,
        timestamp: placed,
        state: BkdTimelineStepState.done,
      ),
      BkdTimelineStep(
        label: rejected ? l10n.orderDetail_timelineRejected : l10n.orderDetail_timelineCancelled,
        state: BkdTimelineStepState.current,
      ),
    ];
  }

  final List<OrderStatus> ladder = <OrderStatus>[
    OrderStatus.requested,
    OrderStatus.confirmed,
    OrderStatus.partiallyInvoiced,
    OrderStatus.invoiced,
  ];
  final int reached = ladder.indexOf(order.status);
  return <BkdTimelineStep>[
    for (var index = 0; index < ladder.length; index++)
      BkdTimelineStep(
        label: switch (ladder[index]) {
          OrderStatus.requested => l10n.orderDetail_timelineRequested,
          OrderStatus.confirmed => l10n.orderDetail_timelineConfirmed,
          OrderStatus.partiallyInvoiced => l10n.orderDetail_timelinePartiallyInvoiced,
          _ => l10n.orderDetail_timelineInvoiced,
        },
        timestamp: index == 0 ? placed : null,
        state: index < reached
            ? BkdTimelineStepState.done
            : index == reached
            ? BkdTimelineStepState.current
            : BkdTimelineStepState.pending,
      ),
  ];
}
