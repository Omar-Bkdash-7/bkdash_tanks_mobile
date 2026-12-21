import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../sales/application/sales_config.dart';
import '../application/rates_controller.dart';
import '../domain/exchange_rate.dart';
import 'finance_labels.dart';

/// The exchange rates screen of S8.4: the current official rate per configured
/// currency, the rate history log and the add action.
///
/// Reading needs `finance:read`; recording a new rate needs `rates:write`.
/// Without `rates:write` the screen stays read-only and the add action is
/// hidden.
class RatesScreen extends ConsumerWidget {
  const RatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canRead = permissions?.can(Permission.financeRead) ?? false;
    final bool canWrite = permissions?.can(Permission.ratesWrite) ?? false;
    final RatesState state = ref.watch(ratesControllerProvider);
    final RatesController controller = ref.read(ratesControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.finance_ratesTitle)),
      floatingActionButton: canRead && canWrite && !state.forbidden
          ? FloatingActionButton.extended(
              key: const Key('finance_rate_new'),
              onPressed: () => context.push(AppRoutes.rateNew),
              icon: const Icon(Icons.add),
              label: Text(l10n.finance_newRate),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: _body(context, ref, l10n, state, controller, canRead),
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    RatesState state,
    RatesController controller,
    bool canRead,
  ) {
    if (!canRead || state.forbidden) {
      return const BkdForbiddenState();
    }
    if (state.loadingFirstPage) {
      return const BkdSkeletonList(itemCount: 6);
    }
    if (!state.loaded && state.failure != null) {
      if (state.failure is NetworkFailure) return BkdOfflineState(onRetry: controller.refresh);
      return BkdErrorState(
        message: state.failure!.message,
        supportCode: state.failure!.correlationId,
        onRetry: controller.refresh,
      );
    }

    final List<String> configured = salesCurrencies(ref);
    final String base = state.current.baseCurrency.isNotEmpty
        ? state.current.baseCurrency
        : configured.isNotEmpty
        ? configured.first
        : 'SYP';
    final List<String> currencies = <String>[];
    for (final currency in <String>[
      ...configured,
      ...state.current.rates.map((rate) => rate.currency),
    ]) {
      if (currency != base && !currencies.contains(currency)) currencies.add(currency);
    }
    final DateTime now = ref.read(clockProvider).now();

    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(BkdSpacing.md),
        children: <Widget>[
          BkdCard(
            key: const Key('finance_current_rates'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.finance_currentRatesTitle, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: BkdSpacing.xs),
                BkdKeyValueRow(label: l10n.finance_baseCurrency, value: base),
                for (final currency in currencies)
                  _CurrentRateRow(
                    currency: currency,
                    base: base,
                    snapshot: state.current.snapshotOf(currency),
                  ),
              ],
            ),
          ),
          const SizedBox(height: BkdSpacing.lg),
          BkdSectionHeader(title: l10n.finance_rateHistoryTitle),
          const SizedBox(height: BkdSpacing.xs),
          if (state.history.isEmpty)
            BkdCard(
              key: const Key('finance_rate_history_empty'),
              child: BkdEmptyState(title: l10n.finance_rateHistoryEmpty, icon: Icons.history),
            )
          else ...<Widget>[
            for (final record in state.history)
              Padding(
                padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
                child: _HistoryRow(
                  record: record,
                  base: base,
                  scheduled: record.effectiveAt.isAfter(now),
                ),
              ),
            if (state.moreFailure != null)
              Padding(
                padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
                child: Text(
                  l10n.finance_rateLoadMoreError,
                  key: const Key('finance_rate_load_more_error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (state.hasMore)
              BkdButton(
                key: const Key('finance_rate_load_more'),
                label: l10n.finance_rateLoadMore,
                icon: Icons.expand_more,
                variant: BkdButtonVariant.secondary,
                loading: state.loadingMore,
                expand: true,
                onPressed: controller.loadMore,
              ),
          ],
        ],
      ),
    );
  }
}

final class _CurrentRateRow extends StatelessWidget {
  const _CurrentRateRow({required this.currency, required this.base, required this.snapshot});

  final String currency;
  final String base;
  final ExchangeRateSnapshot? snapshot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ExchangeRateSnapshot? rate = snapshot;
    return Padding(
      key: Key('finance_rate_current_$currency'),
      padding: const EdgeInsets.only(top: BkdSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          BkdKeyValueRow(
            label: currency,
            value: rate == null
                ? l10n.finance_rateMissing
                : l10n.finance_rateValue(currency, rate.rate, base),
          ),
          if (rate != null)
            Text(
              l10n.finance_rateEffectiveAt(formatRateEffectiveAt(rate.effectiveAt)),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}

final class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.record, required this.base, required this.scheduled});

  final ExchangeRateRecord record;
  final String base;
  final bool scheduled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return BkdCard(
      key: Key('finance_rate_row_${record.id}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.finance_rateValue(record.currency, record.rate, base),
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: BkdSpacing.xxs),
                Text(
                  l10n.finance_rateEffectiveAt(formatRateEffectiveAt(record.effectiveAt)),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (scheduled) BkdStatusChip(label: l10n.finance_rateScheduled, tone: BkdTone.info),
        ],
      ),
    );
  }
}
