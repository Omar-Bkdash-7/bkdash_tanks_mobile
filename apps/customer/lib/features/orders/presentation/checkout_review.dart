import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';

import '../../../app/failure_messages.dart';
import '../../cart/domain/cart_line.dart';
import '../domain/customer_order.dart';

/// The second checkout step: what will be ordered and what it may cost.
///
/// The delivery fee belongs to the factory, so the panel shows the app's
/// estimate and repeats the disclaimer instead of promising a final figure.
class CheckoutReview extends StatelessWidget {
  const CheckoutReview({
    super.key,
    required this.method,
    required this.address,
    required this.contactName,
    required this.contactPhone,
    required this.note,
    required this.requestedDateLabel,
    required this.lines,
    required this.currency,
    required this.scale,
    required this.formatter,
    required this.subtotal,
    required this.failure,
    required this.submitting,
    required this.onSubmit,
  });

  final FulfilmentMethod method;
  final String address;
  final String contactName;
  final String contactPhone;
  final String note;
  final String? requestedDateLabel;
  final List<CartLine> lines;
  final String currency;
  final MoneyScale scale;
  final MoneyFormatter formatter;
  final Money subtotal;
  final AppFailure? failure;
  final bool submitting;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final bool delivery = method == FulfilmentMethod.delivery;
    final AppFailure? error = failure;
    final bool offline = BkdOfflineScope.of(context);

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        BkdCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              BkdKeyValueRow(
                label: l10n.checkout_method,
                value: delivery ? l10n.checkout_delivery : l10n.checkout_pickup,
              ),
              if (delivery) ...<Widget>[
                const SizedBox(height: BkdSpacing.xs),
                BkdKeyValueRow(label: l10n.checkout_address, value: address.trim()),
                const SizedBox(height: BkdSpacing.xs),
                BkdKeyValueRow(label: l10n.checkout_contactName, value: contactName.trim()),
                const SizedBox(height: BkdSpacing.xs),
                BkdKeyValueRow(label: l10n.checkout_contactPhone, value: contactPhone.trim()),
              ],
              if (requestedDateLabel != null) ...<Widget>[
                const SizedBox(height: BkdSpacing.xs),
                BkdKeyValueRow(label: l10n.checkout_requestedDate, value: requestedDateLabel!),
              ],
              if (note.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: BkdSpacing.xs),
                BkdKeyValueRow(label: l10n.checkout_note, value: note.trim()),
              ],
            ],
          ),
        ),
        const SizedBox(height: BkdSpacing.md),
        BkdSectionHeader(title: l10n.orders_lines),
        BkdCard(
          child: Column(
            children: <Widget>[
              for (var index = 0; index < lines.length; index++) ...<Widget>[
                if (index > 0) const Divider(height: BkdSpacing.md),
                BkdKeyValueRow(
                  label: lines[index].name,
                  value:
                      '${formatter.formatQuantity(lines[index].quantity)} × '
                      '${formatter.format(Money(lines[index].unitPrice.value, currency, scale))}',
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: BkdSpacing.md),
        BkdCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              BkdKeyValueRow(
                label: l10n.checkout_totals,
                value: '${formatter.format(subtotal)} $currency',
                emphasized: true,
              ),
              const SizedBox(height: BkdSpacing.xs),
              Text(
                l10n.checkout_estimateNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: BkdSpacing.xxs),
              Text(
                l10n.checkout_deliveryFeeNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (error != null) ...<Widget>[
          const SizedBox(height: BkdSpacing.md),
          CheckoutFailureCard(failure: error),
          const SizedBox(height: BkdSpacing.xxs),
          // The refusal is the only moment the reassurance is true and useful:
          // before a submit the cart is not “unchanged”, it is simply still
          // there.
          Text(
            l10n.checkout_kept,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
        const SizedBox(height: BkdSpacing.lg),
        BkdButton(
          key: const Key('checkout_submit'),
          label: l10n.checkout_submit,
          icon: Icons.send,
          expand: true,
          loading: submitting,
          onPressed: submitting || offline ? null : onSubmit,
        ),
        if (offline) ...<Widget>[const SizedBox(height: BkdSpacing.xs), const BkdOfflineHint()],
      ],
    );
  }
}

/// What the checkout controller said when the order was refused.
class CheckoutFailureCard extends StatelessWidget {
  const CheckoutFailureCard({super.key, required this.failure});

  final AppFailure failure;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    final String message = switch (failure) {
      BusinessFailure(:final businessCode) => switch (businessCode) {
        'customer_inactive' => l10n.checkout_errorInactive,
        'request_in_progress' || 'key_conflict' => l10n.checkout_errorInProgress,
        'not_found' || 'item_not_found' || 'price_not_found' => l10n.checkout_errorItemChanged,
        _ => failureMessage(l10n, failure),
      },
      _ => failureMessage(l10n, failure),
    };
    final String? code = failure.correlationId;

    return BkdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
          ),
          if (code != null) ...<Widget>[
            const SizedBox(height: BkdSpacing.xxs),
            Text(
              l10n.error_supportCode(code),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}
