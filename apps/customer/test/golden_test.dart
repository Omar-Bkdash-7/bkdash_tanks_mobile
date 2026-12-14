import 'dart:io';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/app/app.dart';
import 'package:bkdash_customer/app/routes.dart';
import 'package:bkdash_customer/features/account/application/account_providers.dart';
import 'package:bkdash_customer/features/auth/domain/otp_cooldown.dart';
import 'package:bkdash_customer/features/cart/data/cart_store.dart';
import 'package:bkdash_customer/features/cart/domain/cart_line.dart';
import 'package:bkdash_customer/features/catalogue/domain/catalog_item.dart';
import 'package:bkdash_customer/features/orders/data/order_seen_store.dart';
import 'package:bkdash_customer/features/preferences/domain/app_preferences.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'features/catalogue/catalogue_fixture.dart';
import 'features/statement/statement_fixture.dart';
import 'support/app_harness.dart';
import 'support/fake_me_backend.dart';
import 'support/memory_cart_store.dart';
import 'support/memory_order_seen_store.dart';
import 'support/memory_otp_cooldown_store.dart';
import 'support/order_fixture.dart';

/// One screen in one language, exactly as a phone renders it.
const _size = Size(390, 844);

/// Golden bytes are only reproducible on the Linux rasteriser CI uses, so the
/// pixel comparison runs there; elsewhere the screen is still built and laid
/// out, which catches an overflow or a missing font.
final _comparesGoldens = Platform.isLinux;

void main() {
  setUpAll(() async {
    await _loadFamily('IBMPlexSansArabic', <String>[
      'IBMPlexSansArabic-Regular.ttf',
      'IBMPlexSansArabic-Medium.ttf',
      'IBMPlexSansArabic-SemiBold.ttf',
      'IBMPlexSansArabic-Bold.ttf',
    ]);
    await _loadFamily('IBMPlexSans', <String>[
      'IBMPlexSans-Regular.ttf',
      'IBMPlexSans-Medium.ttf',
      'IBMPlexSans-SemiBold.ttf',
      'IBMPlexSans-Bold.ttf',
    ]);
    await _loadMaterialIcons();
  });

  _golden(
    'welcome_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
  );
  _golden(
    'welcome_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
  );
  // C1.6: the settings screen in both directions, and Welcome in the dark
  // palette the device or the switch can ask for.
  _golden(
    'settings_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    session: signedInSession(),
    route: '/settings',
  );
  _golden(
    'settings_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    session: signedInSession(),
    route: '/settings',
  );
  _golden(
    'welcome_dark',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en, theme: AppTheme.dark),
  );
  _golden(
    'register_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    route: '/register',
  );
  _golden(
    'register_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    route: '/register',
  );
  _golden(
    'login_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    route: '/login',
  );
  _golden(
    'login_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    route: '/login',
  );
  const String email = 'user@example.com';
  final DateTime now = DateTime.utc(2026, 1, 1, 12);
  final OtpCooldown cooldown = OtpCooldown(
    email: email,
    notBefore: now.add(const Duration(seconds: 45)),
  );
  _golden(
    'otp_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    route: '/otp?email=user%40example.com',
    clock: FakeClock(now),
    cooldownStore: MemoryOtpCooldownStore(cooldown),
  );
  _golden(
    'otp_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    route: '/otp?email=user%40example.com',
    clock: FakeClock(now),
    cooldownStore: MemoryOtpCooldownStore(cooldown),
  );

  // C1.5: the three account-gate explanations, with the contact actions a
  // deployment that publishes `support` shows. Preparing is captured at a
  // fixed frame because its spinner never settles.
  final SystemConfig supportConfig = testConfig(
    support: <String, Object?>{'phone': '+963 11 123 4567', 'email': 'sales@bkdash.example'},
  );
  _golden(
    'gate_preparing_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    session: signedInSession(),
    backend: FakeMeBackend(status: null),
    settle: false,
  );
  _golden(
    'gate_preparing_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    session: signedInSession(),
    backend: FakeMeBackend(status: null),
    settle: false,
  );
  _golden(
    'gate_pending_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    session: signedInSession(),
    backend: FakeMeBackend(status: 'PENDING_APPROVAL'),
    config: supportConfig,
  );
  _golden(
    'gate_pending_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    session: signedInSession(),
    backend: FakeMeBackend(status: 'PENDING_APPROVAL'),
    config: supportConfig,
  );
  _golden(
    'gate_blocked_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    session: signedInSession(),
    backend: FakeMeBackend(status: 'BLOCKED'),
    config: supportConfig,
  );
  _golden(
    'gate_blocked_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    session: signedInSession(),
    backend: FakeMeBackend(status: 'BLOCKED'),
    config: supportConfig,
  );
  _golden(
    'gate_preparing_timeout_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    session: signedInSession(),
    backend: FakeMeBackend(status: null),
    overrides: <Override>[accountPollDelaysProvider.overrideWithValue(const <Duration>[])],
  );
  _golden(
    'gate_preparing_timeout_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    session: signedInSession(),
    backend: FakeMeBackend(status: null),
    overrides: <Override>[accountPollDelaysProvider.overrideWithValue(const <Duration>[])],
  );

  // C2.1: the price list with the three availability states and a tier hint.
  Future<ResponseBody> catalogueResponder(RequestOptions request) async {
    if (request.path == '/v1/me') return jsonResponse(meJson(status: 'ACTIVE'));
    if (request.path == '/v1/me/catalog') {
      return jsonResponse(
        catalogPageJson(
          catalogPage(
            items: <CatalogItem>[
              catalogItem(
                id: 'item-1',
                sku: 'CEM-50',
                name: 'Cement 50 kg',
                availability: CatalogAvailability(
                  onHand: Quantity.parse('60'),
                  reserved: Quantity.parse('10'),
                  available: Quantity.parse('50'),
                ),
              ),
              catalogItem(
                id: 'item-2',
                sku: 'STL-12',
                name: 'Steel rebar 12 mm',
                unitPrice: '2.50',
              ),
              catalogItem(
                id: 'item-3',
                sku: 'PNT-20',
                name: 'Paint 20 L',
                unitPrice: '240.00',
                availability: CatalogAvailability(
                  onHand: Quantity.parse('4'),
                  reserved: Quantity.parse('4'),
                  available: Quantity.parse('0'),
                ),
              ),
              catalogItem(
                id: 'item-4',
                sku: 'GLV-L',
                name: 'Work gloves, large',
                unitPrice: '15.00',
              ),
            ],
            total: 4,
          ),
        ),
      );
    }
    return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
  }

  // The fetch stamp is drawn from the clock; pinning it keeps the minute from
  // drifting between the update job and the comparison job. The screen renders
  // it through `toLocal()`, so the golden jobs pin `TZ=UTC` (see ci.yml).
  final fixedClock = FixedClock(DateTime.utc(2026, 1, 1, 9));
  _golden(
    'catalogue_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    session: signedInSession(),
    clock: fixedClock,
    route: AppRoutes.catalogue,
    responder: catalogueResponder,
  );
  // C5.1: the same catalogue at the 1.3x scale design/06 promises. The bytes
  // come from the Linux renderer; elsewhere the frame is laid out and checked
  // for overflow like every other golden here.
  _golden(
    'catalogue_ar_rtl_1_3',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    session: signedInSession(),
    clock: fixedClock,
    route: AppRoutes.catalogue,
    responder: catalogueResponder,
    textScale: 1.3,
  );
  _golden(
    'catalogue_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    session: signedInSession(),
    clock: fixedClock,
    route: AppRoutes.catalogue,
    responder: catalogueResponder,
  );

  // C3: the cart (with a moved price and an unavailable line) and the checkout
  // form, each in both directions.
  CartStore seededCart() => MemoryCartStore(<String, List<CartLine>>{
    meTestUserId: <CartLine>[
      CartLine.of(
        catalogItem(
          availability: CatalogAvailability(
            onHand: Quantity.parse('60'),
            reserved: Quantity.parse('10'),
            available: Quantity.parse('50'),
          ),
        ),
        Quantity.parse('10'),
      ),
      CartLine.of(
        catalogItem(id: 'item-4', sku: 'GLV-L', name: 'Work gloves, large', unitPrice: '15.00'),
        Quantity.parse('2'),
      ).copyWith(
        notice: CartLineNotice.priceChanged,
        previousUnitPrice: UnitPrice.parse('14.00', 'SYP'),
      ),
    ],
  });

  _golden(
    'cart_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    session: signedInSession(),
    clock: fixedClock,
    route: AppRoutes.cart,
    responder: catalogueResponder,
    cartStore: seededCart(),
  );
  _golden(
    'cart_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    session: signedInSession(),
    clock: fixedClock,
    route: AppRoutes.cart,
    responder: catalogueResponder,
    cartStore: seededCart(),
  );
  _golden(
    'checkout_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    session: signedInSession(),
    clock: fixedClock,
    route: AppRoutes.checkout,
    responder: catalogueResponder,
    cartStore: seededCart(),
  );
  _golden(
    'checkout_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    session: signedInSession(),
    clock: fixedClock,
    route: AppRoutes.checkout,
    responder: catalogueResponder,
    cartStore: seededCart(),
  );

  // C4.1: one statement with a debit and a credit, in both directions.
  final Map<String, Object?> statementBody = statementJson(
    opening: '1000.00',
    closing: '850.50',
    entries: <Map<String, Object?>>[
      statementEntryJson(
        id: 'e-1',
        type: 'INVOICE',
        amount: '250.50',
        businessDate: '2026-01-05',
        note: 'INV-0001',
      ),
      statementEntryJson(id: 'e-2', type: 'PAYMENT', amount: '-400.00', businessDate: '2026-01-10'),
    ],
  );
  Future<ResponseBody> statementResponder(RequestOptions request) async {
    if (request.path == '/v1/me') return jsonResponse(meJson(status: 'ACTIVE'));
    if (request.path == '/v1/me/orders') {
      return jsonResponse(<String, Object?>{
        'orders': <Object?>[],
        'total': 0,
        'limit': 20,
        'offset': 0,
      });
    }
    if (request.path == '/v1/me/statement') return jsonResponse(statementBody);
    return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
  }

  final FixedClock statementClock = FixedClock(DateTime.utc(2026, 1, 15, 9));
  _golden(
    'statement_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    session: signedInSession(),
    clock: statementClock,
    route: AppRoutes.statement,
    responder: statementResponder,
  );
  _golden(
    'statement_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    session: signedInSession(),
    clock: statementClock,
    route: AppRoutes.statement,
    responder: statementResponder,
  );

  // C4.2: the profile identifiers, support contact and legal links.
  final FakeMeBackend accountBackend = FakeMeBackend(status: 'ACTIVE')
    ..contactName = 'Rana'
    ..phone = '+963 11 123 4567'
    ..email = 'rana@example.com'
    ..address = 'Factory road'
    ..city = 'Damascus';
  final SystemConfig accountConfig = testConfig(
    support: <String, Object?>{'phone': '+963 11 123 4567', 'email': 'help@bkdash.example'},
    legal: <String, Object?>{
      'termsUrl': 'https://bkdash.example/terms',
      'privacyUrl': 'https://bkdash.example/privacy',
    },
  );
  _golden(
    'account_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    session: signedInSession(),
    clock: fixedClock,
    route: AppRoutes.account,
    backend: accountBackend,
    config: accountConfig,
  );
  _golden(
    'account_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    session: signedInSession(),
    clock: fixedClock,
    route: AppRoutes.account,
    backend: accountBackend,
    config: accountConfig,
  );

  // C4.4: the deletion explanation and its re-authentication form, in both
  // directions. The profile carries the address the form pre-fills.
  _golden(
    'account_delete_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    session: signedInSession(),
    clock: fixedClock,
    route: AppRoutes.deleteAccount,
    backend: accountBackend,
    config: accountConfig,
  );
  _golden(
    'account_delete_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    session: signedInSession(),
    clock: fixedClock,
    route: AppRoutes.deleteAccount,
    backend: accountBackend,
    config: accountConfig,
  );

  // C4.3: the Orders tab carries the count of statuses that moved since the
  // last visit. The icon sits on every shell screen, so the catalogue is the
  // backdrop and the badge is the subject.
  Future<ResponseBody> badgeResponder(RequestOptions request) async {
    if (request.path == '/v1/me/orders') {
      return jsonResponse(<String, Object?>{
        'orders': <Object?>[orderJson(status: 'CONFIRMED')],
        'total': 1,
        'limit': 20,
        'offset': 0,
      });
    }
    return catalogueResponder(request);
  }

  MemoryOrderSeenStore seenBefore() => MemoryOrderSeenStore(<String, Map<String, String>>{
    meTestUserId: <String, String>{'order-1': 'REQUESTED'},
  });
  _golden(
    'orders_badge_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    session: signedInSession(),
    clock: fixedClock,
    route: AppRoutes.catalogue,
    responder: badgeResponder,
    orderSeenStore: seenBefore(),
  );
  _golden(
    'orders_badge_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    session: signedInSession(),
    clock: fixedClock,
    route: AppRoutes.catalogue,
    responder: badgeResponder,
    orderSeenStore: seenBefore(),
  );
}

void _golden(
  String name, {
  required AppPreferences? storedPreferences,
  String? route,
  Clock? clock,
  MemoryOtpCooldownStore? cooldownStore,
  Session? session,
  FakeMeBackend? backend,
  DioResponder? responder,
  SystemConfig? config,
  CartStore? cartStore,
  OrderSeenStore? orderSeenStore,
  List<Override> overrides = const <Override>[],
  bool settle = true,
  double textScale = 1,
}) {
  testWidgets('$name${_comparesGoldens ? '' : ' (layout only)'}', (tester) async {
    tester.view.physicalSize = _size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (textScale != 1) {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }

    await pumpCustomer(
      tester,
      session: session,
      backend: backend,
      responder: responder,
      config: config,
      storedPreferences: storedPreferences,
      appConfig: configFor('prod'),
      clock: clock,
      otpCooldownStore: cooldownStore,
      cartStore: cartStore,
      orderSeenStore: orderSeenStore,
      overrides: overrides,
      settle: settle,
    );

    if (route != null) {
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go(route);
      if (settle) await tester.pumpAndSettle();
    }
    if (!settle) {
      // A spinner animates forever, so the frame is fixed rather than settled.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    if (_comparesGoldens) {
      await expectLater(find.byType(BkdashCustomerApp), matchesGoldenFile('goldens/$name.png'));
    } else {
      expect(tester.takeException(), isNull);
    }
  });
}

/// Loads a shipped font family; the tests run from the app directory, so the
/// design system's asset tree is two levels up.
Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    final bytes = File('../../packages/design_system/assets/fonts/$file').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// The real Material icon font, kept beside the design-system tests; without
/// it every icon in the goldens is an Ahem box.
Future<void> _loadMaterialIcons() async {
  final file = File('../../packages/design_system/test/assets/materialicons-regular.otf');
  final loader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  await loader.load();
}
