import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_customer/app/providers.dart';
import 'package:bkdash_customer/features/orders/domain/customer_order.dart';
import 'package:bkdash_customer/features/orders/presentation/order_status_labels.dart';
import 'package:bkdash_customer/features/preferences/domain/app_preferences.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/e2e_app.dart';
import 'support/e2e_environment.dart';
import 'support/e2e_session.dart';

/// C5.4: the real customer app, the real gateway and the real mailbox.
///
/// One run proves one language end to end:
///
/// 1. register a disposable customer through the UI;
/// 2. read the code from the mailbox and verify it, landing on the gate;
/// 3. sign a seeded `sales:write` account in and approve the customer;
/// 4. "Check again" and enter the shell;
/// 5. sign out and sign back in through the login screen;
/// 6. add the first priced catalogue item, check out, and watch the detail
///    refresh to CONFIRMED after a staff confirmation;
/// 7. open the statement tab and read its empty state.
///
/// Everything is shipped code: router, screens, providers, generated clients
/// and error mapping. Only storage is disposable (in-memory session and cache)
/// and the language is seeded, because the journey's job is the journey.
///
/// Run against compose from the device with the API and the mailbox reversed:
///
/// ```
/// adb reverse tcp:8081 tcp:8081
/// adb reverse tcp:8025 tcp:8025
/// flutter test integration_test/c5_journey_test.dart -d SM-A325F \
///   --flavor dev \
///   --dart-define=E2E_LOCALE=en \
///   --dart-define=E2E_STAFF_EMAIL=staging.staff.sales@bkdash.local
/// ```
///
/// The notification service uses Mailpit only when `NOTIFICATION_SMTP_USER`
/// and `NOTIFICATION_SMTP_PASSWORD` are empty; with credentials it sends real
/// mail and the disposable addresses never reach the mailbox above. See the
/// C5.4 verification record for the local override.
///
/// The nightly workflow passes staging values for the same names.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final E2EEnvironment environment = E2EEnvironment.fromDefines();

  testWidgets(
    'customer journey in ${environment.language.name}: register, approve, order, confirm',
    (WidgetTester tester) async {
      final E2EMailbox mailbox = E2EMailbox(
        baseUrl: environment.mailboxUrl,
        token: environment.mailboxToken,
      );
      addTearDown(mailbox.close);

      logStep(
        'start language=${environment.language.name} '
        'api=${environment.config.apiBaseUrl} mailbox=${environment.mailboxUrl}',
      );

      final ProviderContainer container = await launchE2EApp(tester, environment);
      // The session the UI just opened; the app owns its lifetime.
      final E2ESession customer = E2ESession.borrowed(container.read(authStackProvider));
      final E2ESession staff = E2ESession.anonymous(environment);
      addTearDown(staff.dispose);

      // A mailbox baseline: a code from an earlier manual run must never be
      // consumed as this run's code.
      final Set<String> customerSeen = await mailbox.messageIds(environment.customerEmail);
      final Set<String> staffSeen = await mailbox.messageIds(environment.staffEmail);

      // 1. Register through the UI, exactly as a person would.
      await tapKey(tester, 'welcome_create_account');
      await waitForKey(tester, 'register_email');
      await tester.enterText(find.byKey(const Key('register_email')), environment.customerEmail);
      await tester.enterText(find.byKey(const Key('register_full_name')), environment.customerName);
      await tester.enterText(
        find.byKey(const Key('register_phone')),
        environment.customerPhoneNational,
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 200));
      await tapKey(tester, 'register_submit');
      await waitForKey(tester, 'otp_code', timeout: const Duration(seconds: 60));
      logStep('registration accepted; the OTP screen is open');

      // 2. Read the code, enter it and either the auto-submit or the button
      // finishes verification.
      final String customerCode = await mailbox.waitForCode(
        environment.customerEmail,
        skipIds: customerSeen,
      );
      await tester.enterText(find.byKey(const Key('otp_code')), customerCode);
      await tester.pump(const Duration(seconds: 1));
      final bool stillOnOtp = find.byKey(const Key('otp_submit')).evaluate().isNotEmpty;
      final bool alreadyGated =
          find.byKey(const Key('gate_preparing')).evaluate().isNotEmpty ||
          find.byKey(const Key('gate_pending')).evaluate().isNotEmpty;
      if (stillOnOtp && !alreadyGated) {
        await tapKey(tester, 'otp_submit');
      }

      final String gate = await waitForAnyKey(tester, <String>[
        'gate_preparing',
        'gate_pending',
      ], timeout: const Duration(seconds: 90));
      logStep('OTP accepted; gate=$gate');
      if (gate == 'gate_preparing') {
        await waitForKey(tester, 'gate_pending', timeout: const Duration(seconds: 90));
      }
      logStep('the account waits for staff approval');

      // 3. Staff approve, through the same public API a staff build uses.
      await staff.signIn(environment.staffEmail, mailbox, skipIds: staffSeen);
      logStep('staff session opened');
      final MeControllerMeResponse provisioned = await customer.waitForCustomer();
      final String customerId = provisioned.customer!.customerId;
      final String currency = await customer.baseCurrency();
      final String priceListId = await staff.firstPricedPriceList(currency);
      await staff.approveCustomer(customerId, priceListId: priceListId);
      logStep('customer approved with a priced list');

      // 4. The gate's "Check again" is the only thing the person taps.
      final MeControllerMeResponseCustomer active = await customer.waitForActiveCustomer();
      expect(active.code, isNotEmpty);
      await tapKey(tester, 'gate_action');
      await waitForKey(tester, 'nav_catalogue', timeout: const Duration(seconds: 90));
      logStep('shell entered');

      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byKey(const Key('nav_catalogue'))),
      );
      expect(find.text(l10n.nav_catalogue), findsWidgets);
      expect(
        Directionality.of(tester.element(find.byKey(const Key('nav_catalogue')))),
        environment.language == AppLanguage.ar ? TextDirection.rtl : TextDirection.ltr,
      );
      logStep('language ${environment.language.name} is applied');

      // 5. The task asks for an explicit login, not just the session that
      // registration opened: sign out, wait out the published resend interval
      // (the registration code was consumed and the app reuses an unexpired
      // cooldown), then sign back in through the login screen.
      await tapKey(tester, 'nav_account');
      await waitForKey(tester, 'account_sign_out');
      await tapKey(tester, 'account_sign_out');
      await waitForKey(tester, 'sign_out_confirm');
      await tapKey(tester, 'sign_out_confirm');
      await waitForKey(tester, 'welcome_sign_in', timeout: const Duration(seconds: 60));
      logStep('signed out');

      await Future<void>.delayed(const Duration(seconds: 61));
      final Set<String> loginSeen = await mailbox.messageIds(environment.customerEmail);
      await tapKey(tester, 'welcome_sign_in');
      await waitForKey(tester, 'login_email');
      await tester.enterText(find.byKey(const Key('login_email')), environment.customerEmail);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 200));
      await tapKey(tester, 'login_submit');
      await waitForKey(tester, 'otp_code', timeout: const Duration(seconds: 60));
      final String loginCode = await mailbox.waitForCode(
        environment.customerEmail,
        skipIds: loginSeen,
      );
      await tester.enterText(find.byKey(const Key('otp_code')), loginCode);
      await tester.pump(const Duration(seconds: 1));
      final bool loginStillOnOtp = find.byKey(const Key('otp_submit')).evaluate().isNotEmpty;
      final bool loginAlreadyInShell = find.byKey(const Key('nav_catalogue')).evaluate().isNotEmpty;
      if (loginStillOnOtp && !loginAlreadyInShell) {
        await tapKey(tester, 'otp_submit');
      }
      await waitForKey(tester, 'nav_catalogue', timeout: const Duration(seconds: 90));
      await customer.waitForActiveCustomer();
      logStep('login succeeded for the approved account');

      // 6. Catalogue: open the first item the customer's price list prices,
      // add one, and walk the cart to the review step. The sign-out above
      // happened on Account and the shell restores that target after login,
      // so the journey opens the catalogue tab first.
      await tapKey(tester, 'nav_catalogue');
      final ({String itemId, String itemSku}) item = await customer.firstCatalogItem(currency);
      await waitForKey(
        tester,
        'catalogue_item_${item.itemId}',
        timeout: const Duration(seconds: 60),
      );
      await tapKey(tester, 'catalogue_item_${item.itemId}');
      await waitForKey(tester, 'catalogue_add_to_cart');
      logStep('catalogue item ${item.itemSku} opened');

      await tapKey(tester, 'catalogue_add_to_cart');
      // The item screen has no cart action; the list's app bar does. Return to
      // the catalogue the way a person would, with the app bar's back button.
      // `tester.pageBack()` is not usable: it looks for an English "Back"
      // tooltip, and the Arabic app localises it. The widget type is language
      // independent.
      await tester.tap(find.byType(BackButton));
      await tester.pump(const Duration(milliseconds: 300));
      await waitForKey(tester, 'open_cart');
      await tapKey(tester, 'open_cart');
      await waitForKey(tester, 'cart_checkout', timeout: const Duration(seconds: 60));
      // The add-to-cart snackbar sits over the bottom summary; clear it before
      // tapping the checkout action.
      ScaffoldMessenger.of(tester.element(find.byKey(const Key('cart_checkout'))))
          .hideCurrentSnackBar();
      await tester.pump(const Duration(milliseconds: 300));
      await tapKey(tester, 'cart_checkout');
      await waitForKey(tester, 'checkout_continue', timeout: const Duration(seconds: 60));
      await tapKey(tester, 'checkout_continue');
      await waitForKey(tester, 'checkout_submit', timeout: const Duration(seconds: 30));
      await tapKey(tester, 'checkout_submit');
      await waitForKey(tester, 'order_detail_status', timeout: const Duration(seconds: 90));
      logStep('order submitted');

      await waitForOrderStatus(tester, OrderStatus.requested);
      final AppLocalizations detailL10n = AppLocalizations.of(
        tester.element(find.byKey(const Key('order_detail_status'))),
      );
      expect(find.text(orderStatusLabel(detailL10n, OrderStatus.requested)), findsWidgets);
      logStep('order is REQUESTED');

      // 6. Staff confirm; the detail re-reads itself, so no manual refresh is
      // needed and the test proves the documented auto-refresh too.
      final OrdersListResponseOrdersItem order = await customer.latestOrder();
      expect(order.status.toJson(), 'REQUESTED');
      await staff.confirmOrder(order.orderId);
      logStep('staff confirmed ${order.orderNo}');

      await waitForOrderStatus(tester, OrderStatus.confirmed, timeout: const Duration(seconds: 90));
      expect(find.text(orderStatusLabel(detailL10n, OrderStatus.confirmed)), findsWidgets);

      // 7. Statement: the approved account can read it. A new account has no
      // ledger entries yet, so the documented empty state is the proof. The
      // checkout replaced the stack with the detail, so its close action is the
      // way back to the shell.
      await tapKey(tester, 'order_detail_close');
      await waitForKey(tester, 'nav_statement', timeout: const Duration(seconds: 60));
      await tapKey(tester, 'nav_statement');
      await waitForKey(tester, 'statement_empty', timeout: const Duration(seconds: 60));
      expect(find.text(l10n.statement_emptyTitle), findsOneWidget);
      logStep('statement opened (empty)');

      final OrdersListResponse listed = await customer.me.meControllerOrders(limit: 10);
      final OrdersListResponseOrdersItem? confirmed = _findOrder(listed, order.orderId);
      expect(confirmed, isNotNull);
      expect(confirmed!.status.toJson(), 'CONFIRMED');
      logStep('journey passed: ${order.orderNo} is CONFIRMED');
    },
    timeout: const Timeout(Duration(minutes: 15)),
  );
}

OrdersListResponseOrdersItem? _findOrder(OrdersListResponse page, String orderId) {
  for (final OrdersListResponseOrdersItem order in page.orders) {
    if (order.orderId == orderId) return order;
  }
  return null;
}
