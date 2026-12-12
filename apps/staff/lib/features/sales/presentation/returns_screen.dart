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

/// The returns list of design/03 (S3.4): the status and stock-state chips.
class ReturnsScreen extends ConsumerStatefulWidget {
  const ReturnsScreen({super.key, this.invoiceId, this.customerId});

  /// An invoice link narrows the list to that invoice's returns.
  final String? invoiceId;
  final String? customerId;

  @override
  ConsumerState<ReturnsScreen> createState() => _ReturnsScreenState();
}

class _ReturnsScreenState extends ConsumerState<ReturnsScreen> {
  @override
  void initState() {
    super.initState();
    _applyScopeSoon();
  }

  @override
  void didUpdateWidget(covariant ReturnsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.invoiceId != oldWidget.invoiceId || widget.customerId != oldWidget.customerId) {
      _applyScopeSoon();
    }
  }

  void _applyScopeSoon() {
    Future<void>.microtask(() {
      if (!mounted) return;
      ref
          .read(returnsControllerProvider.notifier)
          .applyScope(invoiceId: widget.invoiceId, customerId: widget.customerId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final ReturnsState state = ref.watch(returnsControllerProvider);
    final ReturnsController controller = ref.read(returnsControllerProvider.notifier);
    final bool canWrite = permissions?.can(Permission.salesWrite) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.returns_title)),
      floatingActionButton: canWrite
          ? FloatingActionButton.extended(
              key: const Key('return_new'),
              onPressed: () => context.push(AppRoutes.returnNew),
              icon: const Icon(Icons.assignment_return_outlined),
              label: Text(l10n.returns_new),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BkdPagedList<SalesReturn>(
              items: state.items,
              hasMore: state.hasMore,
              loadingMore: state.loadingMore,
              loadingFirstPage: state.loadingFirstPage,
              forbidden:
                  state.forbidden || permissions == null || !permissions.can(Permission.salesRead),
              errorMessage: state.errorMessage,
              errorSupportCode: state.failure?.correlationId,
              footerError: state.footerErrorMessage,
              filters: <BkdFilterOption>[
                BkdFilterOption(id: 'status:DRAFT', label: l10n.returns_statusDraft),
                BkdFilterOption(id: 'status:CONFIRMED', label: l10n.returns_statusConfirmed),
                BkdFilterOption(id: 'status:CANCELLED', label: l10n.returns_statusCancelled),
                BkdFilterOption(id: 'inventory:PENDING', label: l10n.returns_inventoryPending),
                BkdFilterOption(id: 'inventory:APPLIED', label: l10n.returns_inventoryApplied),
                BkdFilterOption(id: 'inventory:FAILED', label: l10n.returns_inventoryFailed),
              ],
              selectedFilters: _selected(state.query),
              onFiltersChanged: controller.applyFilters,
              onRefresh: controller.refresh,
              onLoadMore: controller.loadMore,
              onRetryLoadMore: controller.loadMore,
              onRetryError: controller.refresh,
              empty: BkdEmptyState(
                title: l10n.returns_empty,
                message: l10n.returns_emptyBody,
                icon: Icons.assignment_return_outlined,
              ),
              itemBuilder: (context, salesReturn) => _ReturnRow(salesReturn: salesReturn),
            ),
          ),
        ),
      ),
    );
  }

  Set<String> _selected(ReturnsQuery query) => <String>{
    if (query.status != null) 'status:${query.status!.wireName}',
    if (query.inventoryStatus != null) 'inventory:${query.inventoryStatus!.wireName}',
  };
}

final class _ReturnRow extends ConsumerWidget {
  const _ReturnRow({required this.salesReturn});

  final SalesReturn salesReturn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          title: salesReturn.returnNo,
          subtitle:
              '${salesReturn.returnDate.iso8601} · ${salesReturn.invoiceId}'
              ' · ${formatAmountWithCurrency(ref, salesReturn.total, salesReturn.currency)}',
          trailing: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              BkdStatusChip(
                label: returnStatusLabel(l10n, salesReturn.status),
                tone: returnStatusTone(salesReturn.status),
              ),
              const SizedBox(height: BkdSpacing.xxs),
              BkdStatusChip(
                label: returnInventoryLabel(l10n, salesReturn.inventoryStatus),
                tone: returnInventoryTone(salesReturn.inventoryStatus),
              ),
            ],
          ),
          onTap: () => context.go(AppRoutes.salesReturn(salesReturn.returnId)),
        ),
      ),
    );
  }
}
