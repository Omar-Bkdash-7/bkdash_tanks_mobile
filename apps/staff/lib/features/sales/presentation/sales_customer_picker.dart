import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../domain/customer.dart';

/// The one customer search of the sales forms: field, progress, choice, hits.
///
/// Each form supplies its own field keys and the sentence that describes the
/// selected customer, so the interaction stays identical without leaking one
/// form's labels or key prefix into another.
final class SalesCustomerPicker extends StatelessWidget {
  const SalesCustomerPicker({
    super.key,
    required this.search,
    required this.searchKey,
    required this.resultKeyPrefix,
    required this.label,
    this.hint,
    required this.selectedLabel,
    required this.results,
    required this.searching,
    required this.error,
    required this.onSearch,
    required this.onSelect,
  });

  final TextEditingController search;
  final Key searchKey;
  final String resultKeyPrefix;
  final String label;
  final String? hint;
  final String? selectedLabel;
  final List<Customer> results;
  final bool searching;
  final String? error;
  final VoidCallback onSearch;
  final ValueChanged<Customer> onSelect;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: BkdTextField(
                key: searchKey,
                controller: search,
                label: label,
                hint: hint,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => onSearch(),
              ),
            ),
            const SizedBox(width: BkdSpacing.xs),
            BkdButton(
              label: l10n.common_searchHint,
              icon: Icons.search,
              variant: BkdButtonVariant.secondary,
              onPressed: onSearch,
            ),
          ],
        ),
        if (searching) LinearProgressIndicator(semanticsLabel: l10n.common_loading),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: BkdSpacing.xs),
            child: Text(error!, style: TextStyle(color: theme.colorScheme.error)),
          ),
        if (selectedLabel != null)
          Padding(
            padding: const EdgeInsets.only(top: BkdSpacing.sm),
            child: BkdCard(child: Text(selectedLabel!)),
          ),
        for (final Customer customer in results)
          Padding(
            padding: const EdgeInsets.only(top: BkdSpacing.xxs),
            child: BkdCard(
              key: Key('${resultKeyPrefix}_${customer.customerId}'),
              padding: EdgeInsets.zero,
              child: BkdListTile(
                title: customer.name,
                subtitle: customer.subtitle,
                onTap: () => onSelect(customer),
              ),
            ),
          ),
      ],
    );
  }
}
