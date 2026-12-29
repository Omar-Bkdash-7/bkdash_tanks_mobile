import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/failure_messages.dart';
import '../../../app/routes.dart';
import '../../cart/application/cart_controller.dart';
import '../application/auto_refresh.dart';
import '../application/order_providers.dart';
import '../application/reorder_service.dart';
import '../domain/customer_order.dart';
import 'order_detail_body.dart';
import 'reorder_sheet.dart';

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
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _arm(ref.read(orderDetailProvider(widget.orderId)).value);
    });
  }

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
    ref.listen<AsyncValue<CustomerOrder>>(
      orderDetailProvider(widget.orderId),
      (previous, next) => _arm(next.value),
    );
    final CustomerOrder? order = detail.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.orderDetail_title),
        // After checkout the router replaces the stack with this page, so there
        // is no back arrow and no shell. A close action returns the customer to
        // the orders branch; a detail opened from Orders keeps its back arrow.
        leading: ModalRoute.of(context)?.canPop == true
            ? null
            : IconButton(
                key: const Key('order_detail_close'),
                tooltip: l10n.common_actionClose,
                icon: const Icon(Icons.close),
                onPressed: () => context.go(AppRoutes.orders),
              ),
      ),
      body: order != null
          ? OrderDetailBody(
              orderId: widget.orderId,
              order: order,
              onOrderAgain: () => _orderAgain(context, order),
            )
          : detail.hasError
          ? _errorState(context, l10n, detail)
          : const BkdSkeletonList(itemCount: 5),
    );
  }

  /// A `404` is this screen's not-found state; any other error can be retried.
  Widget _errorState(
    BuildContext context,
    AppLocalizations l10n,
    AsyncValue<CustomerOrder> detail,
  ) {
    final Object error = detail.error!;
    if (error is NotFoundFailure) {
      return BkdEmptyState(
        key: const Key('order_not_found'),
        icon: Icons.receipt_long_outlined,
        title: l10n.orderDetail_notFoundTitle,
        message: l10n.orderDetail_notFoundBody,
        actionLabel: l10n.nav_orders,
        onAction: () => context.go(AppRoutes.orders),
      );
    }

    if (error is NetworkFailure) {
      return BkdOfflineState(onRetry: () => ref.invalidate(orderDetailProvider(widget.orderId)));
    }

    final AppFailure failure = error is AppFailure
        ? error
        : UnknownFailure(cause: error.toString());
    return SingleChildScrollView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      child: BkdErrorState(
        message: failureMessage(l10n, failure),
        supportCode: error is AppFailure ? error.correlationId : null,
        onRetry: () => ref.invalidate(orderDetailProvider(widget.orderId)),
      ),
    );
  }

  Future<void> _orderAgain(BuildContext context, CustomerOrder order) async {
    final l10n = AppLocalizations.of(context);
    final ReorderPlan plan;
    try {
      plan = await ref.read(reorderServiceProvider).plan(order);
    } on Object catch (error) {
      // The service maps its failures; this guard keeps an unexpected error
      // from leaving the tap unhandled on the detail screen.
      if (!mounted || !context.mounted) return;
      BkdSnackBars.error(
        context,
        failureMessage(l10n, error is AppFailure ? error : UnknownFailure(cause: error.toString())),
      );
      return;
    }
    if (!mounted || !context.mounted) return;

    if (plan.failure != null) {
      BkdSnackBars.error(context, failureMessage(l10n, plan.failure!));
      return;
    }

    final bool? confirmed = await showBkdBottomSheet<bool>(
      context: context,
      builder: (sheetContext) => ReorderSheet(plan: plan, currency: order.currency),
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
