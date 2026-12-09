import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/features/permissions/application/permissions_controller.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/staff_harness.dart';

/// A failed `/auth/me` must keep the token's claims: the server still decides
/// every action, and a network blip must not empty the menu.
void main() {
  testWidgets('a failed refresh keeps the claims and reports false', (tester) async {
    final StaffBackend backend = StaffBackend(
      session: staffSession(permissions: <String>['inventory:read']),
      mePermissions: <String>['inventory:read'],
    );
    await pumpStaff(
      tester,
      session: staffSession(permissions: <String>['inventory:read']),
      backend: backend,
    );
    backend.meStatus = 500;

    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.text('Staff workspace')),
    );
    final bool? refreshed = await tester.runAsync(
      () => container.read(permissionsProvider.notifier).refresh(),
    );

    expect(refreshed, isFalse);
    expect(container.read(permissionsProvider)!.all.length, 1);
    expect(
      container.read(authModuleProvider).controller.session!.permissions,
      contains(Permission.inventoryRead),
    );
  });

  testWidgets('a transport error is logged as a failed refresh, not a crash', (tester) async {
    await pumpStaff(
      tester,
      session: staffSession(permissions: <String>['inventory:read']),
      responder: (request) async {
        if (request.path == '/v1/auth/me') throw StateError('the transport broke');
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
      },
    );

    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.text('Staff workspace')),
    );
    final bool? refreshed = await tester.runAsync(
      () => container.read(permissionsProvider.notifier).refresh(),
    );

    expect(refreshed, isFalse);
    expect(container.read(permissionsProvider), isNotNull);
  });

  testWidgets('a signed-out app has nothing to refresh and asks nobody', (tester) async {
    final StaffBackend backend = StaffBackend();
    await pumpStaff(tester, backend: backend);

    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.text('Staff sign in')),
    );
    final bool? refreshed = await tester.runAsync(
      () => container.read(permissionsProvider.notifier).refresh(),
    );

    expect(refreshed, isFalse);
    expect(backend.meCalls, 0);
    expect(container.read(permissionsProvider), isNull);
  });
}
