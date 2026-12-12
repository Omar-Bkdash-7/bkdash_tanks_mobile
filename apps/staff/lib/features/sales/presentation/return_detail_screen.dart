import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/returns_controller.dart';
import '../domain/sales_return.dart';
import 'amount_text.dart';
import 'return_labels.dart';

/// One return with its lines and its stock state (S3.4).
///
/// A `FAILED` restock offers the retry the contract has; the same key is
/// reused, so a retry cannot restock twice.
class ReturnDetailScreen extends ConsumerWidget {
  const ReturnDetailScreen({super.key, required this.returnId});

  final String returnId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<SalesReturn> salesReturn = ref.watch(salesReturnProvider(returnId));

    return Scaffold(
      appBar: AppBar(
        title: Text(switch (salesReturn) {
          AsyncData<SalesReturn>(:final value) => value.returnNo,
          _ => l10n.returns_detailTitle,
        }),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (salesReturn) {
              AsyncData<SalesReturn>(:final value) => _Body(salesReturn: value),
              AsyncError<SalesReturn>(:final error) => BkdAsyncView<SalesReturn>(
                state: error is ForbiddenFailure
                    ? const BkdAsyncForbidden<SalesReturn>()
                    : BkdAsyncFailure<SalesReturn>(
                        error is AppFailure ? error : const UnknownFailure(),
                        onRetry: () => ref.invalidate(salesReturnProvider(returnId)),
                      ),
                builder: (context, value) => _Body(salesReturn: value),
              ),
              _ => const BkdSkeletonList(itemCount: 8),
            },
          ),
        ),
      ),
    );
  }
}

final class _Body extends ConsumerWidget {
  const _Body({required this.salesReturn});

  final SalesReturn salesReturn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.salesWrite) ?? false;

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        Text(salesReturn.returnNo, style: theme.textTheme.headlineSmall),
        const SizedBox(height: BkdSpacing.xxs),
        Text(
          '${salesReturn.returnDate.iso8601} · ${salesReturn.invoiceId}',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: BkdSpacing.sm),
        Wrap(
          spacing: BkdSpacing.xxs,
          runSpacing: BkdSpacing.xxs,
          children: <Widget>[
            BkdStatusChip(
              label: returnStatusLabel(l10n, salesReturn.status),
              tone: returnStatusTone(salesReturn.status),
            ),
            BkdStatusChip(
              label: returnInventoryLabel(l10n, salesReturn.inventoryStatus),
              tone: returnInventoryTone(salesReturn.inventoryStatus),
            ),
          ],
        ),
        if (salesReturn.inventoryStatus == ReturnInventoryStatus.failed) ...<Widget>[
          const SizedBox(height: BkdSpacing.sm),
          BkdCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.returns_inventoryFailedBody),
                const SizedBox(height: BkdSpacing.xxs),
                Text(l10n.returns_retryHint, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
        const SizedBox(height: BkdSpacing.md),
        BkdCard(
          child: Column(
            children: <Widget>[
              BkdKeyValueRow(label: l10n.returns_reason, value: salesReturn.reason),
              BkdKeyValueRow(label: l10n.returns_currency, value: salesReturn.currency),
              BkdKeyValueRow(label: l10n.payments_rate, value: salesReturn.fxRate),
              BkdKeyValueRow(
                label: l10n.returns_total,
                value: formatAmountWithCurrency(ref, salesReturn.total, salesReturn.currency),
                emphasized: true,
              ),
              BkdKeyValueRow(
                label: l10n.returns_totalBase,
                value: formatBaseAmount(ref, salesReturn.totalBase),
              ),
            ],
          ),
        ),
        const SizedBox(height: BkdSpacing.xs),
        BkdButton(
          key: const Key('return_open_invoice'),
          label: l10n.returns_openInvoice,
          icon: Icons.receipt_long_outlined,
          variant: BkdButtonVariant.secondary,
          onPressed: () => context.go(AppRoutes.invoice(salesReturn.invoiceId)),
        ),
        const SizedBox(height: BkdSpacing.lg),
        BkdSectionHeader(title: l10n.returns_lines),
        const SizedBox(height: BkdSpacing.xs),
        for (final line in salesReturn.lines)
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
                          '${line.itemSku} · ${line.quantity.toApiString()}'
                          ' · ${returnConditionLabel(l10n, line.condition)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(formatAmountWithCurrency(ref, line.lineTotal, salesReturn.currency)),
                ],
              ),
            ),
          ),
        if (canWrite && salesReturn.canRetry) ...<Widget>[
          const SizedBox(height: BkdSpacing.md),
          _RetryButton(salesReturn: salesReturn),
        ],
      ],
    );
  }
}

/// The restock retry of S3.4: one key per intent, so a second tap cannot
/// restock twice.
final class _RetryButton extends ConsumerStatefulWidget {
  const _RetryButton({required this.salesReturn});

  final SalesReturn salesReturn;

  @override
  ConsumerState<_RetryButton> createState() => _RetryButtonState();
}

class _RetryButtonState extends ConsumerState<_RetryButton> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BkdIdempotentButton(
      key: const Key('return_retry'),
      label: l10n.returns_retry,
      icon: Icons.refresh,
      expand: true,
      onSubmit: _retry,
    );
  }

  Future<void> _retry(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref
          .read(returnWritesProvider)
          .retry(widget.salesReturn.returnId, idempotencyKey: idempotencyKey);
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.returns_retried);
    } on Object catch (error) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        error is AppFailure ? ErrorMessageResolver(l10n).forFailure(error) : l10n.error_unexpected,
      );
      rethrow;
    }
  }
}
