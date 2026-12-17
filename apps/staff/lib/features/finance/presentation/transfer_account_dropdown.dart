import 'package:flutter/material.dart';

import '../domain/account.dart';

/// One account picker of the transfer form: the source or destination
/// dropdown, with its stable test keys and shared account item labels.
final class TransferAccountDropdown extends StatelessWidget {
  const TransferAccountDropdown({
    super.key,
    required this.fieldKey,
    required this.dropdownKey,
    required this.label,
    required this.hint,
    required this.accounts,
    required this.initialValue,
    required this.validator,
    required this.onChanged,
  });

  /// The key wrapped around the field for tests and finders.
  final Key fieldKey;

  /// The key on the inner dropdown, rebuilt when accounts or selection change.
  final Key dropdownKey;

  final String label;
  final String hint;
  final List<FinanceAccount> accounts;
  final String? initialValue;
  final FormFieldValidator<String> validator;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: fieldKey,
      child: DropdownButtonFormField<String>(
        key: dropdownKey,
        initialValue: initialValue,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        hint: Text(hint),
        items: <DropdownMenuItem<String>>[
          for (final account in accounts)
            DropdownMenuItem<String>(
              value: account.accountId,
              child: Text(
                '${account.label} (${account.currency})',
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        validator: validator,
        onChanged: onChanged,
      ),
    );
  }
}
