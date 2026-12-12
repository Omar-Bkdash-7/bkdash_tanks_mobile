import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatting.dart';
import '../../../app/routes.dart';
import '../../cart/application/cart_controller.dart';
import '../application/auto_refresh.dart';
import '../application/order_providers.dart';
import '../application/reorder_service.dart';
import '../domain/customer_order.dart';
import 'order_status_labels.dart';

/// One order: its timeline, lines, totals and what the stock check said.
///
/// A non-terminal order re-reads itself every 30 s while this screen is
/// visible; a terminal one does not. Another customer's id is a `404`, which is
/// this screen's not-found state, never a permission error (design/03).
class OrderDetailScreen extends ConsumerStatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  AutoRefresh? _autoRefresh;

  @override
  void dispose() {
    _autoRefresh?.stop();
    super.dispose();
  }

  void _arm(CustomerOrder? order) {
    if (order == null) return;
    if (!order.isTerminal) {
      _autoRefresh ??= AutoRefresh(
        interval: ref.read(ordersAutoRefreshIntervalProvider),
        shouldContinue: () {
          final AsyncValue<CustomerOrder> current = ref.read(orderDetailProvider(widget.orderId));
          return current.value?.isTerminal == false;
        },
        isVisible: () => mounted && (ModalRoute.of(context)?.isCurrent ?? true),
        onTick: () => ref.invalidate(orderDetailProvider(widget.orderId)),
      );
      _autoRefresh!.start();
    } else {
      _autoRefresh?.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<CustomerOrder> detail = ref.watch(orderDetailProvider(widget.orderId));

    final CustomerOrder? order = detail.value;
    if (order != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _arm(order);
      });
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.orderDetail_title)),
      body: order != null
          ? _body(context, order)
          : detail.hasError
          ? (detail.error is NotFoundFailure
                ? BkdEmptyState(
                    key: const Key('order_not_found'),
                    icon: Icons.receipt_long_outlined,
                    title: l10n.orderDetail_notFoundTitle,
                    message: l10n.orderDetail_notFoundBody,
                    actionLabel: l10n.nav_orders,
                    onAction: () => context.go(AppRoutes.orders),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(BkdSpacing.md),
                    child: BkdErrorState(
                      message: ErrorMessageResolver(l10n).forFailure(
                        detail.error! is AppFailure
                            ? detail.error! as AppFailure
                            : UnknownFailure(cause: detail.error.toString()),
                        includeSupportCode: false,
                      ),
                      supportCode: detail.error is AppFailure
                          ? (detail.error! as AppFailure).correlationId
                          : null,
                      onRetry: () => ref.invalidate(orderDetailProvider(widget.orderId)),
                    ),
                  ))
          : const BkdSkeletonList(itemCount: 5),
    );
  }

  Widget _body(BuildContext context, CustomerOrder order) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final MoneyScale scale = ref.watch(moneyScaleProvider);
    final MoneyFormatter formatter = ref.watch(moneyFormatterProvider);
    String money(String amount) =>
        '${formatter.format(Money.parse(amount, order.currency, scale))} ${order.currency}';

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(orderDetailProvider(widget.orderId));
        await ref.read(orderDetailProvider(widget.orderId).future);
      },
      child: ListView(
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
                    OrderStatusChip(status: order.status),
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
                  value: order.deliveryMethod == FulfilmentMethod.delivery
                      ? l10n.checkout_delivery
                      : l10n.checkout_pickup,
                ),
                if (order.deliveryMethod == FulfilmentMethod.delivery &&
                    order.deliveryAddress != null) ...<Widget>[
                  const SizedBox(height: BkdSpacing.xxs),
                  BkdKeyValueRow(label: l10n.orderDetail_deliveryTo, value: order.deliveryAddress!),
                ],
                if (order.deliveryMethod != FulfilmentMethod.delivery) ...<Widget>[
                  const SizedBox(height: BkdSpacing.xxs),
                  BkdKeyValueRow(label: l10n.orderDetail_pickupAt, value: l10n.checkout_pickup),
                ],
              ],
            ),
          ),
          if (order.status == OrderStatus.rejected && order.rejectReason != null) ...<Widget>[
            const SizedBox(height: BkdSpacing.md),
            BkdCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.orderDetail_rejectReason,
                    style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.error),
                  ),
                  const SizedBox(height: BkdSpacing.xxs),
                  Text(order.rejectReason!, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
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
          if (order.customerNote != null && order.customerNote!.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: BkdSpacing.md),
            BkdCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(l10n.orderDetail_note, style: theme.textTheme.titleSmall),
                  const SizedBox(height: BkdSpacing.xxs),
                  Text(order.customerNote!, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
          if (order.lines.isNotEmpty) ...<Widget>[
            const SizedBox(height: BkdSpacing.lg),
            BkdButton(
              key: const Key('order_again'),
              label: l10n.orderDetail_orderAgain,
              icon: Icons.replay,
              expand: true,
              onPressed: () => _orderAgain(context, order),
            ),
          ],
          const SizedBox(height: BkdSpacing.lg),
        ],
      ),
    );
  }

  Future<void> _orderAgain(BuildContext context, CustomerOrder order) async {
    final l10n = AppLocalizations.of(context);
    final ReorderPlan plan = await ref.read(reorderServiceProvider).plan(order);
    if (!mounted || !context.mounted) return;

    if (plan.failure != null) {
      BkdSnackBars.error(
        context,
        ErrorMessageResolver(l10n).forFailure(plan.failure!, includeSupportCode: false),
      );
      return;
    }

    final bool? confirmed = await showBkdBottomSheet<bool>(
      context: context,
      builder: (sheetContext) => _ReorderSheet(plan: plan, currency: order.currency),
    );
    if (confirmed != true || !mounted || !context.mounted) return;

    final notifier = ref.read(cartControllerProvider.notifier);
    var added = 0;
    for (final line in plan.lines) {
      if (notifier.add(line.item, line.quantity)) added++;
    }
    ref.read(cartCurrencyProvider.notifier).select(order.currency);
    BkdSnackBars.success(context, l10n.reorder_added);
    if (added > 0) context.go(AppRoutes.cart);
  }
}

class _ReorderSheet extends ConsumerWidget {
  const _ReorderSheet({required this.plan, required this.currency});

  final ReorderPlan plan;
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final MoneyScale scale = ref.watch(moneyScaleProvider);
    final MoneyFormatter formatter = ref.watch(moneyFormatterProvider);

    return SafeArea(
      top: false,
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(BkdSpacing.md),
        children: <Widget>[
          Text(l10n.reorder_title, style: theme.textTheme.titleLarge),
          const SizedBox(height: BkdSpacing.sm),
          Text(
            l10n.reorder_summary(
              plan.lines.length,
              plan.priceChanges.length,
              plan.unavailable.length,
            ),
          ),
          if (plan.unavailable.isNotEmpty) ...<Widget>[
            const SizedBox(height: BkdSpacing.md),
            Text(l10n.reorder_unavailableTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: BkdSpacing.xxs),
            for (final name in plan.unavailable)
              Text(
                '• $name',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
              ),
          ],
          if (plan.priceChanges.isNotEmpty) ...<Widget>[
            const SizedBox(height: BkdSpacing.md),
            Text(l10n.reorder_priceChangesTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: BkdSpacing.xxs),
            for (final change in plan.priceChanges)
              Text(
                '• ${change.name}: '
                '${formatter.format(Money(change.from.value, currency, scale))} → '
                '${formatter.format(Money(change.to.value, currency, scale))}',
                style: theme.textTheme.bodyMedium,
              ),
          ],
          const SizedBox(height: BkdSpacing.lg),
          BkdButton(
            label: l10n.reorder_add,
            icon: Icons.add_shopping_cart,
            expand: true,
            onPressed: plan.lines.isEmpty ? null : () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: BkdSpacing.xs),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.reorder_cancel),
          ),
          if (plan.lines.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: BkdSpacing.xs),
              child: Text(
                l10n.reorder_nothing,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}
