import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sales/application/sales_config.dart';

/// The deployment currencies for an HR picker, with [include] appended when the
/// config omits it (for example a worker's existing pay currency).
List<String> hrCurrenciesFrom(SalesConfig? config, {String? include}) {
  final List<String> currencies;
  if (config == null) {
    currencies = const <String>['SYP', 'USD'];
  } else if (config.currencies.isNotEmpty) {
    currencies = config.currencies;
  } else {
    currencies = <String>[
      config.baseCurrency,
      if (config.secondaryCurrency.isNotEmpty && config.secondaryCurrency != config.baseCurrency)
        config.secondaryCurrency,
    ];
  }
  if (include == null || currencies.contains(include)) return currencies;
  return <String>[...currencies, include];
}

/// [hrCurrenciesFrom] over the watched sales config.
List<String> hrCurrencies(WidgetRef ref, {String? include}) {
  return hrCurrenciesFrom(ref.watch(salesConfigProvider), include: include);
}

/// The localized message for a failed HR write.
String hrFailureMessage(AppLocalizations l10n, Object failure) {
  if (failure is AppFailure) {
    return ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false);
  }
  return l10n.error_unexpected;
}

/// Opens a date picker and returns the picked business date, or null.
///
/// The picker works in device-local days: the business dates are converted to
/// local midnight for the picker (never a UTC instant, which can fall on the
/// previous day west of UTC), an out-of-range initial date is clamped into the
/// allowed range, and the picked day is read back by its own fields.
Future<BusinessDate?> pickHrDate(
  BuildContext context, {
  required BusinessDate? initialDate,
  required BusinessDate firstDate,
  required BusinessDate lastDate,
  required BusinessDate today,
}) async {
  final BusinessDate initial = initialDate ?? today;
  final BusinessDate clamped = initial.isBefore(firstDate)
      ? firstDate
      : initial.isAfter(lastDate)
      ? lastDate
      : initial;
  final DateTime? picked = await showDatePicker(
    context: context,
    firstDate: DateTime(firstDate.year, firstDate.month, firstDate.day),
    lastDate: DateTime(lastDate.year, lastDate.month, lastDate.day),
    initialDate: DateTime(clamped.year, clamped.month, clamped.day),
  );
  if (picked == null) return null;
  return BusinessDate(picked.year, picked.month, picked.day);
}

/// A date row with a pick action and an optional clear action.
class HrDateTile extends StatelessWidget {
  const HrDateTile({
    super.key,
    required this.label,
    required this.date,
    required this.emptyText,
    required this.pickKey,
    required this.onPick,
    this.clearKey,
    this.onClear,
    this.pickTooltip,
    this.clearTooltip,
  });

  final String label;
  final BusinessDate? date;
  final String emptyText;
  final Key pickKey;
  final VoidCallback onPick;
  final Key? clearKey;
  final VoidCallback? onClear;
  final String? pickTooltip;
  final String? clearTooltip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final BusinessDate? value = date;
    final Key? clearKey = this.clearKey;
    final VoidCallback? onClear = this.onClear;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(value?.iso8601 ?? emptyText),
      onTap: onPick,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            key: pickKey,
            tooltip: pickTooltip ?? l10n.workers_pickDate,
            icon: const Icon(Icons.event_outlined),
            onPressed: onPick,
          ),
          if (value != null && clearKey != null && onClear != null)
            IconButton(
              key: clearKey,
              tooltip: clearTooltip ?? l10n.workers_clearDate,
              icon: const Icon(Icons.close),
              onPressed: onClear,
            ),
        ],
      ),
    );
  }
}
