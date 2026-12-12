import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/payments_controller.dart';
import '../domain/payment.dart';
import 'amount_text.dart';
import 'payment_labels.dart';

/// The receipt list of design/03 (S3.1/S3.2).
///
/// The contract's list route has no filters, so the screen only pages; the
/// money is the server's, and the row shows the settlement rather than a local
/// sum.
class PaymentsScreen extends ConsumerWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final PaymentsState state = ref.watch(paymentsControllerProvider);
    final PaymentsController controller = ref.read(paymentsControllerProvider.notifier);
    final bool canPay = permissions?.can(Permission.salesPay) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.payments_title)),
      floatingActionButton: canPay
          ? FloatingActionButton.extended(
              key: const Key('payment_new'),
              onPressed: () => context.push(AppRoutes.paymentNew),
              icon: const Icon(Icons.payments_outlined),
              label: Text(l10n.payments_new),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BkdPagedList<Payment>(
              items: state.items,
              hasMore: state.hasMore,
              loadingMore: state.loadingMore,
              loadingFirstPage: state.loadingFirstPage,
              forbidden:
                  state.forbidden || permissions == null || !permissions.can(Permission.salesRead),
              errorMessage: state.errorMessage,
              errorSupportCode: state.failure?.correlationId,
              footerError: state.footerErrorMessage,
              onRefresh: controller.refresh,
              onLoadMore: controller.loadMore,
              onRetryLoadMore: controller.loadMore,
              onRetryError: controller.refresh,
              empty: BkdEmptyState(
                title: l10n.payments_empty,
                message: l10n.payments_emptyBody,
                icon: Icons.receipt_long_outlined,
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

  final Payment payment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          title: payment.receiptNo,
          subtitle:
              '${payment.paymentDate.iso8601} · '
              '${formatAmountWithCurrency(ref, payment.settleAmount, payment.settleCurrency)}',
          trailing: BkdStatusChip(
            label: paymentStatusLabel(l10n, payment.status),
            tone: paymentStatusTone(payment.status),
          ),
          onTap: () => context.go(AppRoutes.payment(payment.paymentId)),
        ),
      ),
    );
  }
}
