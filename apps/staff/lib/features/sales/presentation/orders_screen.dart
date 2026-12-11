import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/orders_controller.dart';
import '../domain/sales_order.dart';
import 'amount_text.dart';
import 'order_labels.dart';

/// The orders list of design/03 (S2.4): search, the status and source chips,
/// and the customer-app rows the queue points at.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key, this.customerId});

  /// The customer a `/sales/orders?customerId=` deep link named.
  final String? customerId;

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  late final TextEditingController _search = TextEditingController(
    text: ref.read(ordersControllerProvider).query.search,
  );

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      if (!mounted) return;
      ref.read(ordersControllerProvider.notifier).applyCustomer(widget.customerId);
    });
  }

  @override
  void didUpdateWidget(covariant OrdersScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.customerId != oldWidget.customerId) {
      Future<void>.microtask(() {
        if (!mounted) return;
        ref.read(ordersControllerProvider.notifier).applyCustomer(widget.customerId);
      });
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final OrdersState state = ref.watch(ordersControllerProvider);
    final OrdersController controller = ref.read(ordersControllerProvider.notifier);
    final bool canWrite = permissions?.can(Permission.salesWrite) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.orders_title)),
      floatingActionButton: canWrite
          ? FloatingActionButton.extended(
              key: const Key('order_new'),
              onPressed: () => context.push(AppRoutes.orderNew),
              icon: const Icon(Icons.add),
              label: Text(l10n.orders_new),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BkdPagedList<SalesOrder>(
              items: state.items,
              hasMore: state.hasMore,
              loadingMore: state.loadingMore,
              loadingFirstPage: state.loadingFirstPage,
              forbidden:
                  state.forbidden || permissions == null || !permissions.can(Permission.salesRead),
              errorMessage: state.errorMessage,
              errorSupportCode: state.failure?.correlationId,
              footerError: state.footerErrorMessage,
              searchController: _search,
              searchHint: l10n.orders_searchHint,
              onSearchChanged: controller.search,
              filters: <BkdFilterOption>[
                BkdFilterOption(id: 'status:REQUESTED', label: l10n.orders_statusRequested),
                BkdFilterOption(id: 'status:DRAFT', label: l10n.orders_statusDraft),
                BkdFilterOption(id: 'status:CONFIRMED', label: l10n.orders_statusConfirmed),
                BkdFilterOption(id: 'status:CANCELLED', label: l10n.orders_statusCancelled),
                BkdFilterOption(id: 'source:CUSTOMER_APP', label: l10n.orders_sourceCustomerApp),
                BkdFilterOption(id: 'source:STAFF', label: l10n.orders_sourceStaff),
              ],
              selectedFilters: _selected(state.query),
              onFiltersChanged: controller.applyFilters,
              onRefresh: controller.refresh,
              onLoadMore: controller.loadMore,
              onRetryLoadMore: controller.loadMore,
              onRetryError: controller.refresh,
              empty: BkdEmptyState(
                title: l10n.orders_empty,
                message: l10n.orders_emptyBody,
                icon: Icons.receipt_long_outlined,
              ),
              itemBuilder: (context, order) => _OrderRow(order: order),
            ),
          ),
        ),
      ),
    );
  }

  Set<String> _selected(OrdersQuery query) => <String>{
    if (query.status != null) 'status:${query.status!.wireName}',
    if (query.source != null) 'source:${query.source!.wireName}',
  };
}

final class _OrderRow extends ConsumerWidget {
  const _OrderRow({required this.order});

  final SalesOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          title: order.orderNo,
          subtitle:
              '${order.orderDate.iso8601} · '
              '${formatAmountWithCurrency(ref, order.total, order.currency)}'
              '${order.isCustomerApp ? ' · ${l10n.orders_customerAppFlag}' : ''}',
          trailing: BkdStatusChip(
            label: orderStatusLabel(l10n, order.status),
            tone: orderStatusTone(order.status),
          ),
          onTap: () => context.go(AppRoutes.order(order.orderId)),
        ),
      ),
    );
  }
}
