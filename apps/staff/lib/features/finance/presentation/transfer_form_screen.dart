import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../sales/application/official_rates.dart';
import '../../sales/application/sales_config.dart';
import '../../sales/domain/official_rates.dart';
import '../application/accounts_controller.dart';
import '../application/transfers_controller.dart';
import '../domain/account.dart';
import '../domain/transfer.dart';
import 'transfer_account_dropdown.dart';
import 'transfer_confirm_dialog.dart';
import 'transfer_form_selection.dart';
import 'transfer_preview_card.dart';

/// The record-transfer form of S8.3: source account, destination account,
/// amount, date and optional note.
///
/// When the two accounts have different currencies the form also shows the
/// exchange rate (prefilled from the current official rate, P0.3), both
/// amounts, the implied rate and, when the entered rate differs from the
/// official one, a non-blocking warning. Recording asks for one final
/// confirmation and sends one keyed request; the server's
/// `X-Rate-Deviation-Warning` is shown on the detail that opens next.
class TransferFormScreen extends ConsumerStatefulWidget {
  const TransferFormScreen({super.key});

  @override
  ConsumerState<TransferFormScreen> createState() => _TransferFormScreenState();
}

/// A form that failed its own validators; the button must not look completed.
final class _InvalidForm implements Exception {
  const _InvalidForm();
}

/// The confirmation was dismissed; the button returns to normal.
final class _TransferCancelled implements Exception {
  const _TransferCancelled();
}

class _TransferFormScreenState extends ConsumerState<TransferFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _rate = TextEditingController();
  final TextEditingController _note = TextEditingController();

  String _fromAccountId = '';
  String _toAccountId = '';
  String? _prefilledRate;
  late BusinessDate _date = currentBusinessDate(ref.read(clockProvider).now());

  @override
  void dispose() {
    _amount.dispose();
    _rate.dispose();
    _note.dispose();
    super.dispose();
  }

  List<FinanceAccount> _activeAccounts() {
    return activeTransferAccounts(switch (ref.read(accountsProvider)) {
      AsyncData<List<FinanceAccount>>(:final value) => value,
      _ => const <FinanceAccount>[],
    });
  }

  OfficialRates _officialRates() {
    return officialRatesValue(ref.read(officialRatesProvider));
  }

  TransferFormSelection _selection({
    required List<FinanceAccount> activeAccounts,
    required OfficialRates rates,
    required SalesConfig? config,
    required String amountText,
    required String rateText,
  }) {
    return TransferFormSelection.resolve(
      activeAccounts: activeAccounts,
      rates: rates,
      config: config,
      fromAccountId: _fromAccountId,
      toAccountId: _toAccountId,
      amountText: amountText,
      rateText: rateText,
    );
  }

  void _selectAccount({required bool from, String? value}) {
    setState(() {
      if (from) {
        _fromAccountId = value ?? '';
      } else {
        _toAccountId = value ?? '';
      }
      _rate.clear();
      _prefilledRate = null;
    });
    _prefillOfficialRate();
  }

  void _prefillOfficialRate() {
    final String? official = _selection(
      activeAccounts: _activeAccounts(),
      rates: _officialRates(),
      config: ref.read(salesConfigProvider),
      amountText: '',
      rateText: '',
    ).officialRate;
    if (official == null) return;
    setState(() {
      _rate.text = official;
      _prefilledRate = official;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.financeWrite) ?? false;
    final List<FinanceAccount> activeAccounts = activeTransferAccounts(switch (ref.watch(
      accountsProvider,
    )) {
      AsyncData<List<FinanceAccount>>(:final value) => value,
      _ => const <FinanceAccount>[],
    });
    final OfficialRates rates = officialRatesValue(ref.watch(officialRatesProvider));
    final SalesConfig? config = ref.watch(salesConfigProvider);
    final String amountText = _amount.text.trim();
    final String rateText = _rate.text.trim();
    final TransferFormSelection selection = _selection(
      activeAccounts: activeAccounts,
      rates: rates,
      config: config,
      amountText: amountText,
      rateText: rateText,
    );
    final FinanceAccount? fromAccount = selection.fromAccount;
    final FinanceAccount? toAccount = selection.toAccount;
    final bool crossCurrency = selection.crossCurrency;
    final String? nonBaseCurrency = selection.nonBaseCurrency;
    final String baseCurrency = selection.baseCurrency;
    final String? officialRate = selection.officialRate;
    final TransferQuote? quote = selection.quote;
    final bool rateDiffers = selection.rateDiffers;

    // Prefill once per account pair, and once more if the official rates
    // arrive after the pair is chosen. An emptied field stays empty so the
    // rate validator can ask for one.
    if (crossCurrency &&
        officialRate != null &&
        _prefilledRate == null &&
        _rate.text.trim().isEmpty) {
      _rate.text = officialRate;
      _prefilledRate = officialRate;
    }

    String? rateHelper;
    if (crossCurrency) {
      if (nonBaseCurrency == null) {
        rateHelper = l10n.finance_transferUnsupportedCurrency;
      } else if (officialRate != null) {
        rateHelper = l10n.finance_transferOfficialRate(officialRate);
      } else {
        rateHelper = l10n.finance_transferNoOfficialRate;
      }
    }
    final String accountKey = activeAccounts.map((account) => account.accountId).join(',');

    return Scaffold(
      appBar: AppBar(title: Text(l10n.finance_transferCreateTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: ListView(
                padding: const EdgeInsets.all(BkdSpacing.md),
                children: <Widget>[
                  BkdCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (activeAccounts.isEmpty)
                          BkdKeyValueRow(
                            label: l10n.finance_transferFromAccount,
                            value: l10n.finance_transferNoAccounts,
                          )
                        else ...<Widget>[
                          TransferAccountDropdown(
                            fieldKey: const Key('finance_transfer_from_account'),
                            dropdownKey: ValueKey<String>(
                              'finance_transfer_from_${accountKey}_${selection.fromId}',
                            ),
                            label: l10n.finance_transferFromAccount,
                            hint: l10n.finance_transferChooseAccount,
                            accounts: activeAccounts,
                            initialValue: selection.fromId.isEmpty ? null : selection.fromId,
                            validator: (value) =>
                                value == null ||
                                    !activeAccounts.any((account) => account.accountId == value)
                                ? l10n.finance_fieldRequired
                                : null,
                            onChanged: (value) => _selectAccount(from: true, value: value),
                          ),
                          const SizedBox(height: BkdSpacing.sm),
                          TransferAccountDropdown(
                            fieldKey: const Key('finance_transfer_to_account'),
                            dropdownKey: ValueKey<String>(
                              'finance_transfer_to_${accountKey}_${selection.toId}',
                            ),
                            label: l10n.finance_transferToAccount,
                            hint: l10n.finance_transferChooseAccount,
                            accounts: activeAccounts,
                            initialValue: selection.toId.isEmpty ? null : selection.toId,
                            validator: (value) {
                              if (value == null ||
                                  !activeAccounts.any((account) => account.accountId == value)) {
                                return l10n.finance_fieldRequired;
                              }
                              if (value == _fromAccountId) {
                                return l10n.finance_transferSameAccount;
                              }
                              return null;
                            },
                            onChanged: (value) => _selectAccount(from: false, value: value),
                          ),
                        ],
                        const SizedBox(height: BkdSpacing.sm),
                        BkdNumericField(
                          key: const Key('finance_transfer_amount'),
                          controller: _amount,
                          label: l10n.finance_transferAmount,
                          suffixText: fromAccount?.currency,
                          kind: BkdNumericKind.money,
                          onChanged: (_) => setState(() {}),
                          validator: _validateAmount,
                        ),
                        BkdAnimatedReveal(
                          visible: crossCurrency,
                          child: Padding(
                            padding: const EdgeInsets.only(top: BkdSpacing.sm),
                            child: BkdNumericField(
                              key: const Key('finance_transfer_rate'),
                              controller: _rate,
                              label: l10n.finance_transferRate,
                              helperText: rateHelper,
                              suffixText: nonBaseCurrency == null
                                  ? null
                                  : '$baseCurrency/$nonBaseCurrency',
                              kind: BkdNumericKind.rate,
                              onChanged: (_) => setState(() {}),
                              validator: (value) => _validateRate(value, nonBase: nonBaseCurrency),
                            ),
                          ),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.finance_transferDate),
                          subtitle: Text(_date.iso8601),
                          onTap: _pickDate,
                          trailing: IconButton(
                            key: const Key('finance_transfer_date'),
                            tooltip: l10n.finance_transferDate,
                            icon: const Icon(Icons.event_outlined),
                            onPressed: _pickDate,
                          ),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('finance_transfer_note'),
                          controller: _note,
                          label: l10n.finance_transferNote,
                          maxLines: 3,
                          minLines: 2,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(TransferCreateWrite.noteMaxLength),
                          ],
                          validator: _validateNote,
                        ),
                      ],
                    ),
                  ),
                  BkdAnimatedReveal(
                    visible: fromAccount != null && toAccount != null,
                    child: fromAccount != null && toAccount != null
                        ? Padding(
                            padding: const EdgeInsets.only(top: BkdSpacing.md),
                            child: TransferPreviewCard(
                              key: const Key('finance_transfer_preview'),
                              fromAccount: fromAccount,
                              toAccount: toAccount,
                              amountText: amountText,
                              amountValid: selection.amountValid,
                              quote: quote,
                              crossCurrency: crossCurrency,
                              nonBaseCurrency: nonBaseCurrency,
                              baseCurrency: baseCurrency,
                              rateDiffers: rateDiffers,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  BkdIdempotentButton(
                    key: const Key('finance_transfer_save'),
                    label: l10n.finance_transferSave,
                    icon: Icons.swap_horiz,
                    expand: true,
                    onSubmit: canWrite ? _save : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final DateTime localNow = ref.read(clockProvider).now().toLocal();
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(localNow.year + 5, 12, 31),
      initialDate: DateTime(_date.year, _date.month, _date.day),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = currentBusinessDate(picked));
  }

  String? _validateAmount(String? value) {
    final l10n = AppLocalizations.of(context);
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return l10n.finance_fieldRequired;
    if (!TransferCreateWrite.amountPattern.hasMatch(text)) {
      return l10n.finance_fieldAmount;
    }
    return null;
  }

  String? _validateRate(String? value, {required String? nonBase}) {
    final l10n = AppLocalizations.of(context);
    if (nonBase == null) return l10n.finance_transferUnsupportedCurrency;
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return l10n.finance_transferRateRequired;
    if (!TransferCreateWrite.ratePattern.hasMatch(text)) {
      return l10n.finance_transferRateInvalid;
    }
    if (Decimal.parse(text) <= Decimal.zero) return l10n.finance_transferRateInvalid;
    return null;
  }

  String? _validateNote(String? value) {
    final l10n = AppLocalizations.of(context);
    final String text = value?.trim() ?? '';
    if (text.length > TransferCreateWrite.noteMaxLength) {
      return l10n.finance_transferNoteTooLong;
    }
    return null;
  }

  Future<void> _save(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) throw const _InvalidForm();

    final String fromAmount = _amount.text.trim();
    final String rateText = _rate.text.trim();
    final TransferFormSelection selection = _selection(
      activeAccounts: _activeAccounts(),
      rates: _officialRates(),
      config: ref.read(salesConfigProvider),
      amountText: fromAmount,
      rateText: rateText,
    );
    final FinanceAccount? from = selection.fromAccount;
    final FinanceAccount? to = selection.toAccount;
    if (from == null || to == null) {
      BkdSnackBars.error(context, l10n.finance_transferNoAccounts);
      throw const _InvalidForm();
    }
    if (from.accountId == to.accountId) {
      BkdSnackBars.error(context, l10n.finance_transferSameAccount);
      throw const _InvalidForm();
    }
    final TransferQuote? quote = selection.quote;
    if (quote == null) {
      final String message = switch (selection.quoteError!) {
        TransferQuoteError.unsupportedCurrency => l10n.finance_transferUnsupportedCurrency,
        TransferQuoteError.missingRate => l10n.finance_transferRateRequired,
      };
      BkdSnackBars.error(context, message);
      throw const _InvalidForm();
    }

    final bool cross = selection.crossCurrency;
    final String? note = _note.text.trim().isEmpty ? null : _note.text.trim();
    final TransferCreateWrite write = TransferCreateWrite(
      fromAccountId: from.accountId,
      toAccountId: to.accountId,
      fromAmount: fromAmount,
      fxRate: cross ? rateText : null,
      transferDate: _date,
      note: note,
    );

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => TransferConfirmDialog(
        fromAccount: from,
        toAccount: to,
        fromAmount: fromAmount,
        quote: quote,
        crossCurrency: cross,
        nonBaseCurrency: selection.nonBaseCurrency,
        baseCurrency: selection.baseCurrency,
        rateDiffers: selection.rateDiffers,
      ),
    );
    if (confirmed != true || !mounted) throw const _TransferCancelled();

    try {
      final TransferResult result = await ref
          .read(transferWritesProvider)
          .create(write, idempotencyKey: idempotencyKey);
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.finance_transferCreated);
      context.go(AppRoutes.transfer(result.transfer.transferId), extra: result.deviationWarning);
    } on Object catch (failure) {
      if (!mounted) return;
      final String message;
      if (failure is BusinessFailure && failure.businessCode == 'missing_rate') {
        message = l10n.finance_transferRateRequired;
      } else if (failure is AppFailure) {
        message = ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false);
      } else {
        message = l10n.error_unexpected;
      }
      BkdSnackBars.error(context, message);
      rethrow;
    }
  }
}
