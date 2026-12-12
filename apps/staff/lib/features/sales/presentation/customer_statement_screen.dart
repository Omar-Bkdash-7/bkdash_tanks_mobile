import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/bootstrap.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../application/statement_controller.dart';
import '../domain/statement.dart';
import 'amount_text.dart';
import 'customer_labels.dart';
import 'receipt_screen.dart';
import 'sales_document.dart';

/// One customer's ledger in one currency (S2.7).
///
/// The balance is the server's: the screen shows the opening balance, each
/// entry's signed amount with the balance after it, and the closing balance.
/// It never adds a total of its own, so a rounding rule cannot drift from the
/// backend's.
class CustomerStatementScreen extends ConsumerStatefulWidget {
  const CustomerStatementScreen({super.key, required this.customerId, this.initialCurrency});

  final String customerId;

  /// A currency a deep link carried; the base currency wins otherwise.
  final String? initialCurrency;

  @override
  ConsumerState<CustomerStatementScreen> createState() => _CustomerStatementScreenState();
}

final class _CustomerStatementScreenState extends ConsumerState<CustomerStatementScreen> {
  String? _currency;
  StatementRangePreset _preset = StatementRangePreset.thisMonth;

  /// A window from the date picker; it replaces the preset until a chip is
  /// tapped again.
  ({String? from, String? to})? _custom;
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
        appBar: AppBar(title: Text(l10n.customers_statementTitle)),
        body: const BkdSkeletonList(itemCount: 8),
      );
    }

    final List<String> currencies = <String>[config.baseCurrency, config.secondaryCurrency];
    final String currency = _currency ?? widget.initialCurrency ?? config.baseCurrency;
    final ({String? from, String? to}) window =
        _custom ??
        statementWindow(_preset, BusinessDate.fromDateTime(ref.watch(clockProvider).now()));
    final StatementQuery query = StatementQuery(
      customerId: widget.customerId,
      currency: currency,
      from: window.from,
      to: window.to,
    );
    final AsyncValue<CustomerStatement> statement = ref.watch(statementProvider(query));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.customers_statementTitle)),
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
                  onChanged: (value) => setState(() {
                    _currency = value;
                    _custom = null;
                  }),
                ),
                const SizedBox(height: BkdSpacing.sm),
                _RangeChips(
                  preset: _preset,
                  custom: _custom != null,
                  onPreset: (preset) => setState(() {
                    _preset = preset;
                    _custom = null;
                  }),
                  onCustom: _pickRange,
                ),
                const SizedBox(height: BkdSpacing.md),
                switch (statement) {
                  AsyncData<CustomerStatement>(:final value) => _StatementBody(
                    query: query,
                    statement: value,
                    sharing: _sharing,
                    onShare: () => _shareCsv(query),
                    onSharePdf: () => _openPdf(value),
                  ),
                  AsyncError<CustomerStatement>(:final error) => BkdAsyncView<CustomerStatement>(
                    state: error is ForbiddenFailure
                        ? const BkdAsyncForbidden<CustomerStatement>()
                        : BkdAsyncFailure<CustomerStatement>(
                            error is AppFailure ? error : const UnknownFailure(),
                            onRetry: () => ref.invalidate(statementProvider(query)),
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

  Future<void> _pickRange() async {
    final DateTime now = ref.read(clockProvider).now();
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDateRange: _custom == null
          ? null
          : DateTimeRange(
              start: BusinessDate.parse(_custom!.from ?? _custom!.to!).asUtcInstant,
              end: BusinessDate.parse(_custom!.to ?? _custom!.from!).asUtcInstant,
            ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _custom = (
        from: BusinessDate.fromDateTime(picked.start).iso8601,
        to: BusinessDate.fromDateTime(picked.end).iso8601,
      );
    });
  }

  /// The statement as a printable PDF (S3.5): the same page the receipt uses,
  /// so the Arabic shaping is Flutter's and not a second text engine's.
  void _openPdf(CustomerStatement statement) {
    final l10n = AppLocalizations.of(context);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ReceiptScreen(
          content: statementDocument(ref, l10n, statement),
          fileName: receiptFileName('statement', '${widget.customerId}_${statement.currency}'),
        ),
      ),
    );
  }

  Future<void> _shareCsv(StatementQuery query) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _sharing = true);
    try {
      final String csv = await ref.read(statementCsvProvider(query).future);
      await ref.read(statementShareProvider)(csv);
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.customers_statementCsvCopied);
    } on Object {
      if (!mounted) return;
      BkdSnackBars.error(context, l10n.customers_statementCsvFailed);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }
}

/// The preset chips and the custom action; one row that wraps on a phone.
final class _RangeChips extends StatelessWidget {
  const _RangeChips({
    required this.preset,
    required this.custom,
    required this.onPreset,
    required this.onCustom,
  });

  final StatementRangePreset preset;
  final bool custom;
  final ValueChanged<StatementRangePreset> onPreset;
  final VoidCallback onCustom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget chip(String label, bool selected, VoidCallback onTap, {Key? key}) => Padding(
      padding: const EdgeInsetsDirectional.only(end: BkdSpacing.xxs, bottom: BkdSpacing.xxs),
      child: FilterChip(
        key: key,
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );

    return Wrap(
      children: <Widget>[
        for (final StatementRangePreset value in StatementRangePreset.values)
          chip(
            switch (value) {
              StatementRangePreset.thisMonth => l10n.customers_statementThisMonth,
              StatementRangePreset.lastMonth => l10n.customers_statementLastMonth,
              StatementRangePreset.lastThirtyDays => l10n.customers_statementLastThirtyDays,
              StatementRangePreset.thisYear => l10n.customers_statementThisYear,
              StatementRangePreset.allTime => l10n.customers_statementAllTime,
            },
            !custom && preset == value,
            () => onPreset(value),
          ),
        chip(
          l10n.customers_statementCustom,
          custom,
          onCustom,
          key: const Key('statement_custom_range'),
        ),
      ],
    );
  }
}

/// The opening balance, the closing balance and the entries between them.
final class _StatementBody extends ConsumerWidget {
  const _StatementBody({
    required this.query,
    required this.statement,
    required this.sharing,
    required this.onShare,
    required this.onSharePdf,
  });

  final StatementQuery query;
  final CustomerStatement statement;
  final bool sharing;
  final VoidCallback onShare;
  final VoidCallback onSharePdf;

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
              BkdKeyValueRow(label: l10n.customers_statementCurrency, value: statement.currency),
              BkdKeyValueRow(
                label: l10n.customers_statementOpening,
                value: formatCurrencyAmount(ref, statement.openingBalance, statement.currency),
                emphasized: true,
              ),
              BkdKeyValueRow(
                label: l10n.customers_statementClosing,
                value: formatCurrencyAmount(ref, statement.closingBalance, statement.currency),
                emphasized: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: BkdSpacing.sm),
        BkdButton(
          key: const Key('statement_share_csv'),
          label: l10n.customers_statementShareCsv,
          icon: Icons.ios_share_outlined,
          variant: BkdButtonVariant.secondary,
          loading: sharing,
          onPressed: onShare,
        ),
        const SizedBox(height: BkdSpacing.xs),
        BkdButton(
          key: const Key('statement_share_pdf'),
          label: l10n.receipt_share,
          icon: Icons.picture_as_pdf_outlined,
          variant: BkdButtonVariant.secondary,
          onPressed: onSharePdf,
        ),
        if (statement.entries.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: BkdSpacing.lg),
            child: BkdEmptyState(
              icon: Icons.table_chart_outlined,
              message: l10n.customers_statementEmpty,
            ),
          )
        else ...<Widget>[
          BkdSectionHeader(title: l10n.customers_statementEntries),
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
/// A debit is positive and a credit is negative, so a payment reads as a minus
/// in the same column as the invoice it pays. The minus keeps its place in RTL
/// because the formatter isolates the number.
final class _EntryRow extends ConsumerWidget {
  const _EntryRow({required this.entry, required this.currency, this.running});

  final StatementEntry entry;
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
      key: Key('statement_entry_${entry.entryId}'),
      title: statementEntryLabel(l10n, entry.entryType),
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
      onTap: entry.opensInvoice ? () => context.go(AppRoutes.invoice(entry.sourceId!)) : null,
    );
  }
}
