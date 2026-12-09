import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/app/routes.dart';
import 'package:bkdash_staff/features/navigation/application/forbidden.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/staff_harness.dart';

/// The staff app's one 403 reaction (design/02): re-read `/auth/me`, then show
/// the not-allowed explanation for the route the user tried to open. The server
/// still decides the action; this only makes the menu and the explanation agree.
void main() {
  GoRouter routerFor(String from) {
    return GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => showStaffFailure(
                  context,
                  ref,
                  const ForbiddenFailure(message: 'the server said no'),
                  from: from,
                ),
                child: const Text('forbidden'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.notAllowed,
          builder: (context, state) => Text('denied:${state.uri.queryParameters['from'] ?? ''}'),
        ),
      ],
    );
  }

  Future<AuthModule> pumpForbidden(WidgetTester tester, String from) async {
    final StaffBackend backend = StaffBackend(
      session: staffSession(permissions: <String>['inventory:read']),
      mePermissions: <String>['inventory:read', 'sales:read'],
    );
    final AuthModule module = staffAuthModule(
      session: staffSession(permissions: <String>['inventory:read']),
      responder: backend.responder,
    );
    addTearDown(module.dispose);
    await module.controller.restore();

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[authModuleProvider.overrideWithValue(module)],
        child: MaterialApp.router(routerConfig: routerFor(from)),
      ),
    );
    return module;
  }

  testWidgets('a 403 refreshes the claims and opens not-allowed with the target', (tester) async {
    final AuthModule module = await pumpForbidden(tester, AppRoutes.sales);

    await tester.tap(find.text('forbidden'));
    await tester.pump();
    // `/auth/me` is a real request through the mock transport; let its event
    // loop turn finish before the navigation is pumped.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(module.controller.session!.permissions, contains(Permission.salesRead));
    expect(find.text('denied:${AppRoutes.sales}'), findsOneWidget);
  });

  testWidgets('a 403 without a usable target explains Home, never a crafted route', (tester) async {
    await pumpForbidden(tester, 'https://evil.example/sales');

    await tester.tap(find.text('forbidden'));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(find.text('denied:${AppRoutes.home}'), findsOneWidget);
  });
}
