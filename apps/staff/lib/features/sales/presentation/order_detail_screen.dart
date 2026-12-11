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

/// One order with its lines and the transitions design/03 allows (S2.4).
///
/// Confirm, reject and cancel each carry their own `BkdIdempotentIntent`, so a
/// retry of a failed tap reuses the key of that intent while a finished action
/// starts a new one.
class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<SalesOrder> order = ref.watch(orderProvider(orderId));

    return Scaffold(
      appBar: AppBar(
        title: Text(switch (order) {
          AsyncData<SalesOrder>(:final value) => value.orderNo,
          _ => l10n.orders_title,
        }),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (order) {
              AsyncData<SalesOrder>(:final value) => _Body(order: value),
              AsyncError<SalesOrder>(:final error) => BkdAsyncView<SalesOrder>(
                state: error is ForbiddenFailure
                    ? const BkdAsyncForbidden<SalesOrder>()
                    : BkdAsyncFailure<SalesOrder>(
                        error is AppFailure ? error : const UnknownFailure(),
                        onRetry: () => ref.invalidate(orderProvider(orderId)),
                      ),
                builder: (context, value) => _Body(order: value),
              ),
              _ => const BkdSkeletonList(itemCount: 8),
            },
          ),
        ),
      ),
    );
  }
}

final class _Body extends ConsumerStatefulWidget {
  const _Body({required this.order});

  final SalesOrder order;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  final Map<OrderAction, BkdIdempotentIntent> _intents = <OrderAction, BkdIdempotentIntent>{};

  SalesOrder get _order => widget.order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.salesWrite) ?? false;
    final String? hint = reservationHint(l10n, _order.reservationStatus);

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                '${l10n.orders_customer}: ${_order.customerId}',
                style: theme.textTheme.titleMedium,
              ),
            ),
            BkdStatusChip(
              label: orderStatusLabel(l10n, _order.status),
              tone: orderStatusTone(_order.status),
            ),
          ],
        ),
        const SizedBox(height: BkdSpacing.xxs),
        Text(
          '${_order.orderDate.iso8601} · ${orderSourceLabel(l10n, _order.source)}'
          '${_order.isCustomerApp ? ' · ${l10n.orders_customerAppFlag}' : ''}',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: BkdSpacing.md),
        BkdCard(
          child: Column(
            children: <Widget>[
              BkdKeyValueRow(
                label: l10n.orders_reservation,
                value: reservationLabel(l10n, _order.reservationStatus),
              ),
              BkdKeyValueRow(
                label: l10n.orders_deliveryMethod,
                value: deliveryMethodLabel(l10n, _order.deliveryMethod),
              ),
              if (_order.requestedDeliveryDate != null)
                BkdKeyValueRow(
                  label: l10n.orders_requestedFor,
                  value: _order.requestedDeliveryDate!.iso8601,
                ),
              if (_order.rejectReason != null)
                BkdKeyValueRow(label: l10n.orders_reject, value: _order.rejectReason!),
            ],
          ),
        ),
        if (hint != null) ...<Widget>[
          const SizedBox(height: BkdSpacing.xs),
          BkdCard(
            child: Row(
              children: <Widget>[
                Icon(Icons.warning_amber_rounded, color: theme.colorScheme.error),
                const SizedBox(width: BkdSpacing.xs),
                Expanded(child: Text(hint)),
              ],
            ),
          ),
        ],
        const SizedBox(height: BkdSpacing.lg),
        BkdSectionHeader(title: l10n.orders_lines),
        const SizedBox(height: BkdSpacing.xs),
        for (final line in _order.lines)
          Padding(
            padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
            child: BkdCard(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(line.itemName, style: theme.textTheme.titleSmall),
                        Text(
                          '${line.itemSku} · ${line.quantity.toApiString()} ${line.unitCode}'
                          ' · ${line.unitPrice.toApiString()}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(formatAmountWithCurrency(ref, line.lineTotal, _order.currency)),
                ],
              ),
            ),
          ),
        const SizedBox(height: BkdSpacing.md),
        BkdCard(
          child: Column(
            children: <Widget>[
              BkdKeyValueRow(
                label: l10n.orders_subtotal,
                value: formatAmountWithCurrency(ref, _order.subtotal, _order.currency),
              ),
              BkdKeyValueRow(
                label: l10n.orders_discount,
                value: formatAmountWithCurrency(ref, _order.discountAmount, _order.currency),
              ),
              BkdKeyValueRow(
                label: l10n.orders_tax,
                value: formatAmountWithCurrency(ref, _order.taxAmount, _order.currency),
              ),
              BkdKeyValueRow(
                label: l10n.orders_deliveryFee,
                value: formatAmountWithCurrency(ref, _order.deliveryFee, _order.currency),
              ),
              BkdKeyValueRow(
                label: l10n.orders_total,
                value: formatAmountWithCurrency(ref, _order.total, _order.currency),
              ),
              BkdKeyValueRow(
                label: l10n.orders_totalBase,
                value: formatBaseAmount(ref, _order.totalBase),
              ),
            ],
          ),
        ),
        if (_order.customerNote != null) ...<Widget>[
          const SizedBox(height: BkdSpacing.xs),
          BkdCard(child: Text('${l10n.orders_notes}: ${_order.customerNote}')),
        ],
        if (_order.internalNote != null) ...<Widget>[
          const SizedBox(height: BkdSpacing.xs),
          BkdCard(child: Text('${l10n.orders_internalNote}: ${_order.internalNote}')),
        ],
        if (canWrite && _order.availableActions.isNotEmpty) ...<Widget>[
          const SizedBox(height: BkdSpacing.lg),
          Wrap(
            spacing: BkdSpacing.xs,
            runSpacing: BkdSpacing.xs,
            children: <Widget>[for (final action in _order.availableActions) _actionButton(action)],
          ),
        ],
        if (canWrite &&
            (_order.status == OrderStatus.confirmed ||
                _order.status == OrderStatus.partiallyInvoiced)) ...<Widget>[
          const SizedBox(height: BkdSpacing.md),
          BkdButton(
            key: const Key('order_invoice'),
            label: l10n.invoices_new,
            icon: Icons.note_add_outlined,
            variant: BkdButtonVariant.secondary,
            onPressed: () => context.push(AppRoutes.invoiceFromOrder(_order.orderId)),
          ),
        ],
      ],
    );
  }

  Widget _actionButton(OrderAction action) {
    final l10n = AppLocalizations.of(context);
    final String label = orderActionLabel(l10n, action);
    if (action == OrderAction.confirm) {
      return BkdIdempotentButton(
        key: const Key('order_confirm'),
        label: label,
        icon: Icons.check_circle_outline,
        onSubmit: (key) => _run(
          action,
          () => ref.read(orderWritesProvider).confirm(_order.orderId, idempotencyKey: key),
        ),
      );
    }
    return BkdButton(
      key: Key('order_${action.name}'),
      label: label,
      icon: action == OrderAction.reject ? Icons.block : Icons.cancel_outlined,
      variant: BkdButtonVariant.destructive,
      onPressed: () => _askReasonThenRun(action),
    );
  }

  Future<void> _askReasonThenRun(OrderAction action) async {
    final l10n = AppLocalizations.of(context);
    final String? reason = await showBkdReasonDialog(
      context: context,
      title: action == OrderAction.reject ? l10n.orders_reject : l10n.orders_cancel,
      message: action == OrderAction.reject ? l10n.orders_rejectBody : l10n.orders_cancelBody,
      confirmLabel: orderActionLabel(l10n, action),
    );
    if (reason == null || !mounted) return;

    final BkdIdempotentIntent intent = _intents.putIfAbsent(action, BkdIdempotentIntent.new);
    await _run(action, () async {
      return intent.run((key) async {
        final OrderWrites writes = ref.read(orderWritesProvider);
        return action == OrderAction.reject
            ? writes.reject(_order.orderId, reason: reason, idempotencyKey: key)
            : writes.cancel(_order.orderId, reason: reason, idempotencyKey: key);
      });
    });
  }

  /// Runs one transition, then reports the server's own message on a failure.
  Future<void> _run(OrderAction action, Future<SalesOrder> Function() run) async {
    final l10n = AppLocalizations.of(context);
    try {
      await run();
      if (!mounted) return;
      BkdSnackBars.success(context, switch (action) {
        OrderAction.confirm => l10n.orders_confirmed,
        OrderAction.reject => l10n.orders_rejected,
        OrderAction.cancel => l10n.orders_cancelled,
      });
    } on Object catch (error) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        error is AppFailure && error.message != null ? error.message! : l10n.error_unexpected,
      );
      rethrow;
    }
  }
}
