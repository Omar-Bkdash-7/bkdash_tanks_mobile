import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../application/customers_controller.dart';
import '../domain/customer.dart';
import 'amount_text.dart';
import 'customer_labels.dart';

/// One customer's snapshot (S2.1): identity, contact, credit and the three
/// quick links of design/03.
///
/// The links open Sales with the customer carried as a query until the orders,
/// invoices and statement screens land in S2.4, S2.5 and S2.7.
class CustomerDetailScreen extends ConsumerWidget {
  const CustomerDetailScreen({super.key, required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<Customer> customer = ref.watch(customerProvider(customerId));

    return Scaffold(
      appBar: AppBar(
        title: Text(switch (customer) {
          AsyncData<Customer>(:final value) => value.name,
          _ => l10n.customers_detailTitle,
        }),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (customer) {
              AsyncData<Customer>(:final value) => _Body(customer: value),
              AsyncError<Customer>(:final error) => BkdAsyncView<Customer>(
                state: error is ForbiddenFailure
                    ? const BkdAsyncForbidden<Customer>()
                    : BkdAsyncFailure<Customer>(
                        error is AppFailure
                            ? error
                            : const NetworkFailure(message: 'the customer could not be read'),
                        onRetry: () => ref.invalidate(customerProvider(customerId)),
                      ),
                builder: (context, value) => _Body(customer: value),
              ),
              _ => const SingleChildScrollView(child: BkdSkeletonList(itemCount: 8)),
            },
          ),
        ),
      ),
    );
  }
}

final class _Body extends ConsumerWidget {
  const _Body({required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: Text(customer.name, style: theme.textTheme.headlineSmall)),
            BkdStatusChip(
              label: customerStatusLabel(l10n, customer.status),
              tone: customerStatusTone(customer.status),
            ),
          ],
        ),
        const SizedBox(height: BkdSpacing.xxs),
        Text(
          '${customer.code} · ${customerTypeLabel(l10n, customer.type)}',
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: BkdSpacing.md),
        BkdCard(
          child: Column(
            children: <Widget>[
              BkdKeyValueRow(label: l10n.customers_code, value: customer.code),
              BkdKeyValueRow(
                label: l10n.customers_type,
                value: customerTypeLabel(l10n, customer.type),
              ),
              BkdKeyValueRow(label: l10n.customers_contact, value: customer.contactName ?? '—'),
              BkdKeyValueRow(label: l10n.customers_phone, value: customer.phone ?? '—'),
              BkdKeyValueRow(label: l10n.customers_email, value: customer.email ?? '—'),
              BkdKeyValueRow(label: l10n.customers_city, value: customer.city ?? '—'),
              BkdKeyValueRow(
                label: l10n.customers_creditLimit,
                value: formatBaseAmount(ref, customer.creditLimitBase),
              ),
              BkdKeyValueRow(
                label: l10n.customers_paymentTerms,
                value: customer.paymentTermsDays == null
                    ? '—'
                    : l10n.customers_paymentTermsDays(customer.paymentTermsDays!),
              ),
              BkdKeyValueRow(label: l10n.customers_taxNumber, value: customer.taxNumber ?? '—'),
              if (customer.notes != null)
                BkdKeyValueRow(label: l10n.customers_notes, value: customer.notes!),
            ],
          ),
        ),
        const SizedBox(height: BkdSpacing.lg),
        BkdSectionHeader(title: l10n.customers_quickLinks),
        const SizedBox(height: BkdSpacing.sm),
        Wrap(
          spacing: BkdSpacing.xs,
          runSpacing: BkdSpacing.xs,
          children: <Widget>[
            BkdButton(
              key: const Key('customer_orders'),
              label: l10n.customers_openOrders,
              icon: Icons.receipt_long_outlined,
              variant: BkdButtonVariant.secondary,
              onPressed: () =>
                  context.go('${AppRoutes.sales}?customerId=${customer.customerId}&view=orders'),
            ),
            BkdButton(
              key: const Key('customer_invoices'),
              label: l10n.customers_openInvoices,
              icon: Icons.description_outlined,
              variant: BkdButtonVariant.secondary,
              onPressed: () =>
                  context.go('${AppRoutes.sales}?customerId=${customer.customerId}&view=invoices'),
            ),
            BkdButton(
              key: const Key('customer_statement'),
              label: l10n.customers_openStatement,
              icon: Icons.table_chart_outlined,
              variant: BkdButtonVariant.secondary,
              onPressed: () =>
                  context.go('${AppRoutes.sales}?customerId=${customer.customerId}&view=statement'),
            ),
          ],
        ),
        if (customer.status == CustomerStatus.merged) ...<Widget>[
          const SizedBox(height: BkdSpacing.md),
          BkdCard(
            child: Text(
              l10n.customers_mergedNote,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
