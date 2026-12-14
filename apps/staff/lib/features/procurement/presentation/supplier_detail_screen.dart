import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/bootstrap.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/suppliers_controller.dart';
import '../domain/supplier.dart';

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

/// Opens the opening-balance sheet for [supplier].
Future<void> showSupplierOpeningBalance(BuildContext context, Supplier supplier) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _OpeningBalanceSheet(supplier: supplier),
  );
}

/// One opening balance: a currency, a signed amount, the business date and a
/// note.
///
/// A 409 `entries_exist` is the server saying the ledger already moved; the
/// sheet asks once whether to post anyway, and a 409 `already_opened` says the
/// currency was opened before, which nothing can overwrite.
final class _OpeningBalanceSheet extends ConsumerStatefulWidget {
  const _OpeningBalanceSheet({required this.supplier});

  final Supplier supplier;

  @override
  ConsumerState<_OpeningBalanceSheet> createState() => _OpeningBalanceSheetState();
}

class _OpeningBalanceSheetState extends ConsumerState<_OpeningBalanceSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _note = TextEditingController();

  late String _currency = _currencies(ref).first;
  late DateTime _date = _today();
  bool _submitting = false;

  List<String> _currencies(WidgetRef ref) {
    final SystemConfig? config = switch (ref.watch(systemConfigProvider)) {
      AsyncData<SystemConfig>(:final value) => value,
      _ => null,
    };
    if (config == null) return <String>[widget.supplier.defaultCurrency ?? 'SYP'];
    return <String>[config.baseCurrency, config.secondaryCurrency];
  }

  DateTime _today() => BusinessDate.fromDateTime(ref.read(clockProvider).now()).asUtcInstant;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final List<String> currencies = _currencies(ref);
    final String currency = currencies.contains(_currency) ? _currency : currencies.first;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(BkdSpacing.md),
            children: <Widget>[
              BkdSectionHeader(title: l10n.suppliers_openingBalance),
              const SizedBox(height: BkdSpacing.xs),
              Text(l10n.suppliers_openingBalanceBody, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: BkdSpacing.sm),
              BkdCurrencySwitch(
                currencies: currencies,
                selected: currency,
                onChanged: (value) => setState(() => _currency = value),
              ),
              const SizedBox(height: BkdSpacing.sm),
              BkdTextField(
                key: const Key('opening_balance_amount'),
                controller: _amount,
                label: l10n.suppliers_amount,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
                  LengthLimitingTextInputFormatter(19),
                ],
                validator: (value) => _validateAmount(l10n, value),
              ),
              const SizedBox(height: BkdSpacing.sm),
              BkdKeyValueRow(
                label: l10n.suppliers_date,
                value: const DateFormatter(isolateNumbers: false)
                    .businessDate(BusinessDate.fromDateTime(_date)),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const Key('opening_balance_date'),
                  onPressed: _pickDate,
                  icon: const Icon(Icons.event_outlined),
                  label: Text(l10n.suppliers_date),
                ),
              ),
              const SizedBox(height: BkdSpacing.sm),
              BkdTextField(
                key: const Key('opening_balance_note'),
                controller: _note,
                label: l10n.suppliers_note,
                maxLines: 2,
                minLines: 1,
                inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(500)],
              ),
              const SizedBox(height: BkdSpacing.lg),
              BkdButton(
                key: const Key('opening_balance_save'),
                label: l10n.suppliers_save,
                icon: Icons.check,
                expand: true,
                loading: _submitting,
                onPressed: _submitting ? null : _submit,
              ),
              const SizedBox(height: BkdSpacing.xs),
              BkdButton(
                label: l10n.suppliers_cancel,
                variant: BkdButtonVariant.secondary,
                expand: true,
                onPressed: _submitting ? null : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final DateTime now = ref.read(clockProvider).now();
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDate: _date,
    );
    if (picked == null || !mounted) return;
    setState(() => _date = DateTime.utc(picked.year, picked.month, picked.day));
  }

  String? _validateAmount(AppLocalizations l10n, String? value) {
    final String amount = value?.trim() ?? '';
    if (amount.isEmpty) return l10n.suppliers_fieldRequired;
    if (!RegExp(r'^-?\d{1,15}(\.\d{1,2})?$').hasMatch(amount)) return l10n.suppliers_fieldAmount;
    // `0`, `0.00` and `-0.00` all parse to zero; the contract refuses each.
    if (double.tryParse(amount) == 0) return l10n.suppliers_fieldAmount;
    return null;
  }

  /// The currency the switch shows, read outside build for the write.
  String _effectiveCurrency() {
    final SystemConfig? config = switch (ref.read(systemConfigProvider)) {
      AsyncData<SystemConfig>(:final value) => value,
      _ => null,
    };
    final List<String> currencies = config == null
        ? <String>[widget.supplier.defaultCurrency ?? 'SYP']
        : <String>[config.baseCurrency, config.secondaryCurrency];
    return currencies.contains(_currency) ? _currency : currencies.first;
  }

  /// Validates, posts once, and asks once more only when the server says the
  /// ledger already moved.
  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    try {
      await _post(allowNonEmpty: false);
    } on BusinessFailure catch (failure) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      if (failure.businessCode == 'already_opened') {
        BkdSnackBars.error(context, l10n.suppliers_openingBalanceAlready);
        setState(() => _submitting = false);
        return;
      }
      if (failure.businessCode != 'entries_exist') {
        BkdSnackBars.error(
          context,
          ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false),
        );
        setState(() => _submitting = false);
        return;
      }
      // The form must look idle behind the question, or its spinner keeps the
      // frame loop alive for as long as the dialog is open.
      setState(() => _submitting = false);
      final bool? again = await _confirmAnyway();
      if (again != true || !mounted) {
        if (mounted) setState(() => _submitting = false);
        return;
      }
      setState(() => _submitting = true);
      try {
        await _post(allowNonEmpty: true);
      } on AppFailure catch (retry) {
        if (!mounted) return;
        BkdSnackBars.error(
          context,
          ErrorMessageResolver(AppLocalizations.of(context))
              .forFailure(retry, includeSupportCode: false),
        );
        setState(() => _submitting = false);
      }
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        ErrorMessageResolver(AppLocalizations.of(context))
            .forFailure(failure, includeSupportCode: false),
      );
      setState(() => _submitting = false);
    }
  }

  /// Posts once; the key is fresh, because a changed body under a used key is
  /// a 409 `key_conflict` by contract.
  Future<void> _post({required bool allowNonEmpty}) async {
    final BkdIdempotentIntent intent = BkdIdempotentIntent();
    await intent.run((key) {
      return ref
          .read(supplierWritesProvider)
          .openingBalance(
            widget.supplier.supplierId,
            SupplierOpeningBalance(
              currency: _effectiveCurrency(),
              amount: _amount.text.trim(),
              businessDate: _date,
              note: _note.text.trim(),
              allowNonEmpty: allowNonEmpty,
            ),
            idempotencyKey: key,
          );
    });
    if (!mounted) return;
    BkdSnackBars.success(context, AppLocalizations.of(context).suppliers_openingBalanceSaved);
    Navigator.of(context).pop();
  }

  Future<bool?> _confirmAnyway() {
    final l10n = AppLocalizations.of(context);
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.suppliers_openingBalance),
        content: Text(l10n.suppliers_openingBalanceExists),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.suppliers_cancel),
          ),
          TextButton(
            key: const Key('opening_balance_anyway'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.suppliers_confirm),
          ),
        ],
      ),
    );
  }
}
