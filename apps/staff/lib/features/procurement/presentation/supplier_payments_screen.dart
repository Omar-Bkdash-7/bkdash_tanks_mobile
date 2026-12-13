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
import '../application/supplier_payments_controller.dart';
import '../domain/supplier_payment.dart';
import 'purchase_labels.dart';

/// The supplier payments of S5.3, all of them or one supplier's.
class SupplierPaymentsScreen extends ConsumerStatefulWidget {
  const SupplierPaymentsScreen({super.key, this.supplierId});

  final String? supplierId;

  @override
  ConsumerState<SupplierPaymentsScreen> createState() => _SupplierPaymentsScreenState();
}

class _SupplierPaymentsScreenState extends ConsumerState<SupplierPaymentsScreen> {
  @override
  void initState() {
    super.initState();
    _applyScopeSoon();
  }

  @override
  void didUpdateWidget(covariant SupplierPaymentsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.supplierId != oldWidget.supplierId) _applyScopeSoon();
  }

  void _applyScopeSoon() {
    Future<void>.microtask(() {
      if (!mounted) return;
      ref.read(supplierPaymentsControllerProvider.notifier).applySupplier(widget.supplierId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final PagedState<SupplierPayment, SupplierPaymentsQuery> state = ref.watch(
      supplierPaymentsControllerProvider,
    );
    final SupplierPaymentsController controller = ref.read(
      supplierPaymentsControllerProvider.notifier,
    );
    final bool canPay =
        (permissions?.can(Permission.procurementPay) ?? false) &&
        (permissions?.can(Permission.procurementRead) ?? false);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.procurement_payments)),
      floatingActionButton: canPay
          ? FloatingActionButton.extended(
              key: const Key('supplier_payment_new'),
              onPressed: () => context.push(
                Uri(
                  path: AppRoutes.supplierPaymentNew,
                  queryParameters: <String, String>{'supplierId': ?widget.supplierId},
                ).toString(),
              ),
              icon: const Icon(Icons.payments_outlined),
              label: Text(l10n.supplierPayments_new),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BkdPagedList<SupplierPayment>(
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
                title: l10n.supplierPayments_empty,
                message: l10n.supplierPayments_emptyBody,
                icon: Icons.payments_outlined,
              ),
              itemBuilder: (context, payment) => _PaymentRow(payment: payment),
            ),
          ),
        ),
      ),
    );
  }
}

final class _PaymentRow extends ConsumerWidget {
  const _PaymentRow({required this.payment});

  final SupplierPayment payment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          key: Key('supplier_payment_row_${payment.paymentId}'),
          title: payment.docNo,
          subtitle:
              '${payment.paymentDate.iso8601} · '
              '${formatAmountWithCurrency(ref, payment.tenderAmount, payment.tenderCurrency)}',
          trailing: BkdStatusChip(
            label: supplierPaymentStatusLabel(l10n, payment.status),
            tone: supplierPaymentStatusTone(payment.status),
          ),
          onTap: () => context.go(AppRoutes.supplierPayment(payment.paymentId)),
        ),
      ),
    );
  }
}
