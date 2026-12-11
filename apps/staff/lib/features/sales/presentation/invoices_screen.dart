import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/invoices_controller.dart';
import '../domain/invoice.dart';
import 'amount_text.dart';
import 'invoice_labels.dart';

/// The invoices list of design/03 (S2.5): search, the status and payment chips,
/// and the create button.
class InvoicesScreen extends ConsumerStatefulWidget {
  const InvoicesScreen({super.key, this.customerId, this.orderId});

  /// The customer a `/sales/invoices?customerId=` deep link named.
  final String? customerId;

  /// The order a `/sales/invoices?orderId=` deep link named.
  final String? orderId;

  @override
  ConsumerState<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends ConsumerState<InvoicesScreen> {
  late final TextEditingController _search = TextEditingController(
    text: ref.read(invoicesControllerProvider).query.search,
  );

  @override
  void initState() {
    super.initState();
    _applyScopeSoon();
  }

  @override
  void didUpdateWidget(covariant InvoicesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.customerId != oldWidget.customerId || widget.orderId != oldWidget.orderId) {
      _applyScopeSoon();
    }
  }

  void _applyScopeSoon() {
    Future<void>.microtask(() {
      if (!mounted) return;
      ref
          .read(invoicesControllerProvider.notifier)
          .applyScope(customerId: widget.customerId, orderId: widget.orderId);
    });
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
    final InvoicesState state = ref.watch(invoicesControllerProvider);
    final InvoicesController controller = ref.read(invoicesControllerProvider.notifier);
    final bool canWrite = permissions?.can(Permission.salesWrite) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.invoices_title)),
      floatingActionButton: canWrite
          ? FloatingActionButton.extended(
              key: const Key('invoice_new'),
              onPressed: () => context.push(AppRoutes.invoiceNew),
              icon: const Icon(Icons.note_add_outlined),
              label: Text(l10n.invoices_new),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BkdPagedList<Invoice>(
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
              searchHint: l10n.invoices_searchHint,
              onSearchChanged: controller.search,
              filters: <BkdFilterOption>[
                BkdFilterOption(id: 'status:DRAFT', label: l10n.invoices_statusDraft),
                BkdFilterOption(id: 'status:CONFIRMING', label: l10n.invoices_statusConfirming),
                BkdFilterOption(id: 'status:CONFIRMED', label: l10n.invoices_statusConfirmed),
                BkdFilterOption(id: 'status:REJECTED', label: l10n.invoices_statusRejected),
                BkdFilterOption(id: 'status:CANCELLED', label: l10n.invoices_statusCancelled),
                BkdFilterOption(id: 'payment:UNPAID', label: l10n.invoices_paymentUnpaid),
                BkdFilterOption(id: 'payment:PARTIAL', label: l10n.invoices_paymentPartial),
                BkdFilterOption(id: 'payment:PAID', label: l10n.invoices_paymentPaid),
              ],
              selectedFilters: _selected(state.query),
              onFiltersChanged: controller.applyFilters,
              onRefresh: controller.refresh,
              onLoadMore: controller.loadMore,
              onRetryLoadMore: controller.loadMore,
              onRetryError: controller.refresh,
              empty: BkdEmptyState(
                title: l10n.invoices_empty,
                message: l10n.invoices_emptyBody,
                icon: Icons.description_outlined,
              ),
              itemBuilder: (context, invoice) => _InvoiceRow(invoice: invoice),
            ),
          ),
        ),
      ),
    );
  }

  Set<String> _selected(InvoicesQuery query) => <String>{
    if (query.status != null) 'status:${query.status!.wireName}',
    if (query.paymentStatus != null) 'payment:${query.paymentStatus!.wireName}',
  };
}

final class _InvoiceRow extends ConsumerWidget {
  const _InvoiceRow({required this.invoice});

  final Invoice invoice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          title: invoice.invoiceNo,
          subtitle:
              '${invoice.customerName} · ${invoice.invoiceDate.iso8601}'
              ' · ${formatAmountWithCurrency(ref, invoice.total, invoice.currency)}',
          trailing: BkdStatusChip(
            label: invoiceStatusLabel(l10n, invoice.status),
            tone: invoiceStatusTone(invoice.status),
          ),
          onTap: () => context.go(AppRoutes.invoice(invoice.invoiceId)),
        ),
      ),
    );
  }
}
