import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/financial_reports_controller.dart';

/// Formats the "as of" receive instant in local time for a report.
String reportAsOfText(AppLocalizations l10n, DateTime instant) {
  return l10n.finance_reportAsOf(DateFormatter().dateTime(instant.toLocal()));
}

/// The file name stem of a report's CSV and PDF shares.
String reportFileName(String report, String from, String to) {
  String safe(String value) => value.replaceAll(RegExp(r'[^0-9A-Za-z_-]'), '-');
  return '${report}_${safe(from)}_${safe(to)}';
}

/// The async frame every tab shares: skeleton, forbidden, failure with retry,
/// then the tab's own body.
final class FinancialReportFrame<T> extends ConsumerWidget {
  const FinancialReportFrame({
    super.key,
    required this.state,
    required this.onRetry,
    required this.builder,
  });

  final AsyncValue<FinancialReportResult<T>> state;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, WidgetRef ref, FinancialReportResult<T> result)
  builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return switch (state) {
      AsyncData<FinancialReportResult<T>>(:final value) => builder(context, ref, value),
      AsyncError<FinancialReportResult<T>>(:final error) =>
        error is ForbiddenFailure
            ? const BkdForbiddenState()
            : error is NetworkFailure
            ? BkdOfflineState(onRetry: onRetry)
            : Padding(
                padding: const EdgeInsets.all(BkdSpacing.lg),
                child: BkdErrorState(
                  message: error is AppFailure
                      ? ErrorMessageResolver(l10n).forFailure(error, includeSupportCode: false)
                      : l10n.error_unexpected,
                  supportCode: error is AppFailure ? error.correlationId : null,
                  onRetry: onRetry,
                ),
              ),
      _ => const BkdSkeletonList(itemCount: 8),
    };
  }
}

/// The period, base currency and "as of" stamp shared by the four report
/// bodies.
final class FinancialReportMetaCard extends StatelessWidget {
  const FinancialReportMetaCard({
    super.key,
    required this.from,
    required this.to,
    required this.currency,
    required this.asOfLabel,
  });

  final String from;
  final String to;
  final String currency;
  final String asOfLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return BkdCard(
      key: const Key('finance_report_meta'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          BkdKeyValueRow(
            label: l10n.finance_reportPeriod,
            value: l10n.finance_reportPeriodRange(from, to),
          ),
          BkdKeyValueRow(label: l10n.finance_reportCurrency, value: currency),
          const SizedBox(height: BkdSpacing.xxs),
          Text(
            asOfLabel,
            key: const Key('finance_report_asOf'),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// A note shown on a base-currency-only tab when the selector is on another
/// currency: the report keeps the backend's base amounts rather than guessing.
final class FinancialReportBaseOnlyNote extends StatelessWidget {
  const FinancialReportBaseOnlyNote({super.key, required this.currency});

  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return BkdCard(
      key: const Key('finance_report_baseOnly_note'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.info_outline, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: BkdSpacing.xs),
          Expanded(
            child: Text(l10n.finance_reportBaseOnly(currency), style: theme.textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

/// The shared report page: optional notice, meta card, chart, totals card,
/// report sections and the CSV/PDF share bar.
final class FinancialReportPage extends StatelessWidget {
  const FinancialReportPage({
    super.key,
    required this.listKey,
    required this.meta,
    required this.chart,
    required this.totals,
    required this.shareBar,
    this.notice,
    this.children = const <Widget>[],
  });

  /// The key the scrollable list carries (one per report tab).
  final Key listKey;
  final Widget? notice;
  final Widget meta;
  final Widget chart;
  final Widget totals;
  final List<Widget> children;
  final Widget shareBar;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: listKey,
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        if (notice != null) ...<Widget>[notice!, const SizedBox(height: BkdSpacing.sm)],
        meta,
        const SizedBox(height: BkdSpacing.sm),
        chart,
        const SizedBox(height: BkdSpacing.sm),
        totals,
        ...children,
        const SizedBox(height: BkdSpacing.md),
        shareBar,
      ],
    );
  }
}
