import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../application/dashboard_controller.dart';
import '../domain/dashboard_snapshot.dart';
import 'dashboard_amounts.dart';
import 'dashboard_card_grid.dart';
import 'dashboard_part_card.dart';

/// The currency toggle and the five figures of the dashboard.
final class DashboardCards extends ConsumerWidget {
  const DashboardCards({super.key, required this.snapshot});

  final DashboardSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DashboardAmounts amounts = DashboardAmounts.forSnapshot(
      snapshot,
      settings: _settingsOf(ref),
      requested: ref.watch(dashboardCurrencyProvider),
    );
    final String? secondary = amounts.secondary;

    void retry() => ref.read(dashboardProvider.notifier).refresh();

    final List<Widget> cards = <Widget>[
      DashboardPartCard<Receivables>(
        label: l10n.dashboard_receivables,
        icon: Icons.account_balance_wallet_outlined,
        part: snapshot.receivables,
        onRetry: retry,
        value: (data) => amounts.convert(data.totalExposureBase),
        caption: (data) =>
            '${l10n.dashboard_customerCount(data.customers)} · '
            '${l10n.dashboard_overLimit(data.overLimit)}',
      ),
      DashboardPartCard<Payables>(
        label: l10n.dashboard_payables,
        icon: Icons.local_shipping_outlined,
        part: snapshot.payables,
        onRetry: retry,
        value: (data) => amounts.pick(data.payables),
      ),
      DashboardPartCard<StockValue>(
        label: l10n.dashboard_stockValue,
        icon: Icons.inventory_2_outlined,
        part: snapshot.stock,
        onRetry: retry,
        value: (data) => amounts.convert(data.valueBase),
        caption: (data) =>
            '${l10n.dashboard_itemCount(data.items)} · '
            '${l10n.dashboard_lowStock(data.lowStock)}',
      ),
      DashboardPartCard<Cash>(
        label: l10n.dashboard_cash,
        icon: Icons.savings_outlined,
        part: snapshot.cash,
        onRetry: retry,
        value: (data) => amounts.pick(data.totals),
      ),
      DashboardPartCard<TodaySales>(
        label: l10n.dashboard_todaySales,
        icon: Icons.trending_up,
        part: snapshot.todaySales,
        onRetry: retry,
        value: (data) => amounts.convert(data.revenueBase),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (amounts.canSwitch && secondary != null) ...<Widget>[
          BkdSegmentedSwitch<String>(
            segments: <BkdSegment<String>>[
              BkdSegment<String>(value: amounts.base, label: amounts.base),
              BkdSegment<String>(value: secondary, label: secondary),
            ],
            selected: amounts.selected,
            onChanged: (currency) => ref.read(dashboardCurrencyProvider.notifier).select(currency),
          ),
          const SizedBox(height: BkdSpacing.sm),
        ],
        DashboardCardGrid(
          children: <Widget>[
            for (var index = 0; index < cards.length; index++)
              BkdFadeSlideIn(
                duration: BkdMotion.fast,
                delay: BkdMotion.stagger * index,
                child: cards[index],
              ),
          ],
        ),
      ],
    );
  }
}

SystemConfig? _settingsOf(WidgetRef ref) => switch (ref.watch(systemConfigProvider)) {
  AsyncData<SystemConfig>(:final value) => value,
  _ => null,
};
