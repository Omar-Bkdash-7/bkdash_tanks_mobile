import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/app/providers.dart';
import 'package:bkdash_customer/features/account/application/session_cleanup.dart';
import 'package:bkdash_customer/features/auth/application/last_email.dart';
import 'package:bkdash_customer/features/auth/application/otp_service.dart';
import 'package:bkdash_customer/features/auth/domain/otp_cooldown.dart';
import 'package:bkdash_customer/features/cart/application/cart_controller.dart';
import 'package:bkdash_customer/features/cart/domain/cart_line.dart';
import 'package:bkdash_customer/features/catalogue/data/catalogue_cache.dart';
import 'package:bkdash_customer/features/catalogue/domain/catalog_item.dart';
import 'package:bkdash_customer/features/orders/application/order_providers.dart';
import 'package:bkdash_data_cache/bkdash_data_cache.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_me_backend.dart';
import '../../support/memory_cart_store.dart';
import '../../support/memory_last_email_store.dart';
import '../../support/memory_order_seen_store.dart';
import '../../support/memory_otp_cooldown_store.dart';
import '../catalogue/catalogue_fixture.dart';

void main() {
  test('the default purgers drop this owner’s catalogue and keep another’s', () async {
    final BkdCacheDatabase database = openBkdCacheInMemory();
    addTearDown(database.close);
    final FixedClock clock = FixedClock(DateTime.utc(2026, 12, 11, 9));

    CatalogueCache cacheFor(String ownerId) => CatalogueCache(
      cache: ReferenceCache(database: database, clock: clock, ownerId: ownerId),
    );
    final CatalogueCache mine = cacheFor(meTestUserId);
    final CatalogueCache other = cacheFor('someone-else');
    await mine.write('SYP', catalogPage(items: <CatalogItem>[catalogItem()]));
    await other.write('SYP', catalogPage(items: <CatalogItem>[catalogItem()]));

    final MemoryCartStore carts = MemoryCartStore(<String, List<CartLine>>{
      meTestUserId: <CartLine>[CartLine.of(catalogItem(), Quantity.parse('1'))],
    });
    final MemoryOrderSeenStore seen = MemoryOrderSeenStore(<String, Map<String, String>>{
      meTestUserId: <String, String>{'order-1': 'CONFIRMED'},
      'someone-else': <String, String>{'order-9': 'REQUESTED'},
    });

    final container = ProviderContainer(
      overrides: <Override>[
        cacheDatabaseProvider.overrideWith((ref) async => database),
        cartStoreProvider.overrideWithValue(carts),
        orderSeenStoreProvider.overrideWithValue(seen),
        lastEmailStoreProvider.overrideWithValue(MemoryLastEmailStore('returning@example.com')),
        otpCooldownStoreProvider.overrideWithValue(
          MemoryOtpCooldownStore(
            OtpCooldown(email: 'returning@example.com', notBefore: DateTime.utc(2030)),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    for (final SessionDataPurger purger in container.read(sessionDataPurgersProvider)) {
      await purger(meTestUserId);
    }

    expect(await mine.read('SYP'), isNull);
    expect(await other.read('SYP'), isNotNull);
    expect(carts.stored(meTestUserId), isEmpty, reason: 'the cart is purged on logout');
    expect(
      seen.stored(meTestUserId),
      isEmpty,
      reason: 'the last-seen statuses are purged on logout',
    );
    expect(seen.stored('someone-else'), <String, String>{
      'order-9': 'REQUESTED',
    }, reason: 'another account on the device keeps its own record');
  });
}
