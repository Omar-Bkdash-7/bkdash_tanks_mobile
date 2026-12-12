import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatting.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../cart/application/cart_controller.dart';
import '../../cart/domain/cart_line.dart';
import '../application/checkout_controller.dart';
import '../application/order_providers.dart';
import '../domain/checkout_draft.dart';
import '../domain/checkout_rules.dart';
import '../domain/customer_order.dart';

/// The checkout form and its review step.
///
/// Everything the order sends is chosen here: pickup or delivery, the delivery
/// details, the factory day the customer asks for and a note. The review step
/// repeats the estimate disclaimer and says that the delivery fee is the
/// factory's, because the server prices the order and the app never promises a
/// final figure.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

enum _Step { form, review }

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final TextEditingController _address = TextEditingController();
  final TextEditingController _contactName = TextEditingController();
  final TextEditingController _contactPhone = TextEditingController();
  final TextEditingController _note = TextEditingController();

  _Step _step = _Step.form;
  FulfilmentMethod _method = FulfilmentMethod.pickup;
  BusinessDate? _requestedDate;
  Map<CheckoutField, CheckoutProblem?> _errors = const <CheckoutField, CheckoutProblem?>{};

  @override
  void dispose() {
    _address.dispose();
    _contactName.dispose();
    _contactPhone.dispose();
    _note.dispose();
    super.dispose();
  }

  List<CartLine> get _lines => <CartLine>[
    for (final line in ref.read(cartControllerProvider.notifier).linesIn(_currency))
      if (!line.isUnavailable) line,
  ];

  String get _currency => ref.read(cartEffectiveCurrencyProvider);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final CartState cart = ref.watch(cartControllerProvider);
    final CheckoutState submission = ref.watch(checkoutControllerProvider);
    final List<CartLine> lines = _lines;

    if (lines.isEmpty && cart.loading == false && submission.order == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.checkout_title)),
        body: BkdEmptyState(
          icon: Icons.shopping_cart_outlined,
          title: l10n.cart_emptyTitle,
          message: l10n.cart_emptyBody,
          actionLabel: l10n.cart_browseCatalogue,
          onAction: () => context.go(AppRoutes.catalogue),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_step == _Step.form ? l10n.checkout_title : l10n.checkout_reviewTitle),
        leading: _step == _Step.review
            ? IconButton(
                tooltip: l10n.checkout_back,
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => _step = _Step.form),
              )
            : null,
      ),
      body: _step == _Step.form
          ? _form(context, l10n, lines, submission)
          : _review(context, l10n, lines, submission),
    );
  }

  Widget _form(
    BuildContext context,
    AppLocalizations l10n,
    List<CartLine> lines,
    CheckoutState submission,
  ) {
    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        Text(l10n.checkout_method, style: Theme.of(context).textTheme.titleMedium),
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
          selected: <FulfilmentMethod>{_method},
          onSelectionChanged: (selection) => setState(() {
            _method = selection.first;
            _errors = const <CheckoutField, CheckoutProblem?>{};
          }),
        ),
        if (_method == FulfilmentMethod.delivery) ...<Widget>[
          const SizedBox(height: BkdSpacing.md),
          BkdTextField(
            key: const Key('checkout_address'),
            controller: _address,
            label: l10n.checkout_address,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 2,
            minLines: 1,
            errorText: _errorText(l10n, CheckoutField.address),
          ),
          const SizedBox(height: BkdSpacing.sm),
          BkdTextField(
            key: const Key('checkout_contactName'),
            controller: _contactName,
            label: l10n.checkout_contactName,
            textCapitalization: TextCapitalization.words,
            errorText: _errorText(l10n, CheckoutField.contactName),
          ),
          const SizedBox(height: BkdSpacing.sm),
          BkdTextField(
            key: const Key('checkout_contactPhone'),
            controller: _contactPhone,
            label: l10n.checkout_contactPhone,
            hint: '+963…',
            keyboardType: TextInputType.phone,
            errorText: _errorText(l10n, CheckoutField.contactPhone),
          ),
        ],
        const SizedBox(height: BkdSpacing.md),
        Text(l10n.checkout_requestedDate, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: BkdSpacing.xxs),
        Text(
          l10n.checkout_dateHint,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: BkdSpacing.xs),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('checkout_date_picker'),
                icon: const Icon(Icons.event_outlined),
                label: Text(
                  _requestedDate == null
                      ? l10n.checkout_requestedDate
                      : ref.read(dateFormatterProvider).businessDate(_requestedDate!),
                ),
                onPressed: _pickDate,
              ),
            ),
            if (_requestedDate != null)
              IconButton(
                tooltip: l10n.common_actionCancel,
                icon: const Icon(Icons.clear),
                onPressed: () => setState(() => _requestedDate = null),
              ),
          ],
        ),
        if (_errors[CheckoutField.requestedDate] != null)
          Padding(
            padding: const EdgeInsets.only(top: BkdSpacing.xxs),
            child: Text(
              _errorText(l10n, CheckoutField.requestedDate)!,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
          ),
        const SizedBox(height: BkdSpacing.md),
        BkdTextField(
          key: const Key('checkout_note'),
          controller: _note,
          label: l10n.checkout_note,
          hint: l10n.checkout_noteHint,
          maxLines: 3,
          minLines: 2,
          textCapitalization: TextCapitalization.sentences,
          errorText: _errorText(l10n, CheckoutField.note),
        ),
        const SizedBox(height: BkdSpacing.lg),
        BkdButton(
          label: l10n.checkout_continue,
          icon: Icons.arrow_forward,
          expand: true,
          onPressed: lines.isEmpty ? null : _continue,
        ),
      ],
    );
  }

  Widget _review(
    BuildContext context,
    AppLocalizations l10n,
    List<CartLine> lines,
    CheckoutState submission,
  ) {
    final MoneyScale scale = ref.watch(moneyScaleProvider);
    final MoneyFormatter formatter = ref.watch(moneyFormatterProvider);
    final Money subtotal = ref
        .read(cartControllerProvider.notifier)
        .estimatedTotal(_currency, scale);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        BkdCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              BkdKeyValueRow(
                label: l10n.checkout_method,
                value: _method == FulfilmentMethod.delivery
                    ? l10n.checkout_delivery
                    : l10n.checkout_pickup,
              ),
              if (_method == FulfilmentMethod.delivery) ...<Widget>[
                const SizedBox(height: BkdSpacing.xs),
                BkdKeyValueRow(label: l10n.checkout_address, value: _address.text.trim()),
                const SizedBox(height: BkdSpacing.xs),
                BkdKeyValueRow(label: l10n.checkout_contactName, value: _contactName.text.trim()),
                const SizedBox(height: BkdSpacing.xs),
                BkdKeyValueRow(label: l10n.checkout_contactPhone, value: _contactPhone.text.trim()),
              ],
              if (_requestedDate != null) ...<Widget>[
                const SizedBox(height: BkdSpacing.xs),
                BkdKeyValueRow(
                  label: l10n.checkout_requestedDate,
                  value: ref.read(dateFormatterProvider).businessDate(_requestedDate!),
                ),
              ],
              if (_note.text.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: BkdSpacing.xs),
                BkdKeyValueRow(label: l10n.checkout_note, value: _note.text.trim()),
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
                      '${formatter.format(Money(lines[index].unitPrice.value, _currency, scale))}',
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
                value: '${formatter.format(subtotal)} $_currency',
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
        if (submission.failure != null) ...<Widget>[
          const SizedBox(height: BkdSpacing.md),
          _FailureCard(failure: submission.failure!),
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
          loading: submission.submitting,
          onPressed: submission.submitting ? null : _submit,
        ),
      ],
    );
  }

  void _continue() {
    final FactoryCalendar calendar = ref.read(factoryCalendarProvider);
    final BusinessDate today = calendar.today(ref.read(clockProvider).now());
    final Map<CheckoutField, CheckoutProblem?> errors = CheckoutRules.validate(
      method: _method,
      address: _address.text,
      contactName: _contactName.text,
      contactPhone: _contactPhone.text,
      requestedDate: _requestedDate,
      factoryToday: today,
    );
    final CheckoutProblem? noteProblem = CheckoutRules.noteProblem(_note.text);

    final Map<CheckoutField, CheckoutProblem?> next = <CheckoutField, CheckoutProblem?>{
      ...errors,
      CheckoutField.note: noteProblem,
    };
    setState(() {
      _errors = next;
    });

    if (next.values.every((problem) => problem == null)) {
      setState(() => _step = _Step.review);
    }
  }

  Future<void> _submit() async {
    final String currency = _currency;
    final List<CartLine> lines = _lines;
    if (lines.isEmpty) return;

    final CheckoutDraft draft = CheckoutDraft(
      currency: currency,
      method: _method,
      address: _method == FulfilmentMethod.delivery ? _address.text : null,
      contactName: _method == FulfilmentMethod.delivery ? _contactName.text : null,
      contactPhone: _method == FulfilmentMethod.delivery ? _contactPhone.text : null,
      requestedDate: _requestedDate,
      note: _note.text,
      lines: <({String itemId, String quantity})>[
        for (final line in lines) (itemId: line.itemId, quantity: line.quantity.toApiString()),
      ],
    );

    final CustomerOrder? order = await ref.read(checkoutControllerProvider.notifier).submit(draft);
    if (!mounted || order == null) return;
    context.go(AppRoutes.orderFor(order.orderId));
  }

  Future<void> _pickDate() async {
    final FactoryCalendar calendar = ref.read(factoryCalendarProvider);
    final DateTime now = ref.read(clockProvider).now();
    final BusinessDate today = calendar.today(now);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _requestedDate?.asUtcInstant ?? today.asUtcInstant,
      firstDate: today.asUtcInstant,
      lastDate: today.addDays(90).asUtcInstant,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _requestedDate = BusinessDate.fromDateTime(picked);
      _errors = const <CheckoutField, CheckoutProblem?>{};
    });
  }

  String? _errorText(AppLocalizations l10n, CheckoutField field) {
    return switch (_errors[field]) {
      CheckoutProblem.required => l10n.checkout_required,
      CheckoutProblem.tooLong => l10n.checkout_tooLong,
      CheckoutProblem.invalidPhone => l10n.checkout_phoneInvalid,
      CheckoutProblem.dateInPast => l10n.checkout_dateInPast,
      null => null,
    };
  }
}

class _FailureCard extends StatelessWidget {
  const _FailureCard({required this.failure});

  final AppFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final String message = switch (failure) {
      BusinessFailure(:final businessCode) => switch (businessCode) {
        'customer_inactive' => l10n.checkout_errorInactive,
        'request_in_progress' || 'key_conflict' => l10n.checkout_errorInProgress,
        'not_found' || 'item_not_found' || 'price_not_found' => l10n.checkout_errorItemChanged,
        _ => ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false),
      },
      _ => ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false),
    };

    return BkdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
          ),
          if (failure.correlationId != null) ...<Widget>[
            const SizedBox(height: BkdSpacing.xxs),
            Text(
              l10n.error_supportCode(failure.correlationId!),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}
