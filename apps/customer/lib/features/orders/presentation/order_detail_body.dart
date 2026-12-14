import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatting.dart';
import '../application/order_providers.dart';
import '../domain/customer_order.dart';
import 'order_status_labels.dart';

/// One order's content: its summary, lines, totals and the stock check.
///
/// The screen supplies the loaded order and keeps the auto refresh and the
/// retry; this widget only lays out what the order carries, and reloads the
/// same order when the person pulls to refresh.
class OrderDetailBody extends ConsumerWidget {
  const OrderDetailBody({
    super.key,
    required this.orderId,
    required this.order,
    required this.onOrderAgain,
  });

  final String orderId;
  final CustomerOrder order;
  final VoidCallback onOrderAgain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MoneyScale scale = ref.watch(moneyScaleProvider);
    final MoneyFormatter formatter = ref.watch(moneyFormatterProvider);
    String money(String amount) =>
        '${formatter.format(Money.parse(amount, order.currency, scale))} ${order.currency}';
    final bool delivery = order.deliveryMethod == FulfilmentMethod.delivery;
    final String? rejectReason = order.rejectReason;
    final String? customerNote = order.customerNote;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(orderDetailProvider(orderId));
        await ref.read(orderDetailProvider(orderId).future);
      },
      child: ListView(
        key: const Key('order_detail_scroll'),
        padding: const EdgeInsets.all(BkdSpacing.md),
        physics: const AlwaysScrollableScrollPhysics(),
        children: <Widget>[
          BkdCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(child: Text(order.orderNo, style: theme.textTheme.titleLarge)),
                    const SizedBox(width: BkdSpacing.xs),
                    OrderStatusChip(key: const Key('order_detail_status'), status: order.status),
                  ],
                ),
                const SizedBox(height: BkdSpacing.xs),
                BkdKeyValueRow(label: l10n.orderDetail_placedAt, value: order.orderDate),
                if (order.requestedDeliveryDate != null) ...<Widget>[
                  const SizedBox(height: BkdSpacing.xxs),
                  BkdKeyValueRow(
                    label: l10n.orderDetail_requestedFor,
                    value: order.requestedDeliveryDate!,
                  ),
                ],
                const SizedBox(height: BkdSpacing.xxs),
                BkdKeyValueRow(
                  label: l10n.checkout_method,
                  value: delivery ? l10n.checkout_delivery : l10n.checkout_pickup,
                ),
                if (delivery && order.deliveryAddress != null) ...<Widget>[
                  const SizedBox(height: BkdSpacing.xxs),
                  BkdKeyValueRow(label: l10n.orderDetail_deliveryTo, value: order.deliveryAddress!),
                ],
                if (!delivery) ...<Widget>[
                  const SizedBox(height: BkdSpacing.xxs),
                  BkdKeyValueRow(label: l10n.orderDetail_pickupAt, value: l10n.checkout_pickup),
                ],
              ],
            ),
          ),
          if (order.status == OrderStatus.rejected && rejectReason != null) ...<Widget>[
            const SizedBox(height: BkdSpacing.md),
            _RejectReasonCard(reason: rejectReason),
          ],
          const SizedBox(height: BkdSpacing.md),
          BkdCard(
            child: BkdKeyValueRow(
              label: l10n.orderDetail_reservation,
              value: reservationLabel(l10n, order.reservationStatus),
            ),
          ),
          BkdSectionHeader(title: l10n.orderDetail_timeline),
          BkdCard(child: BkdDocumentTimeline(steps: orderTimeline(l10n, order))),
          BkdSectionHeader(title: l10n.orders_lines),
          BkdCard(
            child: Column(
              children: <Widget>[
                for (var index = 0; index < order.lines.length; index++) ...<Widget>[
                  if (index > 0) const Divider(height: BkdSpacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(order.lines[index].name, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: BkdSpacing.xxs),
                      BkdKeyValueRow(
                        label:
                            '${formatter.formatQuantity(Quantity.fromJson(order.lines[index].quantity))} × '
                            '${money(order.lines[index].unitPrice)}',
                        value: money(order.lines[index].lineTotal),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          BkdSectionHeader(title: l10n.cart_subtotal),
          BkdCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                BkdKeyValueRow(label: l10n.orders_subtotal, value: money(order.subtotal)),
                const SizedBox(height: BkdSpacing.xxs),
                BkdKeyValueRow(label: l10n.orders_discount, value: money(order.discountAmount)),
                const SizedBox(height: BkdSpacing.xxs),
                BkdKeyValueRow(label: l10n.orders_tax, value: money(order.taxAmount)),
                const SizedBox(height: BkdSpacing.xxs),
                BkdKeyValueRow(label: l10n.orders_deliveryFee, value: money(order.deliveryFee)),
                const Divider(height: BkdSpacing.md),
                BkdKeyValueRow(
                  label: l10n.orders_total,
                  value: money(order.total),
                  emphasized: true,
                ),
              ],
            ),
          ),
          if (customerNote != null && customerNote.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: BkdSpacing.md),
            _NoteCard(note: customerNote),
          ],
          if (order.lines.isNotEmpty) ...<Widget>[
            const SizedBox(height: BkdSpacing.lg),
            BkdButton(
              key: const Key('order_again'),
              label: l10n.orderDetail_orderAgain,
              icon: Icons.replay,
              expand: true,
              onPressed: onOrderAgain,
            ),
          ],
          const SizedBox(height: BkdSpacing.lg),
        ],
      ),
    );
  }
}

class _RejectReasonCard extends StatelessWidget {
  const _RejectReasonCard({required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return BkdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.orderDetail_rejectReason,
            style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.error),
          ),
          const SizedBox(height: BkdSpacing.xxs),
          Text(reason, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note});

  final String note;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return BkdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.orderDetail_note, style: theme.textTheme.titleSmall),
          const SizedBox(height: BkdSpacing.xxs),
          Text(note, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
