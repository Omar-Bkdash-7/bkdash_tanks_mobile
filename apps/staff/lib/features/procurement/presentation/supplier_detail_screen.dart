import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/suppliers_controller.dart';
import '../domain/supplier.dart';
import 'supplier_opening_balance.dart';

/// One supplier (S5.1): the master data, the statement, the opening balance,
/// the edit and the deactivate.
class SupplierDetailScreen extends ConsumerWidget {
  const SupplierDetailScreen({super.key, required this.supplierId});

  final String supplierId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<Supplier> supplier = ref.watch(supplierProvider(supplierId));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.suppliers_title),
        actions: <Widget>[
          if (supplier case AsyncData<Supplier>(:final value))
            IconButton(
              key: const Key('supplier_edit'),
              tooltip: l10n.suppliers_edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: (ref.watch(permissionsProvider)?.can(Permission.procurementWrite) ?? false)
                  ? () => context.push(AppRoutes.supplierEdit(value.supplierId))
                  : null,
            ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (supplier) {
              AsyncData<Supplier>(:final value) => _Body(supplier: value),
              AsyncError<Supplier>(:final error) => Padding(
                padding: const EdgeInsets.all(BkdSpacing.lg),
                child: BkdAsyncView<Supplier>(
                  state: error is ForbiddenFailure
                      ? const BkdAsyncForbidden<Supplier>()
                      : BkdAsyncFailure<Supplier>(
                          error is AppFailure ? error : const UnknownFailure(),
                          onRetry: () => ref.invalidate(supplierProvider(supplierId)),
                        ),
                  builder: (context, value) => const SizedBox.shrink(),
                ),
              ),
              _ => const BkdSkeletonList(itemCount: 6),
            },
          ),
        ),
      ),
    );
  }
}

final class _Body extends ConsumerStatefulWidget {
  const _Body({required this.supplier});

  final Supplier supplier;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Supplier supplier = widget.supplier;
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.procurementWrite) ?? false;

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        BkdCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(supplier.name, style: Theme.of(context).textTheme.titleMedium),
                  ),
                  BkdStatusChip(
                    label: supplier.isActive ? l10n.suppliers_active : l10n.suppliers_inactive,
                    tone: supplier.isActive ? BkdTone.success : BkdTone.neutral,
                  ),
                ],
              ),
              const SizedBox(height: BkdSpacing.sm),
              BkdKeyValueRow(label: l10n.suppliers_code, value: supplier.code),
              _Row(label: l10n.suppliers_contact, value: supplier.contactName),
              _Row(label: l10n.suppliers_phone, value: supplier.phone),
              _Row(label: l10n.suppliers_email, value: supplier.email),
              _Row(label: l10n.suppliers_address, value: supplier.address),
              _Row(label: l10n.suppliers_taxNumber, value: supplier.taxNumber),
              _Row(label: l10n.suppliers_defaultCurrency, value: supplier.defaultCurrency),
              _Row(
                label: l10n.suppliers_paymentTerms,
                value: supplier.paymentTermsDays?.toString(),
              ),
              _Row(label: l10n.suppliers_notes, value: supplier.notes),
            ],
          ),
        ),
        const SizedBox(height: BkdSpacing.lg),
        BkdButton(
          key: const Key('supplier_statement'),
          label: l10n.suppliers_statement,
          icon: Icons.receipt_long_outlined,
          variant: BkdButtonVariant.secondary,
          expand: true,
          onPressed: () => context.push(AppRoutes.supplierStatement(supplier.supplierId)),
        ),
        const SizedBox(height: BkdSpacing.xs),
        BkdButton(
          key: const Key('supplier_invoices'),
          label: l10n.procurement_invoices,
          icon: Icons.description_outlined,
          variant: BkdButtonVariant.secondary,
          expand: true,
          onPressed: () => context.push(
            Uri(
              path: AppRoutes.purchaseInvoices,
              queryParameters: <String, String>{'supplierId': supplier.supplierId},
            ).toString(),
          ),
        ),
        const SizedBox(height: BkdSpacing.xs),
        BkdButton(
          key: const Key('supplier_payments'),
          label: l10n.procurement_payments,
          icon: Icons.payments_outlined,
          variant: BkdButtonVariant.secondary,
          expand: true,
          onPressed: () => context.push(
            Uri(
              path: AppRoutes.supplierPayments,
              queryParameters: <String, String>{'supplierId': supplier.supplierId},
            ).toString(),
          ),
        ),
        if (canWrite) ...<Widget>[
          const SizedBox(height: BkdSpacing.xs),
          BkdButton(
            key: const Key('supplier_opening_balance'),
            label: l10n.suppliers_openingBalance,
            icon: Icons.savings_outlined,
            variant: BkdButtonVariant.secondary,
            expand: true,
            onPressed: () => showSupplierOpeningBalance(context, supplier),
          ),
          const SizedBox(height: BkdSpacing.xs),
          BkdButton(
            key: const Key('supplier_deactivate'),
            label: l10n.suppliers_deactivate,
            icon: Icons.block_outlined,
            variant: BkdButtonVariant.secondary,
            expand: true,
            onPressed: supplier.isActive && !_busy ? _deactivate : null,
          ),
        ],
      ],
    );
  }

  /// Deactivates after one confirmation; the button is inert while the write
  /// runs, so a second tap cannot send a second request.
  Future<void> _deactivate() async {
    final l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.suppliers_deactivateTitle),
        content: Text(l10n.suppliers_deactivateBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.suppliers_cancel),
          ),
          TextButton(
            key: const Key('supplier_deactivate_confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.suppliers_confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    final BkdIdempotentIntent intent = BkdIdempotentIntent();
    try {
      await intent.run((key) {
        return ref
            .read(supplierWritesProvider)
            .deactivate(widget.supplier.supplierId, idempotencyKey: key);
      });
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.suppliers_deactivated);
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

/// A row that disappears when the contract sent no value for the field.
final class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final String? value = this.value;
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return BkdKeyValueRow(label: label, value: value);
  }
}
