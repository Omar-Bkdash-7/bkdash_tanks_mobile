import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';

import '../tokens/bkd_colors.dart';
import '../tokens/bkd_tokens.dart';
import '../tokens/bkd_typography.dart';
import '../widgets/fields.dart';
import '../widgets/segmented_switch.dart';
import '../widgets/surfaces.dart';

/// The value a two-currency edit reports: the chosen code and the entered rate.
@immutable
final class BkdTwoCurrencyChange {
  const BkdTwoCurrencyChange({required this.currency, required this.rate});

  final String currency;
  final Rate rate;
}

/// The document's currency picker, editable `fxRate` and base equivalent.
///
/// The section is controlled: changing the picker or the rate calls
/// [onChanged], and the screen owns the resulting total. The base equivalent is
/// computed from the amount in the selected currency with the money package's
/// [toBase] — the same rule the backend uses — never with a `double`.
///
/// [warning] is the server's `X-Rate-Deviation-Warning` copy; the widget does
/// not invent a threshold. When the account may not override the rate the field
/// is disabled and [BkdTwoCurrencySection] shows the locked explanation.
class BkdTwoCurrencySection extends StatefulWidget {
  const BkdTwoCurrencySection({
    super.key,
    required this.scale,
    required this.currency,
    required this.total,
    required this.rate,
    required this.onChanged,
    this.rateEditable = true,
    this.warning,
    this.officialRate,
  }) : assert(currency != '', 'a document needs a currency');

  final MoneyScale scale;

  /// The selected currency, [MoneyScale.baseCurrency] or
  /// [MoneyScale.secondaryCurrency].
  final String currency;

  /// The document total in [currency].
  final Money total;

  final Rate rate;
  final ValueChanged<BkdTwoCurrencyChange> onChanged;
  final bool rateEditable;

  /// A non-blocking server warning about the rate.
  final String? warning;

  /// The official rate, shown as a hint when the entered rate differs.
  final Rate? officialRate;

  @override
  State<BkdTwoCurrencySection> createState() => _BkdTwoCurrencySectionState();
}

class _BkdTwoCurrencySectionState extends State<BkdTwoCurrencySection> {
  late final TextEditingController _rateController = TextEditingController(
    text: widget.rate.toApiString(),
  );
  late final FocusNode _rateFocus = FocusNode();
  String? _rateError;

  @override
  void initState() {
    super.initState();
    _rateFocus.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(BkdTwoCurrencySection oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A server refresh changes the rate; do not overwrite what the user is
    // typing, but follow the new value when the field is idle.
    if (widget.rate != oldWidget.rate && !_rateFocus.hasFocus) {
      _rateController.text = widget.rate.toApiString();
      _rateError = null;
    }
  }

  void _onFocusChanged() {
    if (!_rateFocus.hasFocus) _syncFromText();
  }

  void _syncFromText() {
    final parsed = _parseRate(_rateController.text);
    setState(() {
      _rateError = parsed == null ? AppLocalizations.of(context).document_linePriceInvalid : null;
    });
    if (parsed == null) return;
    if (parsed != widget.rate) {
      widget.onChanged(BkdTwoCurrencyChange(currency: widget.currency, rate: parsed));
    }
  }

  Rate? _parseRate(String text) {
    try {
      return Rate.parse(text.trim());
    } on FormatException {
      return null;
    } on MoneyException {
      return null;
    }
  }

  @override
  void dispose() {
    _rateFocus.removeListener(_onFocusChanged);
    _rateFocus.dispose();
    _rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = BkdColors.of(context);
    final formatter = const MoneyFormatter();

    final base = widget.scale.baseCurrency;
    final secondary = widget.scale.secondaryCurrency;
    final isBase = widget.currency == base;
    final equivalent = isBase
        ? widget.total
        : toBase(widget.total, widget.rate, base, widget.scale);

    return BkdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.document_moneySection, style: theme.textTheme.titleMedium),
          const SizedBox(height: BkdSpacing.sm),
          Text(
            l10n.document_currency,
            style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: BkdSpacing.xxs),
          BkdCurrencySwitch(
            currencies: <String>[base, secondary],
            selected: widget.currency,
            onChanged: (currency) {
              if (currency == widget.currency) return;
              widget.onChanged(BkdTwoCurrencyChange(currency: currency, rate: widget.rate));
            },
          ),
          const SizedBox(height: BkdSpacing.sm),
          BkdTextField(
            controller: _rateController,
            focusNode: _rateFocus,
            enabled: widget.rateEditable,
            label: l10n.document_rate,
            helperText: widget.rateEditable
                ? '1 ${widget.currency} = $base'
                : l10n.document_rateLocked,
            errorText: _rateError,
            suffixText: '$base/${widget.currency}',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            textAlign: TextAlign.end,
            onChanged: (_) => _syncFromText(),
            onSubmitted: (_) => _syncFromText(),
          ),
          if (widget.officialRate != null && widget.officialRate != widget.rate) ...[
            const SizedBox(height: BkdSpacing.xxs),
            Text(
              '1 ${widget.currency} = ${formatter.formatRate(widget.officialRate!)} $base',
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: BkdSpacing.sm),
          DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BkdRadii.mdAll,
            ),
            child: Padding(
              padding: const EdgeInsets.all(BkdSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(l10n.document_baseEquivalent, style: theme.textTheme.bodyMedium),
                  ),
                  const SizedBox(width: BkdSpacing.sm),
                  Flexible(
                    child: Text(
                      formatter.format(equivalent),
                      textAlign: TextAlign.end,
                      style: BkdTextStyles.of(context).numericSmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (widget.warning != null) ...[
            const SizedBox(height: BkdSpacing.sm),
            Container(
              padding: const EdgeInsets.all(BkdSpacing.sm),
              decoration: BoxDecoration(
                color: colors.warningContainer,
                borderRadius: BkdRadii.mdAll,
                border: Border.all(color: colors.warning.withValues(alpha: 0.45)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, size: 20, color: colors.onWarningContainer),
                  const SizedBox(width: BkdSpacing.xs),
                  Expanded(
                    child: Text(
                      widget.warning!,
                      style: theme.textTheme.bodyMedium?.copyWith(color: colors.onWarningContainer),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
