import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../domain/payment.dart';
import 'amount_text.dart';

/// The answer of S3.1: the server's allocations and its deviation warning.
final class PaymentResultBody extends ConsumerWidget {
  const PaymentResultBody({super.key, required this.result, required this.onReopen});

  final PaymentResult result;
  final VoidCallback onReopen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final Payment payment = result.payment;
    final String? warning = result.deviationWarning;

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        Text(payment.receiptNo, style: theme.textTheme.headlineSmall),
        const SizedBox(height: BkdSpacing.xs),
        BkdKeyValueRow(
          label: l10n.payments_settleAmount,
          value: formatAmountWithCurrency(ref, payment.settleAmount, payment.settleCurrency),
          emphasized: true,
        ),
        BkdKeyValueRow(
          label: l10n.payments_unallocated,
          value: formatAmountWithCurrency(ref, payment.unallocated, payment.settleCurrency),
        ),
        if (warning != null) ...<Widget>[
          const SizedBox(height: BkdSpacing.sm),
          _WarningBar(message: warning),
        ],
        const SizedBox(height: BkdSpacing.lg),
        BkdSectionHeader(title: l10n.payments_allocations),
        const SizedBox(height: BkdSpacing.xs),
        if (payment.allocations.isEmpty)
          Text(
            l10n.payments_unallocated,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          )
        else
          for (final allocation in payment.allocations)
            Padding(
              padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
              child: BkdCard(
                padding: EdgeInsets.zero,
                child: BkdListTile(
                  title: allocation.invoiceNo,
                  trailing: Text(
                    formatAmountWithCurrency(ref, allocation.amount, payment.settleCurrency),
                  ),
                  onTap: () => context.push(AppRoutes.invoice(allocation.invoiceId)),
                ),
              ),
            ),
        const SizedBox(height: BkdSpacing.lg),
        BkdButton(
          key: const Key('payment_open_receipt'),
          label: l10n.payments_detailTitle,
          icon: Icons.receipt_long_outlined,
          expand: true,
          onPressed: () => context.go(AppRoutes.payment(payment.paymentId)),
        ),
        const SizedBox(height: BkdSpacing.sm),
        BkdButton(
          label: l10n.payments_new,
          variant: BkdButtonVariant.secondary,
          expand: true,
          onPressed: onReopen,
        ),
      ],
    );
  }
}

/// The server's own `X-Rate-Deviation-Warning` sentence.
final class _WarningBar extends StatelessWidget {
  const _WarningBar({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final BkdColors colors = BkdColors.of(context);
    return Container(
      padding: const EdgeInsets.all(BkdSpacing.sm),
      decoration: BoxDecoration(
        color: colors.warningContainer,
        borderRadius: BkdRadii.mdAll,
        border: Border.all(color: colors.warning.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.warning_amber_rounded, size: 20, color: colors.onWarningContainer),
          const SizedBox(width: BkdSpacing.xs),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.onWarningContainer),
            ),
          ),
        ],
      ),
    );
  }
}
