import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/bootstrap.dart';
import '../../../app/routes.dart';
import '../../sales/presentation/amount_text.dart';
import '../application/suppliers_controller.dart';
import '../domain/supplier_statement.dart';
import 'supplier_labels.dart';

/// One supplier's ledger in one currency (S5.1).
///
/// The opening and closing balances are the server's. Each entry shows the
/// balance after it, computed from those same signed amounts so the export can
/// carry a running total; the last row therefore equals the server's closing
/// balance.
class SupplierStatementScreen extends ConsumerStatefulWidget {
  const SupplierStatementScreen({super.key, required this.supplierId, this.initialCurrency});

  final String supplierId;

  /// A currency a deep link carried; the base currency wins otherwise.
  final String? initialCurrency;

  @override
  ConsumerState<SupplierStatementScreen> createState() => _SupplierStatementScreenState();
}

final class _SupplierStatementScreenState extends ConsumerState<SupplierStatementScreen> {
  String? _currency;
  bool _sharing = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final SystemConfig? config = switch (ref.watch(systemConfigProvider)) {
      AsyncData<SystemConfig>(:final value) => value,
      _ => null,
    };

    if (config == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.suppliers_statementTitle)),
        body: const BkdSkeletonList(itemCount: 8),
      );
    }

    final List<String> currencies = <String>[config.baseCurrency, config.secondaryCurrency];
    // A deep link may name a currency this deployment does not have; the
    // switch must still show one of its own segments.
    final String? requested = _currency ?? widget.initialCurrency;
    final String currency = currencies.contains(requested) ? requested! : config.baseCurrency;
    final SupplierStatementQuery query = SupplierStatementQuery(
      supplierId: widget.supplierId,
      currency: currency,
    );
    final AsyncValue<SupplierStatement> statement = ref.watch(supplierStatementProvider(query));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.suppliers_statementTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(BkdSpacing.md),
              children: <Widget>[
                BkdCurrencySwitch(
                  currencies: currencies,
                  selected: currency,
                  onChanged: (value) => setState(() => _currency = value),
                ),
                const SizedBox(height: BkdSpacing.md),
                switch (statement) {
                  AsyncData<SupplierStatement>(:final value) => _StatementBody(
                    statement: value,
                    sharing: _sharing,
                    onShare: () => _shareCsv(value),
                  ),
                  AsyncError<SupplierStatement>(:final error) => BkdAsyncView<SupplierStatement>(
                    state: error is ForbiddenFailure
                        ? const BkdAsyncForbidden<SupplierStatement>()
                        : BkdAsyncFailure<SupplierStatement>(
                            error is AppFailure ? error : const UnknownFailure(),
                            onRetry: () => ref.invalidate(supplierStatementProvider(query)),
                          ),
                    builder: (context, value) => const SizedBox.shrink(),
                  ),
                  _ => const BkdSkeletonList(itemCount: 8),
                },
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Renders the loaded statement as CSV and hands it to the device.
  ///
  /// The procurement route has no `format=CSV`, so this is not a second read:
  /// the document comes from the same entries (and the same running balance)
  /// the screen already shows.
  Future<void> _shareCsv(SupplierStatement statement) async {
    final l10n = AppLocalizations.of(context);
    final MoneyScale? scale = moneyScaleOf(ref);
    if (scale == null) {
      BkdSnackBars.error(context, l10n.suppliers_statementCsvFailed);
      return;
    }
    setState(() => _sharing = true);
    try {
      await ref.read(supplierCsvShareProvider)(statement.toCsv(scale));
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.suppliers_statementCsvCopied);
    } on Object {
      if (!mounted) return;
      BkdSnackBars.error(context, l10n.suppliers_statementCsvFailed);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }
}

/// The opening balance, the closing balance and the entries between them.
final class _StatementBody extends ConsumerWidget {
  const _StatementBody({required this.statement, required this.sharing, required this.onShare});

  final SupplierStatement statement;
  final bool sharing;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final MoneyScale? scale = moneyScaleOf(ref);
    final List<Money> running = scale == null ? const <Money>[] : statement.runningBalances(scale);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        BkdCard(
          child: Column(
            children: <Widget>[
              BkdKeyValueRow(label: l10n.suppliers_currency, value: statement.currency),
              BkdKeyValueRow(
                label: l10n.suppliers_opening,
                value: formatCurrencyAmount(ref, statement.openingBalance, statement.currency),
                emphasized: true,
              ),
              BkdKeyValueRow(
                label: l10n.suppliers_closing,
                value: formatCurrencyAmount(ref, statement.closingBalance, statement.currency),
                emphasized: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: BkdSpacing.sm),
        BkdButton(
          key: const Key('supplier_statement_share_csv'),
          label: l10n.suppliers_statementShareCsv,
          icon: Icons.ios_share_outlined,
          variant: BkdButtonVariant.secondary,
          loading: sharing,
          onPressed: onShare,
        ),
        if (statement.entries.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: BkdSpacing.lg),
            child: BkdEmptyState(
              icon: Icons.table_chart_outlined,
              message: l10n.suppliers_statementEmpty,
            ),
          )
        else ...<Widget>[
          BkdSectionHeader(title: l10n.suppliers_entries),
          BkdCard(
            child: Column(
              children: <Widget>[
                for (int index = 0; index < statement.entries.length; index++)
                  _EntryRow(
                    entry: statement.entries[index],
                    currency: statement.currency,
                    running: index < running.length ? running[index] : null,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// One ledger line: what happened, the signed amount, and the balance after it.
///
/// Positive is what we owe the supplier, so a purchase invoice reads as a plus
/// and a payment as a minus in the same column. The minus keeps its place in
/// RTL because the formatter isolates the number.
final class _EntryRow extends ConsumerWidget {
  const _EntryRow({required this.entry, required this.currency, this.running});

  final SupplierStatementEntry entry;
  final String currency;
  final Money? running;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final Money? running = this.running;
    final bool negative = entry.amount.trimLeft().startsWith('-');
    final DateFormatter dates = const DateFormatter(isolateNumbers: false);
    final String date = dates.businessDate(entry.businessDate);
    final String? note = entry.note;

    return BkdListTile(
      key: Key('supplier_statement_entry_${entry.entryId}'),
      title: supplierEntryLabel(l10n, entry.entryType),
      subtitle: note == null ? date : '$date · $note',
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Text(
            formatCurrencyAmount(ref, entry.amount, currency),
            style: BkdTextStyles.of(context).numericMedium
                .copyWith(color: negative ? theme.colorScheme.error : null),
          ),
          if (running != null)
            Text(
              const MoneyFormatter(isolateNumbers: false).format(running),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
        ],
      ),
      onTap: entry.opensInvoice
          ? () => context.push(AppRoutes.purchaseInvoice(entry.sourceId!))
          : null,
    );
  }
}
