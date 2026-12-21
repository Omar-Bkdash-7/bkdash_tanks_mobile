import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_data_cache/bkdash_data_cache.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../auth/application/last_email.dart';
import '../../auth/application/otp_service.dart';
import '../../cart/application/cart_controller.dart';
import '../../notifications/application/push_registration.dart';
import '../../orders/application/order_providers.dart';

/// Wipes one customer's local data as the session ends.
///
/// Every store holding signed-in customer data belongs here instead of each
/// screen remembering to purge it: the reference cache (catalog prices), the
/// remembered address and the resend wait. Keeping the sign-out path on one
/// ordered list means a new store has one obvious place to register, and the
/// test proves the list is executed.
typedef SessionDataPurger = Future<void> Function(String userId);

/// The stores holding signed-in customer data.
///
/// The auth records that carry the address belong here too: design/04 says PII
/// is purged on logout, and after the session ends the remembered address and
/// the resend wait are the only places it still appears. The cooldown is
/// cleared with the address so the next person starts from nothing.
final sessionDataPurgersProvider = Provider<List<SessionDataPurger>>((ref) {
  return <SessionDataPurger>[
    // C2.3: the catalogue cache is owner-scoped, so the id is all the purge
    // needs; the catalogue provider may already be gone by the time this runs.
    (userId) async {
      final database = await ref.read(cacheDatabaseProvider.future);
      await purgeCachedReferences(database, ownerId: userId);
    },
    // C3: the cart is keyed by the user id, so logout removes exactly this
    // customer's record and the next person starts from an empty cart.
    (userId) => ref.read(cartStoreProvider).clear(userId),
    // C4.3: the last-seen statuses are this customer's reading history of
    // their own orders; the next person starts without a badge.
    (userId) => ref.read(orderSeenStoreProvider).clear(userId),
    (_) => ref.read(lastEmailStoreProvider).clear(),
    (_) => ref.read(otpCooldownStoreProvider).write(null),
  ];
});

/// Signs out through the local wipe first, then the server revoke.
///
/// Design/04: a device that kept the previous user's data after a failed logout
/// would hand it to the next person who signs in. A purger that fails is
/// logged and skipped; it must not stop the secure-store wipe that follows.
final sessionSignOutProvider = Provider<SessionSignOut>(SessionSignOut.new);

final class SessionSignOut {
  SessionSignOut(this._ref);

  final Ref _ref;

  Future<void> run() async {
    final String? userId = _ref.read(sessionControllerProvider).session?.userId;
    if (userId != null) {
      final List<SessionDataPurger> purgers = _ref.read(sessionDataPurgersProvider);
      for (var index = 0; index < purgers.length; index++) {
        try {
          await purgers[index](userId);
        } on Object catch (error, stackTrace) {
          // The local wipe is best effort; the session wipe below is the
          // promise, and the next owner must not inherit the session either.
          // Keep the failure visible without letting it block the wipe.
          _ref
              .read(loggerProvider)
              .log(
                LogLevel.warning,
                'a signed-in data purger failed; the session wipe continues',
                fields: <String, Object?>{'purgerIndex': index},
                error: error,
                stackTrace: stackTrace,
              );
        }
      }
    }
    // P0.7: remove the device row while the access token is still available;
    // after sign-out the server can no longer identify the owner.
    final registration = _ref.read(pushRegistrationProvider);
    if (registration != null) {
      await registration.stop();
    }
    await _ref.read(authStackProvider).signOut();
  }
}
