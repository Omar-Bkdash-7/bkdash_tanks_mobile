import 'package:bkdash_customer/features/auth/data/last_email_store.dart';
import 'package:bkdash_customer/features/cart/data/cart_store.dart';
import 'package:bkdash_customer/features/cart/domain/cart_line.dart';
import 'package:bkdash_customer/features/orders/data/order_seen_store.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fake_me_backend.dart';
import '../../support/memory_cart_store.dart';
import '../../support/memory_last_email_store.dart';
import '../../support/memory_order_seen_store.dart';
import '../catalogue/catalogue_fixture.dart';

/// The deletion routes over the fake transport, with `/me` and the orders list
/// answering like the real gateway.
final class _DeletionBackend {
  _DeletionBackend({required this.me, this.verifyUserId = meTestUserId});

  final FakeMeBackend me;
  final String verifyUserId;

  int otpRequests = 0;
  int verifies = 0;
  int deletes = 0;
  int deleteStatus = 200;
  int verifyStatus = 200;
  int requestStatus = 202;
  Map<String, List<String>>? requestHeaders;
  Map<String, Object?>? deleteBody;
  Map<String, Object?>? verifyBody;
  final List<String> deleteKeys = <String>[];

  DioResponder get responder => (RequestOptions request) {
    if (request.path == '/v1/auth/otp/request') {
      otpRequests++;
      return jsonResponse(
        requestStatus == 202
            ? <String, Object?>{'ok': true}
            : <String, Object?>{'code': 'rate_limited', 'message': 'too many requests'},
        statusCode: requestStatus,
        headers: requestHeaders,
      );
    }
    if (request.path == '/v1/auth/otp/verify') {
      verifies++;
      if (verifyStatus != 200) {
        return jsonResponse(
          verifyBody ?? <String, Object?>{'code': 'invalid_code', 'message': 'the code is wrong'},
          statusCode: verifyStatus,
        );
      }
      return jsonResponse(<String, Object?>{
        'accessToken': testJwt(<String, Object?>{
          'sub': verifyUserId,
          'role': 'CUSTOMER',
          'permissions': <String>[],
          'sid': 'sid-verified',
        }),
        'refreshToken': 'refresh-verified',
        'tokenType': 'Bearer',
        'expiresInSeconds': 900,
      });
    }
    if (request.path == '/v1/me' && request.method == 'DELETE') {
      deletes++;
      final Object? key = request.headers['Idempotency-Key'];
      if (key is String) deleteKeys.add(key);
      return jsonResponse(deleteBody ?? <String, Object?>{'ok': true}, statusCode: deleteStatus);
    }
    return me.responder(request);
  };
}

Future<void> _pumpUntilFound(WidgetTester tester, Finder finder, {int tries = 60}) async {
  for (var attempt = 0; attempt < tries; attempt++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('did not find $finder');
}

Future<TestApp> _openDeletion(
  WidgetTester tester, {
  required _DeletionBackend backend,
  CartStore? cartStore,
  OrderSeenStore? orderSeenStore,
  LastEmailStore? lastEmailStore,
}) async {
  final TestApp app = await pumpCustomer(
    tester,
    session: signedInSession(),
    backend: backend.me,
    responder: backend.responder,
    cartStore: cartStore,
    orderSeenStore: orderSeenStore,
    lastEmailStore: lastEmailStore,
  );
  await tester.tap(find.text('Account'));
  await tester.pumpAndSettle();
  final Finder entry = find.byKey(const Key('account_delete'));
  await tester.ensureVisible(entry);
  await tester.pumpAndSettle();
  await tester.tap(entry);
  await tester.pumpAndSettle();
  return app;
}

Future<void> _sendCode(WidgetTester tester) async {
  final Finder send = find.byKey(const Key('delete_account_send_code'));
  await tester.ensureVisible(send);
  await tester.pump();
  await tester.tap(send);
  await _pumpUntilFound(tester, find.byKey(const Key('delete_account_code')));
}

Future<void> _submitCode(WidgetTester tester, {String code = '123456', bool confirm = true}) async {
  final Finder field = find.byKey(const Key('delete_account_code'));
  await tester.ensureVisible(field);
  await tester.enterText(field, code);
  await tester.pump();
  final Finder submit = find.byKey(const Key('delete_account_submit'));
  await tester.ensureVisible(submit);
  await tester.pump();
  await tester.tap(submit);
  await _pumpUntilFound(tester, find.byKey(const Key('delete_account_dialog')));
  if (!confirm) return;
  await tester.tap(find.byKey(const Key('delete_account_confirm')));
  await tester.pump();
}

void main() {
  testWidgets('the account action opens the explanation with the profile e-mail', (tester) async {
    final FakeMeBackend me = FakeMeBackend(status: 'ACTIVE')..email = 'rana@example.com';
    await _openDeletion(tester, backend: _DeletionBackend(me: me));

    expect(find.text('Delete your account'), findsOneWidget);
    expect(
      find.text('Your name, phone, e-mail and address are removed from the customer profile.'),
      findsOneWidget,
    );
    expect(
      find.text("Orders, invoices and payments stay as the factory's financial record."),
      findsOneWidget,
    );
    expect(find.text('Every session ends, including this phone.'), findsOneWidget);
    expect(find.byKey(const Key('delete_account_conditions')), findsOneWidget);
    expect(find.text('rana@example.com'), findsOneWidget);
    expect(find.byKey(const Key('delete_account_code')), findsNothing);
  });

  testWidgets('a rate-limited first request explains the wait and blocks a second ask', (
    tester,
  ) async {
    final FakeMeBackend me = FakeMeBackend(status: 'ACTIVE')..email = 'rana@example.com';
    final _DeletionBackend backend = _DeletionBackend(me: me)
      ..requestStatus = 429
      ..requestHeaders = <String, List<String>>{
        'retry-after': <String>['30'],
      };

    await _openDeletion(tester, backend: backend);
    final Finder send = find.byKey(const Key('delete_account_send_code'));
    await tester.ensureVisible(send);
    await tester.pump();
    await tester.tap(send);
    await _pumpUntilFound(tester, find.byKey(const Key('delete_account_limited')));

    expect(find.text('Too many requests. Try again in 30 seconds.'), findsOneWidget);
    expect(find.byKey(const Key('delete_account_code')), findsNothing);

    await tester.tap(send);
    await tester.pump(const Duration(seconds: 1));
    expect(backend.otpRequests, 1, reason: 'the wait is enforced before a second request');
  });

  testWidgets('a verified deletion wipes the session and the local customer data', (tester) async {
    final FakeMeBackend me = FakeMeBackend(status: 'ACTIVE')..email = 'rana@example.com';
    final _DeletionBackend backend = _DeletionBackend(me: me);
    final MemoryCartStore carts = MemoryCartStore(<String, List<CartLine>>{
      meTestUserId: <CartLine>[CartLine.of(catalogItem(), Quantity.parse('1'))],
    });
    final MemoryOrderSeenStore seen = MemoryOrderSeenStore(<String, Map<String, String>>{
      meTestUserId: <String, String>{'order-1': 'CONFIRMED'},
    });
    final MemoryLastEmailStore lastEmails = MemoryLastEmailStore('old@example.com');

    final TestApp app = await _openDeletion(
      tester,
      backend: backend,
      cartStore: carts,
      orderSeenStore: seen,
      lastEmailStore: lastEmails,
    );
    await _sendCode(tester);
    await _submitCode(tester);
    await _pumpUntilFound(tester, find.text('Order from the factory'));

    expect(backend.otpRequests, 1);
    expect(backend.verifies, 1);
    expect(backend.deletes, 1);
    expect(backend.deleteKeys, hasLength(1));
    expect(backend.deleteKeys.single.length, greaterThanOrEqualTo(8));
    expect(app.module.controller.session, isNull, reason: 'the session is signed out locally');
    expect(carts.stored(meTestUserId), isEmpty);
    expect(seen.stored(meTestUserId), isEmpty);
    expect(lastEmails.email, isNull);
  });

  // Each refusal the contract names has its own sentence and its own next step.
  final List<({int status, String code, String title, String body})> refusals =
      <({int status, String code, String title, String body})>[
        (
          status: 409,
          code: 'balance_not_zero',
          title: 'Balance not settled',
          body: 'The account still has a balance in some currency. Settle it with the factory, then try again.',
        ),
        (
          status: 409,
          code: 'open_orders',
          title: 'Orders still open',
          body:
              'An order is still in progress. Wait for it to finish or cancel it, then try again.',
        ),
        (
          status: 403,
          code: 'account_not_deletable',
          title: 'This account cannot be deleted here',
          body: 'Staff and admin accounts are retired by the factory administrator.',
        ),
      ];

  for (final refusal in refusals) {
    testWidgets('${refusal.code} renders its explanation and keeps the session', (tester) async {
      final FakeMeBackend me = FakeMeBackend(status: 'ACTIVE')..email = 'rana@example.com';
      final _DeletionBackend backend = _DeletionBackend(me: me)
        ..deleteStatus = refusal.status
        ..deleteBody = <String, Object?>{
          'code': refusal.code,
          'message': 'refused',
          'correlationId': 'support-1',
        };

      final TestApp app = await _openDeletion(tester, backend: backend);
      await _sendCode(tester);
      await _submitCode(tester);
      await _pumpUntilFound(tester, find.byKey(const Key('delete_account_blocked')));

      expect(find.text(refusal.title), findsOneWidget);
      expect(find.text(refusal.body), findsOneWidget);
      expect(find.text('Support code: support-1'), findsOneWidget);
      expect(app.module.controller.session, isNotNull, reason: 'a refusal changes nothing');
      expect(backend.deletes, 1);
      expect(find.text('Order from the factory'), findsNothing);
    });
  }

  testWidgets('a code for another account is refused before the deletion call', (tester) async {
    final FakeMeBackend me = FakeMeBackend(status: 'ACTIVE')..email = 'rana@example.com';
    final _DeletionBackend backend = _DeletionBackend(me: me, verifyUserId: 'another-user');

    final TestApp app = await _openDeletion(tester, backend: backend);
    await _sendCode(tester);
    await _submitCode(tester);
    await _pumpUntilFound(tester, find.textContaining('That code belongs to a different account'));

    expect(backend.verifies, 1);
    expect(backend.deletes, 0);
    expect(app.module.controller.session, isNotNull);
  });

  testWidgets('a wrong code is reported and never reaches the deletion call', (tester) async {
    final FakeMeBackend me = FakeMeBackend(status: 'ACTIVE')..email = 'rana@example.com';
    final _DeletionBackend backend = _DeletionBackend(me: me)
      ..verifyStatus = 401
      ..verifyBody = <String, Object?>{
        'code': 'invalid_code',
        'message': 'the code is wrong',
        'attemptsLeft': 2,
      };

    await _openDeletion(tester, backend: backend);
    await _sendCode(tester);
    await _submitCode(tester);
    await _pumpUntilFound(tester, find.text('Incorrect code. Attempts left: 2'));

    expect(backend.deletes, 0);
  });

  testWidgets('a failed deletion can be retried without spending a second code', (tester) async {
    final FakeMeBackend me = FakeMeBackend(status: 'ACTIVE')..email = 'rana@example.com';
    final _DeletionBackend backend = _DeletionBackend(me: me)
      ..deleteStatus = 500
      ..deleteBody = <String, Object?>{
        'code': 'internal_error',
        'message': 'the server failed',
        'correlationId': 'support-2',
      };

    await _openDeletion(tester, backend: backend);
    await _sendCode(tester);
    await _submitCode(tester);
    await _pumpUntilFound(tester, find.byKey(const Key('delete_account_failure')));

    expect(find.text('The deletion did not finish'), findsOneWidget);
    expect(find.text('Support code: support-2'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    backend.deleteStatus = 200;
    backend.deleteBody = null;
    final Finder retry = find.byKey(const Key('delete_account_submit'));
    await tester.ensureVisible(retry);
    await tester.pump();
    await tester.tap(retry);
    await _pumpUntilFound(tester, find.text('Order from the factory'));

    expect(backend.verifies, 1, reason: 'the verified intent is not proved twice');
    expect(backend.deletes, 2);
    expect(backend.deleteKeys, hasLength(2));
    expect(backend.deleteKeys[0], backend.deleteKeys[1], reason: 'one intent, one idempotency key');
  });
}
