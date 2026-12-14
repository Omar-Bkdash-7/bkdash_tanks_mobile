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
import '../application/suppliers_controller.dart';
import '../domain/supplier.dart';

/// The suppliers list of S5.1: one search field, paging, and the empty and
/// forbidden states.
///
/// The screen owns only the search text field; the pages live in
/// [SuppliersController], so a new search and a scroll cannot race.
class SuppliersScreen extends ConsumerStatefulWidget {
  const SuppliersScreen({super.key});

  @override
  ConsumerState<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends ConsumerState<SuppliersScreen> {
  late final TextEditingController _search = TextEditingController(
    text: ref.read(suppliersControllerProvider).query.search,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final PagedState<Supplier, SuppliersQuery> state = ref.watch(suppliersControllerProvider);
    final SuppliersController controller = ref.read(suppliersControllerProvider.notifier);
    final bool canRead = permissions?.can(Permission.procurementRead) ?? false;
    final bool canWrite = permissions?.can(Permission.procurementWrite) ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.procurement_suppliers),
        actions: <Widget>[
          if (canRead)
            IconButton(
              key: const Key('procurement_invoices_button'),
              tooltip: l10n.procurement_invoices,
              icon: const Icon(Icons.description_outlined),
              onPressed: () => context.push(AppRoutes.purchaseInvoices),
            ),
          if (canRead)
            IconButton(
              key: const Key('procurement_payments_button'),
              tooltip: l10n.procurement_payments,
              icon: const Icon(Icons.payments_outlined),
              onPressed: () => context.push(AppRoutes.supplierPayments),
            ),
        ],
      ),
      floatingActionButton: canWrite
          ? FloatingActionButton.extended(
              key: const Key('supplier_new'),
              onPressed: () => context.push(AppRoutes.supplierNew),
              icon: const Icon(Icons.add_business_outlined),
              label: Text(l10n.suppliers_new),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BkdPagedList<Supplier>(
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
              searchController: _search,
              searchHint: l10n.suppliers_searchHint,
              onSearchChanged: controller.search,
              onRefresh: controller.refresh,
              onLoadMore: controller.loadMore,
              onRetryLoadMore: controller.loadMore,
              onRetryError: controller.refresh,
              empty: BkdEmptyState(
                title: l10n.suppliers_empty,
                message: l10n.suppliers_emptyBody,
                icon: Icons.local_shipping_outlined,
              ),
              itemBuilder: (context, supplier) => _SupplierRow(supplier: supplier),
            ),
          ),
        ),
      ),
    );
  }
}

final class _SupplierRow extends StatelessWidget {
  const _SupplierRow({required this.supplier});

  final Supplier supplier;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          key: Key('supplier_row_${supplier.supplierId}'),
          title: supplier.name,
          subtitle: supplier.code,
          trailing: BkdStatusChip(
            label: supplier.isActive ? l10n.suppliers_active : l10n.suppliers_inactive,
            tone: supplier.isActive ? BkdTone.success : BkdTone.neutral,
          ),
          onTap: () => context.go(AppRoutes.supplier(supplier.supplierId)),
        ),
      ),
    );
  }
}
