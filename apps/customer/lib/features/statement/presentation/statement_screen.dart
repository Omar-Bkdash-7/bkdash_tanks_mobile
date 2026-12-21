import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../../../app/failure_messages.dart';
import '../../../app/formatting.dart';
import '../../../app/providers.dart';
import '../../orders/domain/checkout_rules.dart';
import '../application/statement_providers.dart';
import '../domain/statement.dart';
import 'statement_entry_row.dart';
import 'statement_header.dart';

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
                    child: StatementHeader(
                      currencies: currencies,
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
                  AsyncData<CustomerStatement>(:final value) => _statementSlivers(query, value),
                  AsyncError<CustomerStatement>(:final error) => <Widget>[
                    SliverPadding(
                      padding: const EdgeInsets.all(BkdSpacing.md),
                      sliver: SliverToBoxAdapter(
                        child: error is NetworkFailure
                            ? BkdOfflineState(
                                onRetry: () => ref.invalidate(statementProvider(query)),
                              )
                            : BkdErrorState(
                                title: l10n.statement_loadFailed,
                                message: failureMessage(
                                  l10n,
                                  error is AppFailure ? error : const UnknownFailure(),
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
  List<Widget> _statementSlivers(StatementQuery query, CustomerStatement statement) {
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
                child: StatementEntryRow(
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
