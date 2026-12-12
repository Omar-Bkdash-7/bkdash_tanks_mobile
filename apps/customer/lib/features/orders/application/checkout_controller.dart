import 'dart:async';
import 'dart:convert';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../account/application/account_controller.dart';
import '../../cart/application/cart_controller.dart';
import '../../catalogue/application/catalogue_controller.dart';
import '../../catalogue/application/catalogue_providers.dart';
import '../domain/checkout_draft.dart';
import '../domain/customer_order.dart';
import '../domain/idempotency_key.dart';
import 'order_providers.dart';
import 'orders_controller.dart';

/// How a submission is going.
final class CheckoutState {
  const CheckoutState({this.submitting = false, this.failure, this.order});

  /// A request is in flight; the submit button is disabled (double-tap guard).
  final bool submitting;

  /// The last refusal; the review step shows it and the cart is unchanged.
  final AppFailure? failure;

  /// The accepted order; the screen navigates to it.
  final CustomerOrder? order;
}

/// Places one order at a time and keeps its idempotency key across retries.
///
/// The key belongs to the intent, not the attempt: a submit that fails with a
/// timeout keeps its key, so a retry replays the first order instead of placing
/// a second one (design/03). A changed draft is a new intent and a new key.
final checkoutControllerProvider = NotifierProvider<CheckoutController, CheckoutState>(
  CheckoutController.new,
);

final class CheckoutController extends Notifier<CheckoutState> {
  String? _key;
  String? _fingerprint;

  @override
  CheckoutState build() => const CheckoutState();

  Future<CustomerOrder?> submit(CheckoutDraft draft) async {
    if (state.submitting) return null;

    final Map<String, Object?> body = draft.toRequestBody();
    final String fingerprint = jsonEncode(body);
    if (_fingerprint != fingerprint || _key == null) {
      _fingerprint = fingerprint;
      _key = IdempotencyKeys.newKey();
    }

    state = const CheckoutState(submitting: true);

    try {
      final CustomerOrder order = await ref
          .read(orderRepositoryProvider)
          .create(draft, idempotencyKey: _key!);

      // Only an accepted order clears the cart (design/02): a failure keeps
      // every line the person chose.
      _key = null;
      _fingerprint = null;
      ref.read(cartControllerProvider.notifier).clearCurrency(order.currency);
      ref.invalidate(ordersControllerProvider);
      unawaited(ref.read(catalogueCacheInvalidatorProvider)());
      state = CheckoutState(order: order);
      return order;
    } on AppFailure catch (failure) {
      state = CheckoutState(failure: failure);
      _applyRefusal(failure);
      return null;
    } on Object catch (error, stackTrace) {
      ref
          .read(loggerProvider)
          .log(
            LogLevel.warning,
            'the order submission failed unexpectedly',
            error: error,
            stackTrace: stackTrace,
          );
      state = CheckoutState(failure: UnknownFailure(cause: error.toString()));
      return null;
    }
  }

  /// Starts a retry of the same intent; the key is kept.
  void clearFailure() {
    if (state.submitting) return;
    state = const CheckoutState();
  }

  /// A refusal that names an action the app can take (design/02).
  void _applyRefusal(AppFailure failure) {
    final String? code = failure is BusinessFailure ? failure.businessCode : null;

    // The account is no longer active: re-read /me so the router moves to the
    // account gate, which explains the state instead of a form error.
    if (code == 'customer_inactive') {
      unawaited(ref.read(accountProfileProvider.notifier).refresh());
      return;
    }

    // A price the catalogue no longer offers: the next catalogue read is
    // authoritative, and the cart screen revalidates on open.
    if (code == 'not_found' || code == 'item_not_found' || code == 'price_not_found') {
      ref.invalidate(catalogueControllerProvider);
    }
  }
}
