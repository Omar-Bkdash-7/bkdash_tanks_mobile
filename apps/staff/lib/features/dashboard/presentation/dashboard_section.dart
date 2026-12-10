import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:decimal/decimal.dart' show RationalExt;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/dashboard_controller.dart';
import '../domain/dashboard_snapshot.dart';

/// The five live figures of design 07 (`GET /v1/dashboard`).
///
/// A card whose service is down says so and offers a retry; the other four keep
/// their numbers. The section is absent without `reports:read`, and the reason
/// is stated once instead of leaving an unexplained gap.
class DashboardSection extends ConsumerWidget {
  const DashboardSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);

    if (permissions == null || !permissions.can(Permission.reportsRead)) {
      return BkdCard(
        child: Text(
          l10n.dashboard_forbidden,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      );
    }

    final AsyncValue<DashboardSnapshot> dashboard = ref.watch(dashboardProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: Text(l10n.dashboard_title, style: theme.textTheme.titleMedium)),
            if (dashboard.hasValue)
              Flexible(
                child: Text(
                  l10n.dashboard_asOf(
                    DateFormatter().dateTime(dashboard.requireValue.generatedAt.toLocal()),
                  ),
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: BkdSpacing.sm),
        switch (dashboard) {
          AsyncValue<DashboardSnapshot>(:final DashboardSnapshot value?) => _Cards(snapshot: value),
          AsyncValue<DashboardSnapshot>(error: final Object error?) => _DashboardFailure(
            error: error,
          ),
          _ => const _DashboardSkeleton(),
        },
      ],
    );
  }
}

final class _Cards extends ConsumerWidget {
  const _Cards({required this.snapshot});

  final DashboardSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final String base = snapshot.baseCurrency;
    final SystemConfig? settings = switch (ref.watch(systemConfigProvider)) {
      AsyncData<SystemConfig>(:final value) => value,
      _ => null,
    };
    final String? secondary = settings?.secondaryCurrency;
    final String selected = ref.watch(dashboardCurrencyProvider) ?? base;

    // The rate travels with the receivables part; without it a secondary view
    // would be an invented number, so the switch stays on the base currency.
    final String? fxRate = switch (snapshot.receivables) {
      DashboardAvailable<Receivables>(:final value) => value.fxRate,
      DashboardUnavailable<Receivables>() => null,
    };
    final bool canSwitch = secondary != null && secondary != base && fxRate != null;

    final _Amounts amounts = _Amounts(
      base: base,
      selected: canSwitch ? selected : base,
      scale: settings == null
          ? null
          : MoneyScale(
              baseCurrency: settings.baseCurrency,
              baseDecimals: settings.money.amountDecimals,
              secondaryCurrency: settings.secondaryCurrency,
              secondaryDecimals: settings.money.amountDecimals,
            ),
      rate: canSwitch ? fxRate : null,
    );

    void retry() => ref.read(dashboardProvider.notifier).refresh();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (canSwitch) ...<Widget>[
          BkdSegmentedSwitch<String>(
            segments: <BkdSegment<String>>[
              BkdSegment<String>(value: base, label: base),
              BkdSegment<String>(value: secondary, label: secondary),
            ],
            selected: amounts.selected,
            onChanged: (currency) => ref.read(dashboardCurrencyProvider.notifier).select(currency),
          ),
          const SizedBox(height: BkdSpacing.sm),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final double cardWidth = width >= 560 ? (width - BkdSpacing.sm) / 2 : width;
            return Wrap(
              spacing: BkdSpacing.sm,
              runSpacing: BkdSpacing.sm,
              children: <Widget>[
                _card<Receivables>(
                  context,
                  width: cardWidth,
                  label: l10n.dashboard_receivables,
                  icon: Icons.account_balance_wallet_outlined,
                  part: snapshot.receivables,
                  onRetry: retry,
                  value: (data) => amounts.convert(data.totalExposureBase),
                  caption: (data) =>
                      '${l10n.dashboard_customerCount(data.customers)} · '
                      '${l10n.dashboard_overLimit(data.overLimit)}',
                ),
                _card<Payables>(
                  context,
                  width: cardWidth,
                  label: l10n.dashboard_payables,
                  icon: Icons.local_shipping_outlined,
                  part: snapshot.payables,
                  onRetry: retry,
                  value: (data) => amounts.pick(data.payables),
                ),
                _card<StockValue>(
                  context,
                  width: cardWidth,
                  label: l10n.dashboard_stockValue,
                  icon: Icons.inventory_2_outlined,
                  part: snapshot.stock,
                  onRetry: retry,
                  value: (data) => amounts.convert(data.valueBase),
                  caption: (data) =>
                      '${l10n.dashboard_itemCount(data.items)} · '
                      '${l10n.dashboard_lowStock(data.lowStock)}',
                ),
                _card<Cash>(
                  context,
                  width: cardWidth,
                  label: l10n.dashboard_cash,
                  icon: Icons.savings_outlined,
                  part: snapshot.cash,
                  onRetry: retry,
                  value: (data) => amounts.pick(data.totals),
                ),
                _card<TodaySales>(
                  context,
                  width: cardWidth,
                  label: l10n.dashboard_todaySales,
                  icon: Icons.trending_up,
                  part: snapshot.todaySales,
                  onRetry: retry,
                  value: (data) => amounts.convert(data.revenueBase),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  /// One card: the value, or what is missing and how to try again.
  ///
  /// The value arrives already formatted and already in the selected currency,
  /// so a card cannot show a number without its code or mix the two.
  Widget _card<T>(
    BuildContext context, {
    required double width,
    required String label,
    required IconData icon,
    required DashboardPart<T> part,
    required VoidCallback onRetry,
    required String Function(T data) value,
    String Function(T data)? caption,
  }) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (part is DashboardUnavailable<T>) {
      return SizedBox(
        width: width,
        child: BkdCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _label(context, label, icon),
              const SizedBox(height: BkdSpacing.xs),
              Text(
                l10n.dashboard_partUnavailable,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              TextButton(onPressed: onRetry, child: Text(l10n.common_actionRetry)),
            ],
          ),
        ),
      );
    }

    final T data = (part as DashboardAvailable<T>).value;
    return SizedBox(
      width: width,
      child: BkdStatCard(
        label: label,
        icon: icon,
        value: value(data),
        deltaLabel: caption?.call(data),
        trend: BkdTrend.flat,
      ),
    );
  }

  Widget _label(BuildContext context, String label, IconData icon) {
    final theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: BkdSpacing.xxs),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

/// Formats the dashboard's amounts once, in the currency the toggle selected.
final class _Amounts {
  const _Amounts({
    required this.base,
    required this.selected,
    required this.scale,
    required this.rate,
  });

  final String base;
  final String selected;
  final MoneyScale? scale;

  /// The official rate: base-currency units per one secondary-currency unit
  /// (the direction the server converts secondary balances with). A base
  /// amount therefore becomes secondary by division.
  final String? rate;

  /// A base-currency amount, converted when the secondary view is on.
  String convert(String value) {
    final MoneyScale? moneyScale = scale;
    if (moneyScale == null) return value;
    try {
      final Decimal amount = parseDecimal(value, label: base, maxDecimals: 4);
      if (selected == base || rate == null) {
        return MoneyFormatter().format(Money(amount, base, moneyScale));
      }
      final Decimal converted = (amount / parseDecimal(rate!, label: 'rate', maxDecimals: 6))
          .toDecimal(scaleOnInfinitePrecision: 6);
      return MoneyFormatter().format(Money(converted, selected, moneyScale));
    } on FormatException {
      return value;
    } on MoneyException {
      return value;
    }
  }

  /// The entry of [amounts] in the selected currency, or the first one when the
  /// section has no such entry.
  String pick(List<CurrencyAmount> amounts) {
    if (amounts.isEmpty) return '—';
    for (final amount in amounts) {
      if (amount.currency.toUpperCase() == selected.toUpperCase()) {
        return format(amount.outstanding, amount.currency);
      }
    }
    return format(amounts.first.outstanding, amounts.first.currency);
  }

  String format(String value, String currency) {
    final MoneyScale? moneyScale = scale;
    if (moneyScale == null || !moneyScale.knows(currency)) return value;
    try {
      return MoneyFormatter().format(Money.parse(value, currency, moneyScale));
    } on MoneyException {
      return value;
    }
  }
}

final class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    // Mirror the five live cards, including the two-column tablet layout, so
    // the home does not jump when the figures replace the placeholders.
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final double cardWidth = width >= 560 ? (width - BkdSpacing.sm) / 2 : width;
        return Wrap(
          spacing: BkdSpacing.sm,
          runSpacing: BkdSpacing.sm,
          children: <Widget>[
            for (var index = 0; index < 5; index++)
              SizedBox(
                width: cardWidth,
                child: const BkdSkeleton(height: 96, borderRadius: BkdRadii.mdAll),
              ),
          ],
        );
      },
    );
  }
}

final class _DashboardFailure extends ConsumerWidget {
  const _DashboardFailure({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String message = error is AppFailure
        ? (error as AppFailure).message ?? l10n.error_unexpected
        : l10n.error_unexpected;
    return BkdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: BkdSpacing.xs),
          TextButton(
            onPressed: () => ref.read(dashboardProvider.notifier).refresh(),
            child: Text(l10n.common_actionRetry),
          ),
        ],
      ),
    );
  }
}
