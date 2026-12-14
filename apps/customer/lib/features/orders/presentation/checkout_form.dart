import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../domain/checkout_draft.dart';
import '../domain/customer_order.dart';

/// The first checkout step: how the order arrives and what the factory needs.
///
/// It holds no state. The screen owns the field controllers, the chosen method,
/// the requested day and the errors, and passes them in with the callbacks.
class CheckoutForm extends StatelessWidget {
  const CheckoutForm({
    super.key,
    required this.method,
    required this.address,
    required this.contactName,
    required this.contactPhone,
    required this.note,
    required this.requestedDate,
    required this.requestedDateLabel,
    required this.errors,
    required this.errorText,
    required this.hasLines,
    required this.onMethod,
    required this.onPickDate,
    required this.onClearDate,
    required this.onContinue,
  });

  final FulfilmentMethod method;
  final TextEditingController address;
  final TextEditingController contactName;
  final TextEditingController contactPhone;
  final TextEditingController note;
  final BusinessDate? requestedDate;

  /// The formatted [requestedDate], or null when none was picked.
  final String? requestedDateLabel;

  final Map<CheckoutField, CheckoutProblem?> errors;
  final String? Function(CheckoutField field) errorText;
  final bool hasLines;
  final ValueChanged<FulfilmentMethod> onMethod;
  final VoidCallback onPickDate;
  final VoidCallback onClearDate;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final String? dateProblem = errors[CheckoutField.requestedDate] == null
        ? null
        : errorText(CheckoutField.requestedDate);

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        Text(l10n.checkout_method, style: theme.textTheme.titleMedium),
        const SizedBox(height: BkdSpacing.xs),
        SegmentedButton<FulfilmentMethod>(
          segments: <ButtonSegment<FulfilmentMethod>>[
            ButtonSegment<FulfilmentMethod>(
              value: FulfilmentMethod.pickup,
              label: Text(l10n.checkout_pickup),
              icon: const Icon(Icons.storefront_outlined),
            ),
            ButtonSegment<FulfilmentMethod>(
              value: FulfilmentMethod.delivery,
              label: Text(l10n.checkout_delivery),
              icon: const Icon(Icons.local_shipping_outlined),
            ),
          ],
          selected: <FulfilmentMethod>{method},
          onSelectionChanged: (selection) => onMethod(selection.first),
        ),
        if (method == FulfilmentMethod.delivery) ...<Widget>[
          const SizedBox(height: BkdSpacing.md),
          BkdTextField(
            key: const Key('checkout_address'),
            controller: address,
            label: l10n.checkout_address,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 2,
            minLines: 1,
            errorText: errorText(CheckoutField.address),
          ),
          const SizedBox(height: BkdSpacing.sm),
          BkdTextField(
            key: const Key('checkout_contactName'),
            controller: contactName,
            label: l10n.checkout_contactName,
            textCapitalization: TextCapitalization.words,
            errorText: errorText(CheckoutField.contactName),
          ),
          const SizedBox(height: BkdSpacing.sm),
          BkdTextField(
            key: const Key('checkout_contactPhone'),
            controller: contactPhone,
            label: l10n.checkout_contactPhone,
            hint: '+963…',
            keyboardType: TextInputType.phone,
            errorText: errorText(CheckoutField.contactPhone),
          ),
        ],
        const SizedBox(height: BkdSpacing.md),
        Text(l10n.checkout_requestedDate, style: theme.textTheme.titleMedium),
        const SizedBox(height: BkdSpacing.xxs),
        Text(
          l10n.checkout_dateHint,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: BkdSpacing.xs),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('checkout_date_picker'),
                icon: const Icon(Icons.event_outlined),
                label: Text(requestedDateLabel ?? l10n.checkout_requestedDate),
                onPressed: onPickDate,
              ),
            ),
            if (requestedDate != null)
              IconButton(
                tooltip: l10n.common_actionCancel,
                icon: const Icon(Icons.clear),
                onPressed: onClearDate,
              ),
          ],
        ),
        if (dateProblem != null)
          Padding(
            padding: const EdgeInsets.only(top: BkdSpacing.xxs),
            child: Text(
              dateProblem,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
            ),
          ),
        const SizedBox(height: BkdSpacing.md),
        BkdTextField(
          key: const Key('checkout_note'),
          controller: note,
          label: l10n.checkout_note,
          hint: l10n.checkout_noteHint,
          maxLines: 3,
          minLines: 2,
          textCapitalization: TextCapitalization.sentences,
          errorText: errorText(CheckoutField.note),
        ),
        const SizedBox(height: BkdSpacing.lg),
        BkdButton(
          key: const Key('checkout_continue'),
          label: l10n.checkout_continue,
          icon: Icons.arrow_forward,
          expand: true,
          onPressed: hasLines ? onContinue : null,
        ),
      ],
    );
  }
}
