import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../tokens/bkd_tokens.dart';
import '../tokens/bkd_typography.dart';
import '../widgets/document_header.dart';
import '../widgets/status.dart';
import '../widgets/surfaces.dart';

/// One row of a document's totals card.
@immutable
final class BkdDocumentTotal {
  const BkdDocumentTotal({required this.label, required this.value, this.emphasized = false});

  final String label;
  final String value;

  /// The grand total: separated by a rule, at the larger numeric size.
  final bool emphasized;
}

/// The common anatomy of every staff document (design/08, ADR S02).
///
/// It owns the order — number and status, version, currency/FX strip, sections,
/// lines, totals and the actions bar — but not the document rules: the caller
/// passes only the actions the status and claims allow, and sets [editable] for
/// a draft. Confirmed documents pass no line mutation and no add action, which
/// is what makes them read-only without a second flag to forget.
class BkdDocumentScaffold extends StatelessWidget {
  const BkdDocumentScaffold({
    super.key,
    required this.number,
    required this.status,
    required this.statusLabel,
    this.title,
    this.version,
    this.trailing,
    this.appBar,
    this.banner,
    this.currencyStrip,
    this.sections = const <Widget>[],
    this.lines = const <Widget>[],
    this.linesTitle,
    this.emptyLines,
    this.onAddLine,
    this.totals = const <BkdDocumentTotal>[],
    this.actions = const <Widget>[],
    this.actionsEnabled = true,
  });

  final String number;
  final BkdDocumentStatus status;
  final String statusLabel;
  final String? title;
  final int? version;
  final Widget? trailing;
  final PreferredSizeWidget? appBar;

  /// The saga banner or another document-wide notice.
  final Widget? banner;

  /// The already-formatted base/secondary strip.
  final Widget? currencyStrip;

  /// Extra sections between the currency strip and the lines (the
  /// two-currency form, a customer card, notes).
  final List<Widget> sections;

  final List<Widget> lines;
  final String? linesTitle;

  /// Shown instead of the lines when the document has none.
  final Widget? emptyLines;

  /// Present only on an editable draft.
  final VoidCallback? onAddLine;

  final List<BkdDocumentTotal> totals;
  final List<Widget> actions;

  /// False while a saga is processing; the action bar is visibly unavailable.
  final bool actionsEnabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final Widget body = ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: [
        BkdDocumentHeader(
          number: number,
          status: status,
          statusLabel: statusLabel,
          title: title,
          version: version,
          trailing: trailing,
        ),
        if (banner != null) ...[const SizedBox(height: BkdSpacing.sm), banner!],
        if (currencyStrip != null) ...[const SizedBox(height: BkdSpacing.sm), currencyStrip!],
        for (final section in sections) ...[const SizedBox(height: BkdSpacing.sm), section],
        const SizedBox(height: BkdSpacing.md),
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(linesTitle ?? l10n.document_lines, style: theme.textTheme.titleMedium),
              ),
            ),
            if (onAddLine != null)
              TextButton.icon(
                onPressed: onAddLine,
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.document_addLine),
              ),
          ],
        ),
        const SizedBox(height: BkdSpacing.xs),
        if (lines.isEmpty)
          emptyLines ??
              BkdCard(
                child: Row(
                  children: [
                    Icon(Icons.format_list_bulleted, color: scheme.onSurfaceVariant),
                    const SizedBox(width: BkdSpacing.sm),
                    Expanded(
                      child: Text(
                        l10n.document_noLines,
                        style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              )
        else
          for (var index = 0; index < lines.length; index++) ...[
            lines[index],
            if (index != lines.length - 1) const SizedBox(height: BkdSpacing.xs),
          ],
        if (totals.isNotEmpty) ...[
          const SizedBox(height: BkdSpacing.md),
          BkdCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(l10n.document_totals, style: theme.textTheme.titleSmall),
                ),
                const SizedBox(height: BkdSpacing.xs),
                for (var index = 0; index < totals.length; index++) ...[
                  if (totals[index].emphasized && index != 0) const Divider(height: BkdSpacing.md),
                  _TotalRow(total: totals[index]),
                ],
              ],
            ),
          ),
        ],
        // The scroll view must be able to clear the action bar when the list is
        // short; without this the last card sits under the bar on a small phone.
        if (actions.isNotEmpty) const SizedBox(height: BkdSpacing.md),
      ],
    );

    Widget? actionBar;
    if (actions.isNotEmpty) {
      actionBar = SafeArea(
        top: false,
        child: Material(
          elevation: 3,
          color: scheme.surfaceContainer,
          child: IgnorePointer(
            ignoring: !actionsEnabled,
            child: AnimatedOpacity(
              opacity: actionsEnabled ? 1 : 0.5,
              duration: BkdMotion.reduced(context) ? Duration.zero : BkdMotion.fast,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  BkdSpacing.md,
                  BkdSpacing.sm,
                  BkdSpacing.md,
                  BkdSpacing.sm,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var index = 0; index < actions.length; index++) ...[
                      actions[index],
                      if (index != actions.length - 1) const SizedBox(height: BkdSpacing.xs),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      if (!actionsEnabled) {
        // The bar ignores pointers and is dimmed while a saga runs. A screen
        // reader must hear that it is unavailable and why, not a row of
        // buttons that look live but do nothing.
        actionBar = Semantics(
          container: true,
          enabled: false,
          label: l10n.document_actionsDisabled,
          excludeSemantics: true,
          child: actionBar,
        );
      }
    }

    return Scaffold(
      appBar: appBar,
      body: SafeArea(bottom: actions.isEmpty, child: body),
      bottomNavigationBar: actionBar,
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.total});

  final BkdDocumentTotal total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = total.emphasized
        ? BkdTextStyles.of(context).numericMedium
        : BkdTextStyles.of(context).numericSmall;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: BkdSpacing.xxs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                total.label,
                style: total.emphasized ? theme.textTheme.titleMedium : theme.textTheme.bodyMedium,
              ),
            ),
            const SizedBox(width: BkdSpacing.sm),
            Flexible(
              child: Text(
                total.value,
                textAlign: TextAlign.end,
                style: style.copyWith(fontWeight: total.emphasized ? FontWeight.w600 : null),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
