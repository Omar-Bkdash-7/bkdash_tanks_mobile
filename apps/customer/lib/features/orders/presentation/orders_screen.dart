import 'dart:async';

import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/failure_messages.dart';
import '../../../app/formatting.dart';
import '../../../app/routes.dart';
import '../application/auto_refresh.dart';
import '../application/order_providers.dart';
import '../application/orders_badge_controller.dart';
import '../application/orders_controller.dart';
import '../domain/customer_order.dart';
import 'order_status_labels.dart';
import 'orders_branch_scope.dart';

/// The orders branch: the customer's own orders, filtered by status and paged.
///
/// While the branch is visible and any order is not terminal, the page re-reads
/// itself every 30 s (design/02); the refresh stops as soon as every order is
/// final or the screen is covered.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  AutoRefresh? _autoRefresh;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startAutoRefresh());
  }

  @override
  void dispose() {
    _autoRefresh?.stop();
    super.dispose();
  }

  void _startAutoRefresh() {
    if (!mounted) return;
    _autoRefresh?.stop();
    _autoRefresh = AutoRefresh(
      interval: ref.read(ordersAutoRefreshIntervalProvider),
      shouldContinue: () => ref.read(ordersControllerProvider).hasNonTerminal,
      isVisible: () => mounted && (ModalRoute.of(context)?.isCurrent ?? true),
      onTick: () => ref.read(ordersControllerProvider.notifier).refresh(),
    )..start();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final OrdersState state = ref.watch(ordersControllerProvider);
    final MoneyScale scale = ref.watch(moneyScaleProvider);
    final MoneyFormatter formatter = ref.watch(moneyFormatterProvider);

    // C4.3: a first page that arrives while this branch is the visible one is
    // what the customer is looking at, so its statuses become the seen
    // baseline and clear the badge. A page that is still loading or refreshing
    // is not recorded: the rows are stale, and a failed refresh must not make
    // seen what the customer never met.
    ref.listen<OrdersState>(ordersControllerProvider, (previous, next) {
      if (!OrdersBranchScope.visibleOf(context)) return;
      if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
      if (next.updatedAt == null || next.loadingFirstPage || next.refreshing) return;
      if (next.firstPageFailure != null || next.orders.isEmpty) return;
      unawaited(ref.read(ordersBadgeProvider.notifier).markSeen(next.orders));
    });

    // A new page may bring an order that can still change, and the timer stops
    // itself once every order is final. C5.2: this arming was a post-frame
    // callback scheduled from `build`, so every rebuild queued work; it is now
    // a listener, which runs once per state change and only when there is a
    // reason to poll.
    ref.listen<OrdersState>(ordersControllerProvider, (previous, next) {
      if (!next.hasNonTerminal) return;
      final AutoRefresh? refresh = _autoRefresh;
      if (refresh == null) {
        _startAutoRefresh();
      } else if (!refresh.running) {
        refresh.start();
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.orders_title)),
      body: BkdPagedList<CustomerOrder>(
        key: const Key('orders_list'),
        items: state.orders,
        itemBuilder: (context, order) =>
            _OrderTile(order: order, scale: scale, formatter: formatter),
        separator: const SizedBox(height: BkdSpacing.xs),
        hasMore: state.hasMore,
        loadingMore: state.loadingMore,
        onLoadMore: () => ref.read(ordersControllerProvider.notifier).loadMore(),
        onRetryLoadMore: () => ref.read(ordersControllerProvider.notifier).loadMore(),
        onRefresh: () => ref.read(ordersControllerProvider.notifier).refresh(),
        loadingFirstPage: state.loadingFirstPage,
        filters: <BkdFilterOption>[
          BkdFilterOption(id: 'all', label: l10n.orders_allStatuses),
          BkdFilterOption(id: 'REQUESTED', label: l10n.orders_statusRequested),
          BkdFilterOption(id: 'CONFIRMED', label: l10n.orders_statusConfirmed),
          BkdFilterOption(id: 'PARTIALLY_INVOICED', label: l10n.orders_statusPartiallyInvoiced),
          BkdFilterOption(id: 'INVOICED', label: l10n.orders_statusInvoiced),
          BkdFilterOption(id: 'REJECTED', label: l10n.orders_statusRejected),
          BkdFilterOption(id: 'CANCELLED', label: l10n.orders_statusCancelled),
        ],
        selectedFilters: state.statuses.isEmpty ? <String>{'all'} : state.statuses,
        onFiltersChanged: (selection) {
          final Set<String> current = ref.read(ordersStatusFilterProvider);
          final Set<String> statuses;
          if (selection.contains('all')) {
            // "All" is shown selected while no status is chosen. Tapping a
            // status then keeps only the new statuses; tapping "All" while a
            // status is chosen clears every status.
            statuses = current.isEmpty
                ? selection.where((id) => id != 'all').toSet()
                : const <String>{};
          } else {
            statuses = selection.where((id) => id != 'all').toSet();
          }
          ref.read(ordersStatusFilterProvider.notifier).setAll(statuses);
        },
        empty: BkdEmptyState(
          icon: Icons.receipt_long_outlined,
          title: l10n.orders_empty,
          message: l10n.orders_emptyBody,
          actionLabel: l10n.common_actionRetry,
          onAction: () => ref.read(ordersControllerProvider.notifier).refresh(),
        ),
        errorMessage: state.firstPageFailure == null
            ? null
            : failureMessage(l10n, state.firstPageFailure!),
        errorSupportCode: state.firstPageFailure?.correlationId,
        onRetryError: () => ref.read(ordersControllerProvider.notifier).refresh(),
        footerError: state.footerFailure == null
            ? null
            : failureMessage(l10n, state.footerFailure!),
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order, required this.scale, required this.formatter});

  final CustomerOrder order;
  final MoneyScale scale;
  final MoneyFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return BkdCard(
      key: Key('order_tile_${order.orderId}'),
      onTap: () => context.go(AppRoutes.orderFor(order.orderId)),
      semanticLabel: order.orderNo,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(order.orderNo, style: theme.textTheme.titleMedium)),
              const SizedBox(width: BkdSpacing.xs),
              OrderStatusChip(status: order.status),
            ],
          ),
          const SizedBox(height: BkdSpacing.xs),
          Text(
            order.orderDate,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: BkdSpacing.xs),
          Text(
            '${formatter.format(Money.parse(order.total, order.currency, scale))} ${order.currency}',
            style: BkdTextStyles.of(context).numericMedium,
          ),
          const SizedBox(height: BkdSpacing.xxs),
          Text(
            l10n.orders_lineCount(order.lines.length),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
