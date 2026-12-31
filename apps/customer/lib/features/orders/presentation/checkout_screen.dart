import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/failure_messages.dart';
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
import 'checkout_form.dart';
import 'checkout_review.dart';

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
  final BkdPhoneController _contactPhone = BkdPhoneController();
  final TextEditingController _note = TextEditingController();

  _Step _step = _Step.form;
  FulfilmentMethod _method = FulfilmentMethod.pickup;
  BusinessDate? _requestedDate;
  Map<CheckoutField, CheckoutProblem?> _errors = const <CheckoutField, CheckoutProblem?>{};
  String? _checkedCurrency;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _revalidateIfNeeded());
  }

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
      if (line.isOrderable) line,
  ];

  String get _currency => ref.read(cartEffectiveCurrencyProvider);

  /// A cart stored in the other currency (or opened by a deep link before the
  /// cart screen's own check) is repriced in the order's currency first, so
  /// its lines never look absent here.
  void _revalidateIfNeeded() {
    if (!mounted) return;
    final CartState cart = ref.read(cartControllerProvider);
    if (cart.loading || cart.lines.isEmpty) return;
    final String currency = ref.read(cartEffectiveCurrencyProvider);
    if (_checkedCurrency == currency) return;
    _checkedCurrency = currency;
    if (cart.lines.any((line) => line.currency != currency)) {
      unawaited(ref.read(cartControllerProvider.notifier).revalidate(currency));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final CartState cart = ref.watch(cartControllerProvider);
    final CheckoutState submission = ref.watch(checkoutControllerProvider);
    final String currency = _currency;
    final List<CartLine> lines = _lines;
    final bool currencyMismatch = cart.lines.any((line) => line.currency != currency);

    ref.listen<CartState>(cartControllerProvider, (previous, next) {
      if (!next.loading) _revalidateIfNeeded();
    });
    ref.listen<String>(cartEffectiveCurrencyProvider, (previous, next) {
      if (previous != next) _revalidateIfNeeded();
    });

    if (lines.isEmpty && submission.order == null) {
      if (cart.loading ||
          cart.revalidating ||
          (currencyMismatch && cart.revalidationFailure == null)) {
        return Scaffold(
          appBar: AppBar(title: Text(l10n.checkout_title)),
          body: const BkdSkeletonList(itemCount: 4),
        );
      }
      if (currencyMismatch) {
        final AppFailure? failure = cart.revalidationFailure;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.checkout_title)),
          body: BkdErrorState(
            title: l10n.cart_checkFailed,
            message: failure == null ? l10n.error_unexpected : failureMessage(l10n, failure),
            supportCode: failure?.correlationId,
            onRetry: () =>
                unawaited(ref.read(cartControllerProvider.notifier).revalidate(currency)),
          ),
        );
      }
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
      body: _step == _Step.form ? _form(l10n, lines) : _review(l10n, lines, submission),
    );
  }

  Widget _form(AppLocalizations l10n, List<CartLine> lines) {
    return CheckoutForm(
      method: _method,
      address: _address,
      contactName: _contactName,
      contactPhone: _contactPhone,
      note: _note,
      requestedDate: _requestedDate,
      requestedDateLabel: _requestedDate == null
          ? null
          : ref.read(dateFormatterProvider).businessDate(_requestedDate!),
      errors: _errors,
      errorText: (CheckoutField field) => _errorText(l10n, field),
      hasLines: lines.isNotEmpty,
      onMethod: (FulfilmentMethod method) => setState(() {
        _method = method;
        _errors = const <CheckoutField, CheckoutProblem?>{};
      }),
      onPickDate: _pickDate,
      onClearDate: () => setState(() => _requestedDate = null),
      onContinue: _continue,
    );
  }

  Widget _review(AppLocalizations l10n, List<CartLine> lines, CheckoutState submission) {
    final MoneyScale scale = ref.watch(moneyScaleProvider);
    final Money subtotal = ref
        .read(cartControllerProvider.notifier)
        .estimatedTotal(_currency, scale);

    return CheckoutReview(
      method: _method,
      address: _address.text,
      contactName: _contactName.text,
      contactPhone: _phoneForDisplay(),
      note: _note.text,
      requestedDateLabel: _requestedDate == null
          ? null
          : ref.read(dateFormatterProvider).businessDate(_requestedDate!),
      lines: lines,
      currency: _currency,
      scale: scale,
      formatter: ref.watch(moneyFormatterProvider),
      subtotal: subtotal,
      failure: submission.failure,
      submitting: submission.submitting,
      onSubmit: _submit,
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
      contactIsoCode: _contactPhone.country.isoCode,
      contactCallingCode: _contactPhone.country.callingCode,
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
      contactPhone: _method == FulfilmentMethod.delivery ? _contactPhone.e164 : null,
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

  String _phoneForDisplay() => _contactPhone.e164 ?? _contactPhone.text;

  String? _errorText(AppLocalizations l10n, CheckoutField field) {
    return switch (_errors[field]) {
      CheckoutProblem.required => l10n.checkout_required,
      CheckoutProblem.tooLong => l10n.checkout_tooLong,
      CheckoutProblem.invalidPhone => l10n.phone_invalid,
      CheckoutProblem.dateInPast => l10n.checkout_dateInPast,
      null => null,
    };
  }
}
