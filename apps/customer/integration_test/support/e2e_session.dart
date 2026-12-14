import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_testing/bkdash_testing.dart';

import 'e2e_environment.dart';

/// One signed-in client of the live gateway, using the app's own auth module.
///
/// The customer session signs in through the app's transport, so the journey
/// exercises the same token refresh and generated clients the screens use. The
/// staff session is a second, separate module: it approves and confirms through
/// the same public API a staff build would call.
final class E2ESession {
  E2ESession._(this._module, this._ownsModule);

  factory E2ESession.anonymous(E2EEnvironment environment) {
    final AuthModule module = AuthModule(
      baseUrl: environment.config.apiBaseUrl,
      logger: const NoopLogger(),
      store: SecureSessionStore(
        storage: InMemorySecureStorage(),
        environment: environment.config.environment,
      ),
      clock: const SystemClock(),
    );
    return E2ESession._(module, true);
  }

  /// A view of a module the app already owns, such as the live session the
  /// journey just opened through the UI. Disposal stays with the owner.
  factory E2ESession.borrowed(AuthModule module) {
    return E2ESession._(module, false);
  }

  final AuthModule _module;
  final bool _ownsModule;

  AuthModule get module => _module;

  MeClient get me => _module.http.api.me;

  /// Requests a code, reads it from the mailbox and opens the session.
  ///
  /// A request refused for the per-address cooldown waits it out: a nightly
  /// matrix reuses one staff account, and the cooldown is the server's rule,
  /// not a test failure.
  Future<void> signIn(
    String email,
    E2EMailbox mailbox, {
    Set<String> skipIds = const <String>{},
  }) async {
    await _requestOtp(email);
    final String code = await mailbox.waitForCode(email, skipIds: skipIds);
    final TokenPair pair = await _module.repository.verifyOtp(email: email, code: code);
    await _module.controller.signIn(pair);
  }

  Future<void> _requestOtp(String email) async {
    try {
      await _module.repository.requestOtp(email);
    } on RateLimitedFailure catch (failure) {
      // The per-address cooldown is the server's rule, not a test failure: a
      // nightly matrix reuses one staff account, so wait it out once.
      await Future<void>.delayed(failure.retryAfter + const Duration(seconds: 1));
      await _module.repository.requestOtp(email);
    }
  }

  /// Polls `/me` until the asynchronous sales provisioning has produced the
  /// customer row. Provisioning is an event, so a single read would race it.
  Future<MeControllerMeResponse> waitForCustomer({
    Duration timeout = const Duration(seconds: 90),
  }) async {
    final DateTime deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      final MeControllerMeResponse response = await me.meControllerMe();
      if (response.customer != null) return response;
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    throw StateError('the sales customer was not provisioned within ${timeout.inSeconds}s');
  }

  /// Polls until the customer is ACTIVE, which is the state the shell needs.
  Future<MeControllerMeResponseCustomer> waitForActiveCustomer({
    Duration timeout = const Duration(seconds: 90),
  }) async {
    final DateTime deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      final MeControllerMeResponse response = await me.meControllerMe();
      final MeControllerMeResponseCustomer? customer = response.customer;
      if (customer != null && customer.status == MeControllerMeResponseCustomerStatus.active) {
        return customer;
      }
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    throw StateError('the customer was not ACTIVE within ${timeout.inSeconds}s');
  }

  Future<String> baseCurrency() async {
    final ConfigControllerGetResponse config = await _module.http.api.config.configControllerGet();
    return config.baseCurrency;
  }

  /// The first active price list that prices at least one item in [currency].
  ///
  /// Approval without a list leaves the customer without a catalogue, so the
  /// journey discovers a seeded list through the staff API instead of assuming
  /// a server default. The default list is tried first.
  Future<String> firstPricedPriceList(String currency) async {
    final PriceListsListResponse page = await _module.http.api.priceLists
        .priceListsControllerList();
    final List<PriceListsListResponsePriceListsItem> lists =
        page.priceLists.where((list) => list.isActive).toList()
          ..sort((a, b) => (b.isDefault ? 1 : 0).compareTo(a.isDefault ? 1 : 0));
    final String wanted = currency.toUpperCase();
    for (final PriceListsListResponsePriceListsItem list in lists) {
      final PriceListCreateResponse detail = await _module.http.api.priceLists
          .priceListsControllerGet(priceListId: list.priceListId);
      if (detail.priceList.items.any((item) => item.currency.toUpperCase() == wanted)) {
        return list.priceListId;
      }
    }
    throw StateError('no active price list prices an item in $currency');
  }

  /// The first priced row the app's catalogue would show; the journey taps its
  /// tile by the id in this answer.
  Future<({String itemId, String itemSku})> firstCatalogItem(String currency) async {
    final MeControllerCatalogResponse page = await me.meControllerCatalog(
      currency: currency,
      limit: 10,
    );
    if (page.items.isEmpty) {
      throw StateError('the catalogue has no priced item in $currency');
    }
    final MeControllerCatalogResponseItemsItem item = page.items.first;
    return (itemId: item.itemId, itemSku: item.itemSku);
  }

  /// The newest order; after checkout it is the one the UI just created.
  Future<OrdersListResponseOrdersItem> latestOrder() async {
    final OrdersListResponse page = await me.meControllerOrders(limit: 10);
    if (page.orders.isEmpty) throw StateError('the customer has no orders');
    return page.orders.first;
  }

  /// `POST /v1/customers/{id}/approve` as the staff account.
  Future<void> approveCustomer(String customerId, {required String priceListId}) async {
    // The generated client puts the key on the header; the app's idempotency
    // interceptor validates it from Options.extra, so a write passes both.
    final String key = Idempotency.newKey();
    await _module.http.api.customers.customersControllerApprove(
      customerId: customerId,
      idempotencyKey: key,
      extra: <String, Object?>{Idempotency.extraKey: key},
      body: CustomerApproveRequest(
        type: CustomerApproveRequestType.wholesale,
        priceListId: priceListId,
      ),
    );
  }

  /// `POST /v1/orders/{id}/confirm` as the staff account.
  Future<void> confirmOrder(String orderId) async {
    final String key = Idempotency.newKey();
    await _module.http.api.orders.ordersControllerConfirm(
      orderId: orderId,
      idempotencyKey: key,
      extra: <String, Object?>{Idempotency.extraKey: key},
    );
  }

  Future<void> dispose() async {
    if (_ownsModule) await _module.dispose();
  }
}
