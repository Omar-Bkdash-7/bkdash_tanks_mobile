import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../domain/statement.dart';

/// The currency, the period chips and the share action of the statement.
///
/// The widget holds no state: the screen owns the chosen currency, the preset
/// and the custom window, and rebuilds this header when one of them changes.
final class StatementHeader extends StatelessWidget {
  const StatementHeader({
    super.key,
    required this.currencies,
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

  final List<String> currencies;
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
    final ThemeData theme = Theme.of(context);
    final bool offline = BkdOfflineScope.of(context);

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
          currencies: currencies,
          selected: currency,
          onChanged: onCurrency,
        ),
        const SizedBox(height: BkdSpacing.sm),
        Text(l10n.statement_period, style: theme.textTheme.titleSmall),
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
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: BkdSpacing.sm),
        BkdButton(
          key: const Key('statement_share_csv'),
          label: l10n.statement_shareCsv,
          icon: Icons.ios_share_outlined,
          variant: BkdButtonVariant.secondary,
          loading: sharing,
          onPressed: offline ? null : onShare,
        ),
        if (offline) ...<Widget>[const SizedBox(height: BkdSpacing.xs), const BkdOfflineHint()],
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
