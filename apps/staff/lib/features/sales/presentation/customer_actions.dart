import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../application/customer_writes.dart';
import '../application/customers_controller.dart';
import '../application/sales_config.dart';
import '../domain/customer.dart';
import 'customer_labels.dart';

/// Asks for the approval of a `PENDING_APPROVAL` customer (S2.2).
///
/// The contract's approve body carries the type and the locale, not a reason,
/// so the sheet does not invent one. Returns true when the server approved.
Future<bool> showCustomerApproveSheet(BuildContext context, {required Customer customer}) async {
  final bool? approved = await showBkdBottomSheet<bool>(
    context: context,
    builder: (context) => _ApproveSheet(customer: customer),
  );
  return approved ?? false;
}

/// Picks the survivor, asks for its code and merges (S2.2).
///
/// Returns true when the server merged the two customers.
Future<bool> showCustomerMergeSheet(BuildContext context, {required Customer customer}) async {
  final bool? merged = await showBkdBottomSheet<bool>(
    context: context,
    builder: (context) => _MergeSheet(customer: customer),
  );
  return merged ?? false;
}

/// Posts one signed opening balance (S2.2).
Future<bool> showOpeningBalanceSheet(BuildContext context, {required Customer customer}) async {
  final bool? posted = await showBkdBottomSheet<bool>(
    context: context,
    builder: (context) => _OpeningBalanceSheet(customer: customer),
  );
  return posted ?? false;
}

/// A sheet's failure line: the server's wording when it has one.
String _failureText(AppLocalizations l10n, Object error) =>
    error is AppFailure && error.message != null ? error.message! : l10n.error_unexpected;

abstract class _SheetBody extends ConsumerStatefulWidget {
  const _SheetBody({required this.customer});

  final Customer customer;
}

/// The shared shell of the three sheets: a title, the body and the close icon.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(BkdSpacing.md, 0, BkdSpacing.md, BkdSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: BkdSpacing.xs),
          ...children,
        ],
      ),
    );
  }
}

final class _ApproveSheet extends _SheetBody {
  const _ApproveSheet({required super.customer});

  @override
  ConsumerState<_ApproveSheet> createState() => _ApproveSheetState();
}

class _ApproveSheetState extends ConsumerState<_ApproveSheet> {
  late CustomerType _type = widget.customer.type;
  String _locale = 'ar';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _SheetFrame(
      title: l10n.customers_approveTitle,
      children: <Widget>[
        Text(
          l10n.customers_approveBody,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: BkdSpacing.md),
        BkdSectionHeader(title: l10n.customers_type),
        const SizedBox(height: BkdSpacing.xs),
        BkdSegmentedSwitch<CustomerType>(
          segments: <BkdSegment<CustomerType>>[
            for (final type in CustomerType.values)
              BkdSegment<CustomerType>(value: type, label: customerTypeLabel(l10n, type)),
          ],
          selected: _type,
          onChanged: (value) => setState(() => _type = value),
        ),
        const SizedBox(height: BkdSpacing.md),
        BkdSectionHeader(title: l10n.customers_approveLocale),
        const SizedBox(height: BkdSpacing.xs),
        BkdSegmentedSwitch<String>(
          segments: <BkdSegment<String>>[
            BkdSegment<String>(value: 'ar', label: l10n.customers_localeArabic),
            BkdSegment<String>(value: 'en', label: l10n.customers_localeEnglish),
          ],
          selected: _locale,
          onChanged: (value) => setState(() => _locale = value),
        ),
        const SizedBox(height: BkdSpacing.lg),
        BkdIdempotentButton(
          key: const Key('customer_approve_confirm'),
          label: l10n.customers_approve,
          icon: Icons.verified_outlined,
          expand: true,
          onSubmit: _approve,
        ),
      ],
    );
  }

  Future<void> _approve(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref
          .read(customerWritesProvider)
          .approve(
            widget.customer.customerId,
            type: _type,
            locale: _locale,
            idempotencyKey: idempotencyKey,
          );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.customers_approved);
      Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (!mounted) return;
      BkdSnackBars.error(context, _failureText(l10n, error));
      rethrow;
    }
  }
}

final class _MergeSheet extends _SheetBody {
  const _MergeSheet({required super.customer});

  @override
  ConsumerState<_MergeSheet> createState() => _MergeSheetState();
}

class _MergeSheetState extends ConsumerState<_MergeSheet> {
  final TextEditingController _search = TextEditingController();
  final TextEditingController _typedCode = TextEditingController();

  List<Customer> _candidates = const <Customer>[];
  bool _searching = false;
  String? _searchError;
  Customer? _survivor;

  @override
  void dispose() {
    _search.dispose();
    _typedCode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final Customer? survivor = _survivor;

    return _SheetFrame(
      title: l10n.customers_mergeTitle,
      children: <Widget>[
        Text(
          l10n.customers_mergeBody,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: BkdSpacing.md),
        BkdSectionHeader(title: l10n.customers_mergeSearch),
        const SizedBox(height: BkdSpacing.xs),
        Row(
          children: <Widget>[
            Expanded(
              child: BkdTextField(
                key: const Key('customer_merge_search'),
                controller: _search,
                label: l10n.customers_mergeSearchHint,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _find(),
              ),
            ),
            const SizedBox(width: BkdSpacing.xs),
            BkdButton(
              label: l10n.common_searchHint,
              icon: Icons.search,
              variant: BkdButtonVariant.secondary,
              onPressed: _find,
            ),
          ],
        ),
        if (_searching)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: BkdSpacing.sm),
            child: LinearProgressIndicator(),
          ),
        if (_searchError != null)
          Padding(
            padding: const EdgeInsets.only(top: BkdSpacing.sm),
            child: Text(_searchError!, style: TextStyle(color: theme.colorScheme.error)),
          ),
        if (!_searching && _searchError == null && _candidates.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: BkdSpacing.sm),
            child: Text(
              l10n.customers_mergeNoMatch,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        for (final candidate in _candidates)
          Padding(
            padding: const EdgeInsets.only(top: BkdSpacing.xs),
            child: BkdCard(
              padding: EdgeInsets.zero,
              child: BkdListTile(
                title: candidate.name,
                subtitle: candidate.subtitle,
                trailing: candidate.customerId == survivor?.customerId
                    ? const Icon(Icons.check_circle_outline)
                    : null,
                onTap: () => setState(() {
                  _survivor = candidate;
                  _typedCode.clear();
                }),
              ),
            ),
          ),
        if (survivor != null) ...<Widget>[
          const SizedBox(height: BkdSpacing.md),
          BkdTextField(
            key: const Key('customer_merge_code'),
            controller: _typedCode,
            label: l10n.customers_mergeConfirm(survivor.code),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: BkdSpacing.md),
          BkdIdempotentButton(
            key: const Key('customer_merge_confirm'),
            label: l10n.customers_mergeAction,
            icon: Icons.merge_rounded,
            variant: BkdButtonVariant.destructive,
            expand: true,
            onSubmit: _typedCode.text.trim() == survivor.code ? _merge : null,
          ),
        ],
      ],
    );
  }

  /// Reads the candidates: the current customer and merged records are not
  /// survivors, so they stay out of the list.
  Future<void> _find() async {
    final String term = _search.text.trim();
    if (term.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _searching = true;
      _searchError = null;
    });
    try {
      final CustomerPage page = await ref
          .read(customersRepositoryProvider)
          .list(search: term, limit: 10);
      if (!mounted) return;
      setState(() {
        _searching = false;
        _candidates = <Customer>[
          for (final row in page.customers)
            if (row.customerId != widget.customer.customerId && row.status != CustomerStatus.merged)
              row,
        ];
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _searchError = _failureText(l10n, error);
      });
    }
  }

  Future<void> _merge(String idempotencyKey) async {
    final Customer? survivor = _survivor;
    if (survivor == null) return;
    final l10n = AppLocalizations.of(context);
    try {
      await ref
          .read(customerWritesProvider)
          .merge(
            widget.customer.customerId,
            intoCustomerId: survivor.customerId,
            idempotencyKey: idempotencyKey,
          );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.customers_merged);
      Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (!mounted) return;
      BkdSnackBars.error(context, _failureText(l10n, error));
      rethrow;
    }
  }
}

final class _OpeningBalanceSheet extends _SheetBody {
  const _OpeningBalanceSheet({required super.customer});

  @override
  ConsumerState<_OpeningBalanceSheet> createState() => _OpeningBalanceSheetState();
}

class _OpeningBalanceSheetState extends ConsumerState<_OpeningBalanceSheet> {
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _note = TextEditingController();

  String? _currency;
  BusinessDate? _date;
  bool _allowNonEmpty = false;
  String? _amountError;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final List<String> currencies =
        ref.watch(salesConfigProvider)?.currencies ?? const <String>['SYP', 'USD'];
    final String currency = _currency ?? currencies.first;
    final BusinessDate date = _date ?? todayFor(ref.read(clockProvider));

    return _SheetFrame(
      title: l10n.customers_openingBalanceTitle,
      children: <Widget>[
        Text(
          l10n.customers_openingBalanceBody,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: BkdSpacing.md),
        BkdTextField(
          key: const Key('customer_opening_amount'),
          controller: _amount,
          label: l10n.customers_openingAmount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
            LengthLimitingTextInputFormatter(18),
          ],
          errorText: _amountError,
        ),
        const SizedBox(height: BkdSpacing.md),
        BkdSectionHeader(title: l10n.customers_openingCurrency),
        const SizedBox(height: BkdSpacing.xs),
        BkdSegmentedSwitch<String>(
          segments: <BkdSegment<String>>[
            for (final code in currencies) BkdSegment<String>(value: code, label: code),
          ],
          selected: currency,
          onChanged: (value) => setState(() => _currency = value),
        ),
        const SizedBox(height: BkdSpacing.md),
        BkdButton(
          key: const Key('customer_opening_date'),
          label: '${l10n.customers_openingDate}: ${date.iso8601}',
          icon: Icons.event_outlined,
          variant: BkdButtonVariant.secondary,
          onPressed: _pickDate,
        ),
        const SizedBox(height: BkdSpacing.md),
        BkdTextField(
          controller: _note,
          label: l10n.customers_openingNote,
          maxLines: 3,
          minLines: 2,
          inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(4000)],
        ),
        const SizedBox(height: BkdSpacing.sm),
        SwitchListTile(
          key: const Key('customer_opening_allow_non_empty'),
          contentPadding: EdgeInsets.zero,
          value: _allowNonEmpty,
          title: Text(l10n.customers_openingAllowNonEmpty),
          onChanged: (value) => setState(() => _allowNonEmpty = value),
        ),
        const SizedBox(height: BkdSpacing.md),
        BkdIdempotentButton(
          key: const Key('customer_opening_confirm'),
          label: l10n.customers_openingAction,
          icon: Icons.savings_outlined,
          expand: true,
          onSubmit: (key) => _post(key, currency: currency, date: date),
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final l10n = AppLocalizations.of(context);
    final BusinessDate today = _date ?? todayFor(ref.read(clockProvider));
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(today.year, today.month, today.day),
      firstDate: DateTime(2000),
      lastDate: DateTime(today.year + 1, 12, 31),
      helpText: l10n.customers_openingDate,
    );
    if (picked == null || !mounted) return;
    setState(() => _date = currentBusinessDate(picked));
  }

  Future<void> _post(
    String idempotencyKey, {
    required String currency,
    required BusinessDate date,
  }) async {
    final l10n = AppLocalizations.of(context);
    final String amount = _amount.text.trim();
    final bool validAmount = RegExp(r'^-?\d{1,15}(\.\d{1,2})?$').hasMatch(amount);
    if (!validAmount) {
      setState(() => _amountError = l10n.customers_fieldAmount);
      throw const _InvalidOpeningBalance();
    }
    setState(() => _amountError = null);
    try {
      await ref
          .read(customerWritesProvider)
          .openingBalance(
            widget.customer.customerId,
            OpeningBalanceWrite(
              currency: currency,
              amount: amount,
              businessDate: date,
              note: _note.text.trim().isEmpty ? null : _note.text.trim(),
              allowNonEmpty: _allowNonEmpty,
            ),
            idempotencyKey: idempotencyKey,
          );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.customers_openingPosted);
      Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (!mounted) return;
      BkdSnackBars.error(context, _failureText(l10n, error));
      rethrow;
    }
  }
}

/// The opening-balance form failed its own check; the button stays usable.
final class _InvalidOpeningBalance implements Exception {
  const _InvalidOpeningBalance();
}
