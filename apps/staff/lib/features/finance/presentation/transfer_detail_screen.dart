import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sales/presentation/amount_text.dart';
import '../application/accounts_controller.dart';
import '../application/transfers_controller.dart';
import '../domain/account.dart';
import '../domain/transfer.dart';
import 'finance_labels.dart';
import 'finance_warning_bar.dart';

/// One transfer (S8.3): the recorded snapshot with both accounts and amounts,
/// the rate, the date, the note and, when the gateway sent one, its deviation
/// warning.
class TransferDetailScreen extends ConsumerWidget {
  const TransferDetailScreen({super.key, required this.transferId, this.deviationWarning});

  final String transferId;

  /// The raw `X-Rate-Deviation-Warning` of the create answer, passed along the
  /// route when this screen opens straight after recording.
  final String? deviationWarning;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<AccountTransfer> transfer = ref.watch(transferProvider(transferId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.finance_transferDetailTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (transfer) {
              AsyncData<AccountTransfer>(:final value) => _TransferDetailBody(
                transfer: value,
                deviationWarning: deviationWarning,
              ),
              AsyncError<AccountTransfer>(:final error) => Padding(
                padding: const EdgeInsets.all(BkdSpacing.lg),
                child: BkdAsyncView<AccountTransfer>(
                  state: error is ForbiddenFailure
                      ? const BkdAsyncForbidden<AccountTransfer>()
                      : BkdAsyncFailure<AccountTransfer>(
                          error is AppFailure ? error : const UnknownFailure(),
                          onRetry: () => ref.invalidate(transferProvider(transferId)),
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

final class _TransferDetailBody extends ConsumerWidget {
  const _TransferDetailBody({required this.transfer, this.deviationWarning});

  final AccountTransfer transfer;
  final String? deviationWarning;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final List<FinanceAccount> accounts = switch (ref.watch(accountsProvider)) {
      AsyncData<List<FinanceAccount>>(:final value) => value,
      _ => const <FinanceAccount>[],
    };
    String accountLabel(String accountId) {
      for (final account in accounts) {
        if (account.accountId == accountId) return account.label;
      }
      return accountId;
    }

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        if (deviationWarning != null) ...<Widget>[
          FinanceWarningBar(key: const Key('transfer_detail_warning'), message: deviationWarning!),
          const SizedBox(height: BkdSpacing.md),
        ],
        BkdCard(
          key: Key('transfer_detail_${transfer.transferId}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(child: Text(transfer.docNo, style: theme.textTheme.titleMedium)),
                  BkdStatusChip(
                    label: financeTransferStatusLabel(l10n, transfer.status),
                    tone: financeTransferStatusTone(transfer.status),
                  ),
                ],
              ),
              const SizedBox(height: BkdSpacing.sm),
              BkdKeyValueRow(
                key: const Key('transfer_detail_from_account'),
                label: l10n.finance_transferFromAccount,
                value: accountLabel(transfer.fromAccountId),
              ),
              BkdKeyValueRow(
                key: const Key('transfer_detail_to_account'),
                label: l10n.finance_transferToAccount,
                value: accountLabel(transfer.toAccountId),
              ),
              BkdKeyValueRow(
                key: const Key('transfer_detail_from_amount'),
                label: l10n.finance_transferFromAmount,
                value: formatAmountWithCurrency(ref, transfer.fromAmount, transfer.fromCurrency),
                emphasized: true,
              ),
              BkdKeyValueRow(
                key: const Key('transfer_detail_to_amount'),
                label: l10n.finance_transferToAmount,
                value: formatAmountWithCurrency(ref, transfer.toAmount, transfer.toCurrency),
                emphasized: true,
              ),
              BkdKeyValueRow(
                key: const Key('transfer_detail_rate'),
                label: l10n.finance_transferRate,
                value: transfer.fxRate,
              ),
              BkdKeyValueRow(
                key: const Key('transfer_detail_date'),
                label: l10n.finance_transferDate,
                value: transfer.transferDate.iso8601,
              ),
              if (transfer.note case final String note)
                BkdKeyValueRow(
                  key: const Key('transfer_detail_note'),
                  label: l10n.finance_transferNote,
                  value: note,
                ),
              if (transfer.voidedAt case final String voidedAt)
                BkdKeyValueRow(
                  key: const Key('transfer_detail_voided_at'),
                  label: l10n.finance_transferVoidedAt,
                  value: voidedAt,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
