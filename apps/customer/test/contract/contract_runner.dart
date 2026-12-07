import 'dart:math';

import 'package:bkdash_api_client/bkdash_api_client.dart';

import 'contract_support.dart';

/// The scripted walk of C0.2: one disposable customer through all four states,
/// with the `/me/*` surface recorded at each one.
///
/// It is a test of the CONTRACT, not of the UI: every call goes through the
/// app's own `AuthModule` and generated clients, so a typo in the client, a
/// missing header or a changed envelope fails here before a screen sees it.
///
/// The walk needs a fresh registration (provisioning is asynchronous), a staff
/// account that can approve and block it, and a mailbox that receives the OTP.
/// The account is erased at the end; a run that fails halfway leaves a
/// disposable record behind, which is what a staging reset is for.
Future<ContractEvidence> runCustomerStateMatrix(ContractEnvironment environment) async {
  final ContractEvidence evidence = ContractEvidence(environment);
  final ContractSession customer = ContractSession.create(environment, environment.http);
  final Set<String> openOrders = <String>{};
  ContractSession? staff;
  String? customerId;

  try {
    final String email = disposableEmail();
    final String phone = disposablePhone();

    // 1. Register → verify OTP → poll /me until provisioned.
    final Outcome<String> registered = await attempt(
      () => customer.module.repository.register(
        email: email,
        phone: phone,
        fullName: 'C0.2 contract run',
      ),
    );
    evidence.record(
      step: 'register',
      route: 'POST /v1/auth/register',
      status: registered.ok ? 201 : null,
      code: registered.code,
      note: registered.ok ? 'userId=${registered.data}' : 'a disposable registration is required',
    );
    requireCondition(registered.ok, 'register refused: ${registered.code}');

    await customer.signIn(email);
    evidence.record(
      step: 'verify OTP',
      route: 'POST /v1/auth/otp/verify',
      status: 200,
      note: 'session opened for $email',
    );

    final ConfigControllerGetResponse config = await customer.config.configControllerGet();
    final String currency = config.baseCurrency;

    final MeControllerMeResponse first = await customer.me.meControllerMe();
    evidence.record(
      step: 'first GET /me',
      route: 'GET /v1/me',
      status: 200,
      note: _profileNote(first),
    );

    if (first.customer == null) {
      await _readMatrix(
        evidence: evidence,
        session: customer,
        label: 'NOT_PROVISIONED',
        currency: currency,
        expectedReadCode: 'not_found',
        expectedCreateCode: 'not_found',
      );
    } else {
      evidence.record(
        step: 'NOT_PROVISIONED',
        note: 'not observed: the sales record already existed at the first /me',
      );
    }

    final MeControllerMeResponse provisioned = await _waitFor(
      evidence: evidence,
      session: customer,
      label: 'provisioned',
      timeout: environment.provisioningTimeout,
      done: (MeControllerMeResponse me) => me.customer != null,
    );
    customerId = provisioned.customer!.customerId;
    requireCondition(
      provisioned.provisioning?.toJson() == 'READY',
      'provisioned /me answered provisioning=${provisioned.provisioning?.toJson()}',
    );
    requireCondition(
      provisioned.customer!.status.toJson() == 'PENDING_APPROVAL',
      'a self-registered customer should start PENDING_APPROVAL, got '
      '${provisioned.customer!.status.toJson()}',
    );

    // 2. PENDING_APPROVAL: reads are scoped, writing an order is gated.
    await _readMatrix(
      evidence: evidence,
      session: customer,
      label: 'PENDING_APPROVAL',
      currency: currency,
      expectedReadCode: null,
      expectedCreateCode: 'customer_inactive',
    );

    // 3. ACTIVE: staff approves the disposable customer.
    staff = ContractSession.create(environment, environment.http);
    await staff.signIn(environment.staffEmail!);
    final Outcome<CustomerCreateResponse> approved = await attempt(
      () => staff!.customers.customersControllerApprove(
        customerId: customerId!,
        idempotencyKey: Idempotency.newKey(),
        body: const CustomerApproveRequest(type: CustomerApproveRequestType.wholesale),
      ),
    );
    evidence.record(
      step: 'staff approve',
      route: 'POST /v1/customers/{id}/approve',
      status: approved.ok ? 200 : null,
      code: approved.code,
      note: approved.ok ? 'status=${approved.data!.customer.status.toJson()}' : null,
    );
    requireCondition(approved.ok, 'approve refused: ${approved.code}');

    await _waitFor(
      evidence: evidence,
      session: customer,
      label: 'approved (ACTIVE)',
      timeout: environment.provisioningTimeout,
      done: (MeControllerMeResponse me) => me.customer?.status.toJson() == 'ACTIVE',
    );

    final _MatrixResult activeRead = await _readMatrix(
      evidence: evidence,
      session: customer,
      label: 'ACTIVE',
      currency: currency,
      expectedReadCode: null,
      expectedCreateCode: null,
    );
    final String? activeOrderId = activeRead.createdOrderId;
    if (activeOrderId != null) {
      openOrders.add(activeOrderId);
      await _verifyActiveOrder(
        evidence: evidence,
        session: customer,
        orderId: activeOrderId,
        label: 'ACTIVE',
      );
      await _cancel(evidence: evidence, session: customer, orderId: activeOrderId, label: 'ACTIVE');
      openOrders.remove(activeOrderId);
    }

    // The header is optional on create (the app still always sends one): prove
    // the optionality with a raw request that carries no interceptor.
    if (activeRead.item != null) {
      await _probeCreateWithoutKey(
        evidence: evidence,
        environment: environment,
        session: customer,
        itemId: activeRead.item!.itemId,
        currency: currency,
        openOrders: openOrders,
      );
      await _probeIdempotentCreate(
        evidence: evidence,
        session: customer,
        itemId: activeRead.item!.itemId,
        currency: currency,
        openOrders: openOrders,
      );
      await _probeOutOfStock(
        evidence: evidence,
        session: customer,
        catalog: activeRead.catalog!,
        currency: currency,
        openOrders: openOrders,
      );
    } else {
      evidence.record(
        step: 'ACTIVE write probes',
        note: 'skipped: the catalog has no priced item in this currency',
      );
    }

    // 4. BLOCKED: reads stay scoped, writing an order is gated, cancelling an
    //    existing order follows the order's own state.
    final Outcome<CustomerCreateResponse> blocked = await attempt(
      () => staff!.customers.customersControllerUpdate(
        customerId: customerId!,
        idempotencyKey: Idempotency.newKey(),
        body: const CustomerUpdateRequest(status: CustomerUpdateRequestStatus.blocked),
      ),
    );
    evidence.record(
      step: 'staff block',
      route: 'PATCH /v1/customers/{id}',
      status: blocked.ok ? 200 : null,
      code: blocked.code,
      note: blocked.ok ? 'status=${blocked.data!.customer.status.toJson()}' : null,
    );
    requireCondition(blocked.ok, 'block refused: ${blocked.code}');

    await _waitFor(
      evidence: evidence,
      session: customer,
      label: 'blocked (BLOCKED)',
      timeout: environment.provisioningTimeout,
      done: (MeControllerMeResponse me) => me.customer?.status.toJson() == 'BLOCKED',
    );
    await _readMatrix(
      evidence: evidence,
      session: customer,
      label: 'BLOCKED',
      currency: currency,
      expectedReadCode: null,
      expectedCreateCode: 'customer_inactive',
    );
  } finally {
    await _cleanup(
      evidence: evidence,
      environment: environment,
      customer: customer,
      staff: staff,
      customerId: customerId,
      openOrders: openOrders,
    );
  }

  return evidence;
}

/// The `/me/*` reads and the order-create verdict of one account state.
Future<_MatrixResult> _readMatrix({
  required ContractEvidence evidence,
  required ContractSession session,
  required String label,
  required String currency,
  required String? expectedReadCode,
  required String? expectedCreateCode,
}) async {
  final Outcome<MeControllerCatalogResponse> catalogOutcome = await attempt(
    () => session.me.meControllerCatalog(currency: currency, limit: 5),
  );
  final MeControllerCatalogResponse? catalog = catalogOutcome.data;
  final MeControllerCatalogResponseItemsItem? item = catalog == null || catalog.items.isEmpty
      ? null
      : catalog.items.first;
  evidence.record(
    step: '$label catalog',
    route: 'GET /v1/me/catalog',
    status: catalogOutcome.ok ? 200 : null,
    code: catalogOutcome.code,
    note: catalog == null ? null : 'items=${catalog.items.length}; ${_itemNote(item)}',
  );
  _expectRead(label, 'catalog', catalogOutcome.code, expectedReadCode);

  final Outcome<OrdersListResponse> ordersOutcome = await attempt(
    () => session.me.meControllerOrders(limit: 5),
  );
  evidence.record(
    step: '$label orders list',
    route: 'GET /v1/me/orders',
    status: ordersOutcome.ok ? 200 : null,
    code: ordersOutcome.code,
    note: ordersOutcome.ok ? 'total=${ordersOutcome.data!.total}' : null,
  );
  _expectRead(label, 'orders list', ordersOutcome.code, expectedReadCode);

  final Outcome<OrderCreateResponse> foreign = await attempt(
    () => session.me.meControllerOrder(orderId: foreignOrderId),
  );
  evidence.record(
    step: '$label foreign order',
    route: 'GET /v1/me/orders/{foreign}',
    status: foreign.ok ? 200 : null,
    code: foreign.code,
    note: foreign.ok ? 'UNEXPECTED: a foreign id was readable' : 'scoped, not forbidden',
  );
  requireCondition(
    foreign.code == 'not_found',
    '$label foreign order: expected not_found, got ${foreign.code ?? 'success'}',
  );

  final Outcome<SalesStatementResponse> statement = await attempt(
    () => session.me.meControllerStatement(currency: currency),
  );
  evidence.record(
    step: '$label statement',
    route: 'GET /v1/me/statement',
    status: statement.ok ? 200 : null,
    code: statement.code,
    note: statement.ok
        ? 'opening=${statement.data!.openingBalance}; closing=${statement.data!.closingBalance}'
        : null,
  );
  _expectRead(label, 'statement', statement.code, expectedReadCode);

  final MeControllerCreateOrderRequest body = _orderBody(item?.itemId ?? foreignOrderId, currency);
  final Outcome<OrderCreateResponse> created = await attempt(
    () => session.me.meControllerCreateOrder(idempotencyKey: Idempotency.newKey(), body: body),
  );
  final String? createdOrderId = created.data?.order.orderId;
  evidence.record(
    step: '$label create order',
    route: 'POST /v1/me/orders',
    status: created.ok ? 201 : null,
    code: created.code,
    note: created.ok
        ? 'order=$createdOrderId; status=${created.data!.order.status.toJson()}; '
              'reservation=${created.data!.order.reservationStatus.toJson()}'
        : null,
  );

  if (expectedCreateCode != null) {
    requireCondition(
      created.code == expectedCreateCode,
      '$label create order: expected $expectedCreateCode, '
      'got ${created.code ?? 'success'}',
    );
  } else {
    requireCondition(created.ok, '$label create order refused: ${created.code}');
  }

  return _MatrixResult(catalog: catalog, item: item, createdOrderId: createdOrderId);
}

void _expectRead(String label, String route, String? actual, String? expected) {
  if (expected == null) {
    requireCondition(actual == null, '$label $route: expected success, got $actual');
    return;
  }
  requireCondition(
    actual == expected,
    '$label $route: expected $expected, got ${actual ?? 'success'}',
  );
}

/// GET the order just created, and prove the list contains it.
Future<void> _verifyActiveOrder({
  required ContractEvidence evidence,
  required ContractSession session,
  required String orderId,
  required String label,
}) async {
  final OrderCreateResponse fetched = await session.me.meControllerOrder(orderId: orderId);
  evidence.record(
    step: '$label own order',
    route: 'GET /v1/me/orders/{id}',
    status: 200,
    note:
        'status=${fetched.order.status.toJson()}; '
        'reservation=${fetched.order.reservationStatus.toJson()}',
  );
  requireCondition(
    fetched.order.status.toJson() == 'REQUESTED',
    '$label own order: a customer order should start REQUESTED, '
    'got ${fetched.order.status.toJson()}',
  );
  requireCondition(
    fetched.order.source.toJson() == 'CUSTOMER_APP',
    '$label own order: expected source CUSTOMER_APP, got ${fetched.order.source.toJson()}',
  );

  final OrdersListResponse page = await session.me.meControllerOrders(limit: 5);
  evidence.record(
    step: '$label list contains the order',
    route: 'GET /v1/me/orders',
    status: 200,
    note: 'total=${page.total}; contained=${page.orders.any((o) => o.orderId == orderId)}',
  );
  requireCondition(
    page.orders.any((o) => o.orderId == orderId),
    '$label list: the created order is missing from the first page',
  );
}

Future<void> _cancel({
  required ContractEvidence evidence,
  required ContractSession session,
  required String orderId,
  required String label,
}) async {
  final Outcome<OrderCreateResponse> cancelled = await attempt(
    () => session.me.meControllerCancelOrder(
      orderId: orderId,
      idempotencyKey: Idempotency.newKey(),
      body: const MeControllerCancelOrderRequest(),
    ),
  );
  evidence.record(
    step: '$label cancel',
    route: 'POST /v1/me/orders/{id}/cancel',
    status: cancelled.ok ? 200 : null,
    code: cancelled.code,
    note: cancelled.ok ? 'status=${cancelled.data!.order.status.toJson()}' : null,
  );
  requireCondition(cancelled.ok, '$label cancel refused: ${cancelled.code}');
  requireCondition(
    cancelled.data!.order.status.toJson() == 'CANCELLED',
    '$label cancel answered ${cancelled.data!.order.status.toJson()}',
  );
}

/// POST an order with no `Idempotency-Key`, through a client with no
/// interceptor that would add one.
Future<void> _probeCreateWithoutKey({
  required ContractEvidence evidence,
  required ContractEnvironment environment,
  required ContractSession session,
  required String itemId,
  required String currency,
  required Set<String> openOrders,
}) async {
  final String token = await session.accessToken();
  final JsonReply reply = await environment.http.send(
    'POST',
    environment.url('/v1/me/orders'),
    token: token,
    body: _orderBodyJson(itemId, currency),
  );
  final String? orderId = _orderIdOf(reply.body);
  evidence.record(
    step: 'ACTIVE create without Idempotency-Key',
    route: 'POST /v1/me/orders',
    status: reply.statusCode,
    code: reply.isSuccess ? null : _codeOf(reply.body),
    note: reply.isSuccess
        ? 'order=$orderId; the header is optional on create'
        : 'the run could not prove optionality',
  );
  requireCondition(
    reply.statusCode == 201,
    'create without a key answered ${reply.statusCode}; '
    'the contract documents the header as optional',
  );
  if (orderId != null) {
    openOrders.add(orderId);
    await _cancel(evidence: evidence, session: session, orderId: orderId, label: 'no-key order');
    openOrders.remove(orderId);
  }
}

/// The same key twice replays the first order instead of placing a second one.
Future<void> _probeIdempotentCreate({
  required ContractEvidence evidence,
  required ContractSession session,
  required String itemId,
  required String currency,
  required Set<String> openOrders,
}) async {
  final String key = Idempotency.newKey();
  final MeControllerCreateOrderRequest body = _orderBody(itemId, currency);
  final OrderCreateResponse first = await session.me.meControllerCreateOrder(
    idempotencyKey: key,
    body: body,
  );
  final OrderCreateResponse replay = await session.me.meControllerCreateOrder(
    idempotencyKey: key,
    body: body,
  );
  evidence.record(
    step: 'ACTIVE idempotent create',
    route: 'POST /v1/me/orders',
    status: 201,
    note:
        'first=${first.order.orderId}; replay=${replay.order.orderId}; '
        'same=${first.order.orderId == replay.order.orderId}',
  );
  requireCondition(
    first.order.orderId == replay.order.orderId,
    'the same key created two orders: ${first.order.orderId} and ${replay.order.orderId}',
  );
  openOrders.add(first.order.orderId);
  await _cancel(
    evidence: evidence,
    session: session,
    orderId: first.order.orderId,
    label: 'idempotent order',
  );
  openOrders.remove(first.order.orderId);
}

/// What happens when the customer orders an item with no availability.
///
/// The order route prices the line and starts `REQUESTED`; inventory reserves
/// asynchronously afterwards. The run records the actual answer rather than
/// assuming the reservation status, because staging may have no zero-stock item.
Future<void> _probeOutOfStock({
  required ContractEvidence evidence,
  required ContractSession session,
  required MeControllerCatalogResponse catalog,
  required String currency,
  required Set<String> openOrders,
}) async {
  MeControllerCatalogResponseItemsItem? zero;
  for (final MeControllerCatalogResponseItemsItem item in catalog.items) {
    final MeControllerCatalogResponseItemsItemAvailability? availability = item.availability;
    if (availability != null && isZeroDecimal(availability.available)) {
      zero = item;
      break;
    }
  }
  if (zero == null) {
    evidence.record(
      step: 'ACTIVE out-of-stock create',
      note: 'skipped: no catalog item reports available=0 in this page',
    );
    return;
  }
  final MeControllerCatalogResponseItemsItem zeroItem = zero;

  final Outcome<OrderCreateResponse> created = await attempt(
    () => session.me.meControllerCreateOrder(
      idempotencyKey: Idempotency.newKey(),
      body: _orderBody(zeroItem.itemId, currency),
    ),
  );
  evidence.record(
    step: 'ACTIVE out-of-stock create',
    route: 'POST /v1/me/orders',
    status: created.ok ? 201 : null,
    code: created.code,
    note: created.ok
        ? 'order=${created.data!.order.orderId}; '
              'reservation=${created.data!.order.reservationStatus.toJson()}'
        : 'the gateway refused before inventory could reserve',
  );
  if (created.ok) {
    final String orderId = created.data!.order.orderId;
    openOrders.add(orderId);
    await _cancel(
      evidence: evidence,
      session: session,
      orderId: orderId,
      label: 'out-of-stock order',
    );
    openOrders.remove(orderId);
  }
}

/// Cancels what the run created, restores the account and erases it.
///
/// Every step is best effort and recorded: a staging stage is disposable, and
/// a cleanup failure must not hide the matrix the run already recorded.
Future<void> _cleanup({
  required ContractEvidence evidence,
  required ContractEnvironment environment,
  required ContractSession customer,
  required ContractSession? staff,
  required String? customerId,
  required Set<String> openOrders,
}) async {
  for (final String orderId in openOrders) {
    final Outcome<OrderCreateResponse> cancelled = await attempt(
      () => customer.me.meControllerCancelOrder(
        orderId: orderId,
        idempotencyKey: Idempotency.newKey(),
        body: const MeControllerCancelOrderRequest(),
      ),
    );
    evidence.record(
      step: 'cleanup cancel',
      route: 'POST /v1/me/orders/{id}/cancel',
      status: cancelled.ok ? 200 : null,
      code: cancelled.code,
      note: 'order=$orderId',
    );
  }

  if (staff != null && customerId != null) {
    final Outcome<CustomerCreateResponse> restored = await attempt(
      () => staff.customers.customersControllerUpdate(
        customerId: customerId,
        idempotencyKey: Idempotency.newKey(),
        body: const CustomerUpdateRequest(status: CustomerUpdateRequestStatus.active),
      ),
    );
    evidence.record(
      step: 'cleanup unblock',
      route: 'PATCH /v1/customers/{id}',
      status: restored.ok ? 200 : null,
      code: restored.code,
    );
  }

  final Outcome<MeControllerDeleteMeResponse> deleted = await attempt(
    () => customer.me.meControllerDeleteMe(idempotencyKey: Idempotency.newKey()),
  );
  evidence.record(
    step: 'cleanup delete',
    route: 'DELETE /v1/me',
    status: deleted.ok ? 200 : null,
    code: deleted.code,
    note: deleted.ok ? 'the disposable account is erased' : 'the staging reset may be needed',
  );

  await customer.dispose();
  await staff?.dispose();
  environment.http.close();
  try {
    await evidence.write();
  } on Object catch (error) {
    // The report is a convenience; losing it must not mask a matrix refusal.
    evidence.record(step: 'evidence write failed', note: '$error');
  }
}

String _profileNote(MeControllerMeResponse me) {
  final String provisioning = me.provisioning?.toJson() ?? 'absent';
  final String customer = me.customer == null ? 'null' : me.customer!.status.toJson();
  return 'provisioning=$provisioning; customer=$customer';
}

String _itemNote(MeControllerCatalogResponseItemsItem? item) {
  if (item == null) return 'no priced item';
  final MeControllerCatalogResponseItemsItemAvailability? availability = item.availability;
  final String stock = availability == null
      ? 'null'
      : '${availability.onHand}/${availability.reserved}/${availability.available}';
  return 'sku=${item.itemSku}; price=${item.unitPrice} ${item.currency}; '
      'tiers=${item.tiers.length}; onHand/reserved/available=$stock';
}

MeControllerCreateOrderRequest _orderBody(String itemId, String currency) {
  return MeControllerCreateOrderRequest(
    currency: currency,
    deliveryMethod: MeControllerCreateOrderRequestDeliveryMethod.pickup,
    lines: <MeControllerCreateOrderRequestLinesItem>[
      MeControllerCreateOrderRequestLinesItem(itemId: itemId, quantity: '1'),
    ],
  );
}

Map<String, Object?> _orderBodyJson(String itemId, String currency) {
  return <String, Object?>{
    'currency': currency,
    'deliveryMethod': 'PICKUP',
    'lines': <Map<String, Object?>>[
      <String, Object?>{'itemId': itemId, 'quantity': '1'},
    ],
  };
}

String? _codeOf(Object? body) {
  final Object? code = objectOf(body)?['code'];
  return code is String ? code : null;
}

String? _orderIdOf(Object? body) {
  final Object? order = objectOf(body)?['order'];
  return order is Map ? order['orderId'] as String? : null;
}

/// Polls `/me` with 2 s → 10 s backoff until [done] or the run's deadline.
Future<MeControllerMeResponse> _waitFor({
  required ContractEvidence evidence,
  required ContractSession session,
  required String label,
  required Duration timeout,
  required bool Function(MeControllerMeResponse me) done,
}) async {
  final DateTime deadline = DateTime.now().add(timeout);
  Duration delay = const Duration(seconds: 2);
  int attempts = 0;
  while (true) {
    attempts++;
    final MeControllerMeResponse me = await session.me.meControllerMe();
    if (done(me)) {
      evidence.record(
        step: label,
        route: 'GET /v1/me',
        status: 200,
        note: 'attempts=$attempts; ${_profileNote(me)}',
      );
      return me;
    }
    if (DateTime.now().isAfter(deadline)) {
      evidence.record(
        step: label,
        route: 'GET /v1/me',
        status: 200,
        note: 'timeout after $attempts attempts; ${_profileNote(me)}',
      );
      throw StateError(
        '$label was not reached within ${timeout.inSeconds} s (${_profileNote(me)})',
      );
    }
    await Future<void>.delayed(delay);
    delay = Duration(milliseconds: min(delay.inMilliseconds * 2, 10000));
  }
}

final class _MatrixResult {
  const _MatrixResult({required this.catalog, required this.item, this.createdOrderId});

  final MeControllerCatalogResponse? catalog;
  final MeControllerCatalogResponseItemsItem? item;
  final String? createdOrderId;
}
