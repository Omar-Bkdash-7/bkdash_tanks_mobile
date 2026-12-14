import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../inventory/application/paged_list.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../sales/presentation/amount_text.dart';
import '../application/purchase_invoices_controller.dart';
import '../domain/purchase_invoice.dart';
import 'purchase_labels.dart';

/// The purchase invoices of S5.2, all of them or one supplier's.
class PurchaseInvoicesScreen extends ConsumerStatefulWidget {
  const PurchaseInvoicesScreen({super.key, this.supplierId});

  /// The supplier a detail screen filtered to, when it did.
  final String? supplierId;

  @override
  ConsumerState<PurchaseInvoicesScreen> createState() => _PurchaseInvoicesScreenState();
}

class _PurchaseInvoicesScreenState extends ConsumerState<PurchaseInvoicesScreen> {
  @override
  void initState() {
    super.initState();
    _applyScopeSoon();
  }

  @override
  void didUpdateWidget(covariant PurchaseInvoicesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.supplierId != oldWidget.supplierId) _applyScopeSoon();
  }

  /// Riverpod forbids touching a provider in initState, and the controller
  /// folds the scope into the first read when that read is still queued.
  void _applyScopeSoon() {
    Future<void>.microtask(() {
      if (!mounted) return;
      ref.read(purchaseInvoicesControllerProvider.notifier).applySupplier(widget.supplierId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final PagedState<PurchaseInvoice, PurchaseInvoicesQuery> state = ref.watch(
      purchaseInvoicesControllerProvider,
    );
    final PurchaseInvoicesController controller = ref.read(
      purchaseInvoicesControllerProvider.notifier,
    );
    final bool canWrite = permissions?.can(Permission.procurementWrite) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.procurement_invoices)),
      floatingActionButton: canWrite
          ? FloatingActionButton.extended(
              key: const Key('purchase_new'),
              onPressed: () => context.push(
                Uri(
                  path: AppRoutes.purchaseInvoiceNew,
                  queryParameters: <String, String>{'supplierId': ?widget.supplierId},
                ).toString(),
              ),
              icon: const Icon(Icons.post_add_outlined),
              label: Text(l10n.purchase_new),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BkdPagedList<PurchaseInvoice>(
              items: state.items,
              hasMore: state.hasMore,
              loadingMore: state.loadingMore,
              loadingFirstPage: state.loadingFirstPage,
              forbidden:
                  state.forbidden ||
                  permissions == null ||
                  !permissions.can(Permission.procurementRead),
              errorMessage: state.errorMessage,
              errorSupportCode: state.failure?.correlationId,
              footerError: state.footerErrorMessage,
              onRefresh: controller.refresh,
              onLoadMore: controller.loadMore,
              onRetryLoadMore: controller.loadMore,
              onRetryError: controller.refresh,
              empty: BkdEmptyState(
                title: l10n.purchase_empty,
                message: l10n.purchase_emptyBody,
                icon: Icons.receipt_long_outlined,
              ),
              itemBuilder: (context, invoice) => _InvoiceRow(invoice: invoice),
            ),
          ),
        ),
      ),
    );
  }
}

final class _InvoiceRow extends ConsumerWidget {
  const _InvoiceRow({required this.invoice});

  final PurchaseInvoice invoice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          key: Key('purchase_row_${invoice.invoiceId}'),
          title: invoice.docNo,
          subtitle:
              '${invoice.invoiceDate.iso8601} · '
              '${formatAmountWithCurrency(ref, invoice.total, invoice.currency)}',
          trailing: BkdStatusChip(
            label: purchaseStatusLabel(l10n, invoice.status),
            tone: purchaseStatusTone(invoice.status),
          ),
          onTap: () => context.go(AppRoutes.purchaseInvoice(invoice.invoiceId)),
        ),
      ),
    );
  }
}
