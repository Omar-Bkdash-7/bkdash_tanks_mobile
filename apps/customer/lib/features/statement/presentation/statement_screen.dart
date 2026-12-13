import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../../../app/formatting.dart';
import '../../../app/providers.dart';
import '../../orders/domain/checkout_rules.dart';
import '../application/statement_providers.dart';
import '../domain/statement.dart';

/// The statement branch: one currency and one window of the customer's ledger.
///
/// The server owns the opening and closing balances; the screen adds only the
/// running balance after each row, from the same signed amounts, so a rounding
/// rule cannot drift from the backend's. The rows live in a lazy sliver: a long
/// history scrolls without building the whole document.
class StatementScreen extends ConsumerStatefulWidget {
  const StatementScreen({super.key});

  @override
  ConsumerState<StatementScreen> createState() => _StatementScreenState();
}

class _StatementScreenState extends ConsumerState<StatementScreen> {
  String? _currency;
  StatementRangePreset _preset = StatementRangePreset.thisMonth;

  /// A window from the date picker; it replaces the preset until a chip is
  /// tapped again.
  ({String? from, String? to})? _custom;
  bool _sharing = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<Bootstrap> bootstrap = ref.watch(bootstrapProvider);
    if (!bootstrap.hasValue) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.statement_title)),
        body: const BkdSkeletonList(itemCount: 8),
      );
    }

    final SystemConfig config = bootstrap.requireValue.systemConfig;
    final List<String> currencies = config.currencies;
    final String currency = _currency != null && currencies.contains(_currency)
        ? _currency!
        : config.baseCurrency;
    final FactoryCalendar calendar = ref.watch(statementCalendarProvider);
    final BusinessDate today = calendar.today(ref.watch(clockProvider).now());
    final ({String? from, String? to}) window = _custom ?? statementWindow(_preset, today);
    final StatementQuery query = StatementQuery(
      currency: currency,
      from: window.from,
      to: window.to,
    );
    final AsyncValue<CustomerStatement> statement = ref.watch(statementProvider(query));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.statement_title),
        actions: <Widget>[
          IconButton(
            key: const Key('statement_refresh'),
            tooltip: l10n.common_actionRetry,
            onPressed: () => ref.invalidate(statementProvider(query)),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: CustomScrollView(
              slivers: <Widget>[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    BkdSpacing.md,
                    BkdSpacing.md,
                    BkdSpacing.md,
                    BkdSpacing.sm,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: _Header(
                      config: config,
                      currency: currency,
                      onCurrency: (value) => setState(() => _currency = value),
                      preset: _preset,
                      custom: _custom,
                      today: today,
                      dates: ref.watch(dateFormatterProvider),
                      onPreset: (preset) => setState(() {
                        _preset = preset;
                        _custom = null;
                      }),
                      onCustom: _pickRange,
                      sharing: _sharing,
                      onShare: () => _share(query),
                    ),
                  ),
                ),
                ...switch (statement) {
                  AsyncData<CustomerStatement>(:final value) => _statementSlivers(
                    context,
                    ref,
                    query,
                    value,
                  ),
                  AsyncError<CustomerStatement>(:final error) => <Widget>[
                    SliverPadding(
                      padding: const EdgeInsets.all(BkdSpacing.md),
                      sliver: SliverToBoxAdapter(
                        child: BkdErrorState(
                          title: l10n.statement_loadFailed,
                          message: ErrorMessageResolver(l10n).forFailure(
                            error is AppFailure ? error : const UnknownFailure(),
                            includeSupportCode: false,
                          ),
                          supportCode: error is AppFailure ? error.correlationId : null,
                          onRetry: () => ref.invalidate(statementProvider(query)),
                        ),
                      ),
                    ),
                  ],
                  _ => <Widget>[
                    const SliverPadding(
                      padding: EdgeInsets.all(BkdSpacing.md),
                      sliver: SliverToBoxAdapter(child: BkdSkeletonList(itemCount: 8)),
                    ),
                  ],
                },
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The balances and the lazy list of entries, or the empty-range state.
  List<Widget> _statementSlivers(
    BuildContext context,
    WidgetRef ref,
    StatementQuery query,
    CustomerStatement statement,
  ) {
    final l10n = AppLocalizations.of(context);
    final MoneyScale scale = ref.watch(moneyScaleProvider);
    final MoneyFormatter formatter = ref.watch(moneyFormatterProvider);
    final DateFormatter dates = ref.watch(dateFormatterProvider);
    final List<Money> running = statement.runningBalances(scale);

    return <Widget>[
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.md),
        sliver: SliverToBoxAdapter(
          child: BkdCard(
            child: Column(
              children: <Widget>[
                BkdKeyValueRow(
                  label: l10n.statement_opening,
                  value: '${formatter.format(statement.opening(scale))} ${statement.currency}',
                  emphasized: true,
                ),
                const SizedBox(height: BkdSpacing.xxs),
                BkdKeyValueRow(
                  label: l10n.statement_closing,
                  value: '${formatter.format(statement.closing(scale))} ${statement.currency}',
                  emphasized: true,
                ),
              ],
            ),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          BkdSpacing.md,
          BkdSpacing.md,
          BkdSpacing.md,
          BkdSpacing.xs,
        ),
        sliver: SliverToBoxAdapter(
          child: BkdSectionHeader(
            title: l10n.statement_entries,
            subtitle: l10n.statement_entryCount(statement.entries.length),
          ),
        ),
      ),
      if (statement.isEmpty)
        SliverPadding(
          padding: const EdgeInsets.all(BkdSpacing.md),
          sliver: SliverToBoxAdapter(
            child: BkdEmptyState(
              key: const Key('statement_empty'),
              icon: Icons.receipt_long_outlined,
              title: l10n.statement_emptyTitle,
              message: l10n.statement_emptyBody,
            ),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(BkdSpacing.md, 0, BkdSpacing.md, BkdSpacing.md),
          sliver: SliverList.builder(
            // A long statement must not build every row before the first
            // frame; the sliver builds only what is near the viewport.
            itemCount: statement.entries.length,
            itemBuilder: (BuildContext context, int index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
                child: _EntryRow(
                  key: ValueKey<String>('statement_entry_${statement.entries[index].entryId}'),
                  entry: statement.entries[index],
                  currency: statement.currency,
                  scale: scale,
                  running: index < running.length ? running[index] : null,
                  formatter: formatter,
                  dates: dates,
                ),
              );
            },
          ),
        ),
    ];
  }

  Future<void> _share(StatementQuery query) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _sharing = true);
    try {
      final String csv = await ref.read(statementCsvProvider(query).future);
      await ref.read(statementShareProvider)(
        csv: csv,
        fileName: _fileName(query),
        subject: l10n.statement_shareSubject(query.currency),
      );
    } on Object {
      if (!mounted) return;
      BkdSnackBars.error(context, l10n.statement_shareFailed);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  /// A stable, PII-free name: the currency and the two bounds of the window.
  String _fileName(StatementQuery query) {
    final String from = query.from ?? 'start';
    final String to = query.to ?? 'today';
    return 'statement-${query.currency}-${from}_$to.csv';
  }

  Future<void> _pickRange() async {
    final BusinessDate today = ref
        .read(statementCalendarProvider)
        .today(ref.read(clockProvider).now());
    final ({String? from, String? to}) current = _custom ?? statementWindow(_preset, today);
    // The picker works in local calendar dates. Building them from the business
    // date's fields keeps the chosen day from shifting when the phone's zone is
    // not the factory's.
    DateTime localDate(BusinessDate date) => DateTime(date.year, date.month, date.day);
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: localDate(today),
      initialDateRange: DateTimeRange(
        start: localDate(BusinessDate.parse(current.from ?? '2020-01-01')),
        end: localDate(BusinessDate.parse(current.to ?? today.iso8601)),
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
}

/// The currency, the period chips and the share action.
final class _Header extends StatelessWidget {
  const _Header({
    required this.config,
    required this.currency,
    required this.onCurrency,
    required this.preset,
    required this.custom,
    required this.today,
    required this.dates,
    required this.onPreset,
    required this.onCustom,
    required this.sharing,
    required this.onShare,
  });

  final SystemConfig config;
  final String currency;
  final ValueChanged<String> onCurrency;
  final StatementRangePreset preset;
  final ({String? from, String? to})? custom;
  final BusinessDate today;
  final DateFormatter dates;
  final ValueChanged<StatementRangePreset> onPreset;
  final VoidCallback onCustom;
  final bool sharing;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ({String? from, String? to}) window = custom ?? statementWindow(preset, today);
    final String period = _periodLabel(l10n, dates, window);

    Widget chip(String label, bool selected, VoidCallback onTap, Key key) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(end: BkdSpacing.xxs, bottom: BkdSpacing.xxs),
        child: FilterChip(
          key: key,
          label: Text(label),
          selected: selected,
          onSelected: (_) => onTap(),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        BkdCurrencySwitch(
          key: const Key('statement_currency'),
          currencies: config.currencies,
          selected: currency,
          onChanged: onCurrency,
        ),
        const SizedBox(height: BkdSpacing.sm),
        Text(l10n.statement_period, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: BkdSpacing.xxs),
        Wrap(
          children: <Widget>[
            chip(
              l10n.statement_thisMonth,
              custom == null && preset == StatementRangePreset.thisMonth,
              () => onPreset(StatementRangePreset.thisMonth),
              const Key('statement_preset_this_month'),
            ),
            chip(
              l10n.statement_lastThirtyDays,
              custom == null && preset == StatementRangePreset.lastThirtyDays,
              () => onPreset(StatementRangePreset.lastThirtyDays),
              const Key('statement_preset_30_days'),
            ),
            chip(
              l10n.statement_lastNinetyDays,
              custom == null && preset == StatementRangePreset.lastNinetyDays,
              () => onPreset(StatementRangePreset.lastNinetyDays),
              const Key('statement_preset_90_days'),
            ),
            chip(
              l10n.statement_customRange,
              custom != null,
              onCustom,
              const Key('statement_custom_range'),
            ),
          ],
        ),
        const SizedBox(height: BkdSpacing.xxs),
        Text(
          period,
          key: const Key('statement_period_label'),
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: BkdSpacing.sm),
        BkdButton(
          key: const Key('statement_share_csv'),
          label: l10n.statement_shareCsv,
          icon: Icons.ios_share_outlined,
          variant: BkdButtonVariant.secondary,
          loading: sharing,
          onPressed: onShare,
        ),
      ],
    );
  }

  String _periodLabel(
    AppLocalizations l10n,
    DateFormatter dates,
    ({String? from, String? to}) window,
  ) {
    final String? from = window.from;
    final String? to = window.to;
    if (from == null && to == null) return l10n.statement_periodAll;
    final String start = from == null ? '' : dates.businessDate(BusinessDate.parse(from));
    final String end = to == null
        ? l10n.statement_untilToday
        : dates.businessDate(BusinessDate.parse(to));
    if (start.isEmpty) return end;
    if (to == null) return l10n.statement_periodFrom(start);
    return l10n.statement_periodRange(start, end);
  }
}

/// One ledger line: what happened, the signed amount, and the balance after it.
final class _EntryRow extends StatelessWidget {
  const _EntryRow({
    super.key,
    required this.entry,
    required this.currency,
    required this.scale,
    required this.running,
    required this.formatter,
    required this.dates,
  });

  final StatementEntry entry;
  final String currency;
  final MoneyScale scale;
  final Money? running;
  final MoneyFormatter formatter;
  final DateFormatter dates;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final String date = dates.businessDate(entry.businessDate);
    final String? note = entry.note;
    final Money amount = Money.parse(entry.amount, currency, scale);
    final bool negative = amount.isNegative;

    return BkdCard(
      padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.sm, vertical: BkdSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(_typeLabel(l10n, entry.entryType), style: theme.textTheme.bodyMedium),
                    const SizedBox(height: BkdSpacing.xxs),
                    Text(
                      note == null ? date : '$date · $note',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: BkdSpacing.xs),
              Text(
                '${formatter.format(amount)} $currency',
                textAlign: TextAlign.end,
                style: BkdTextStyles.of(context).numericMedium
                    .copyWith(color: negative ? theme.colorScheme.error : null),
              ),
            ],
          ),
          if (running != null) ...<Widget>[
            const SizedBox(height: BkdSpacing.xxs),
            // A full-width line: the label is long in Arabic and at large text
            // scales, and it must not compete with the amount for the row.
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                '${l10n.statement_runningBalance}: '
                '${formatter.format(running!)} $currency',
                textAlign: TextAlign.end,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// The document-type label of the shared ledger vocabulary.
  static String _typeLabel(AppLocalizations l10n, StatementEntryType type) {
    return switch (type) {
      StatementEntryType.openingBalance => l10n.customers_entryOpening,
      StatementEntryType.invoice => l10n.customers_entryInvoice,
      StatementEntryType.invoiceCancel => l10n.customers_entryInvoiceCancel,
      StatementEntryType.payment => l10n.customers_entryPayment,
      StatementEntryType.paymentVoid => l10n.customers_entryPaymentVoid,
      StatementEntryType.returnCredit => l10n.customers_entryReturnCredit,
      StatementEntryType.adjustment => l10n.customers_entryAdjustment,
      StatementEntryType.writeOff => l10n.customers_entryWriteOff,
      StatementEntryType.unknown => l10n.statement_entryOther,
    };
  }
}
