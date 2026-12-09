import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/app/routes.dart';
import 'package:bkdash_staff/features/navigation/presentation/staff_shell.dart';
import 'package:bkdash_staff/features/permissions/application/permissions_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/staff_harness.dart';

/// The navigation is the permission registry rendered: a claim adds or removes
/// a tab, and a route guard enforces the same set on a deep link.
void main() {
  Finder inBar(String label) =>
      find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

  testWidgets('a warehouse account sees Home and Inventory, not Sales', (tester) async {
    await pumpStaff(tester, session: staffSession(permissions: <String>['inventory:read']));

    expect(inBar('Home'), findsOneWidget);
    expect(inBar('Inventory'), findsOneWidget);
    expect(inBar('More'), findsOneWidget);
    expect(inBar('Sales'), findsNothing);
    expect(inBar('Production'), findsNothing);
  });

  testWidgets('an administrator sees the five primary destinations', (tester) async {
    await pumpStaff(
      tester,
      session: staffSession(role: Role.admin, permissions: <String>[]),
    );

    expect(inBar('Home'), findsOneWidget);
    expect(inBar('Sales'), findsOneWidget);
    expect(inBar('Inventory'), findsOneWidget);
    expect(inBar('Production'), findsOneWidget);
    expect(inBar('More'), findsOneWidget);

    await tester.tap(inBar('More'));
    await tester.pumpAndSettle();

    expect(find.text('Procurement'), findsOneWidget);
    expect(find.text('HR'), findsOneWidget);
    expect(find.text('Finance'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
  });

  testWidgets('a deep link to a missing module opens the not-allowed state', (tester) async {
    await pumpStaff(tester, session: staffSession(permissions: <String>['inventory:read']));

    final BuildContext context = tester.element(find.byType(StaffShell));
    GoRouter.of(context).go(AppRoutes.sales);
    await tester.pumpAndSettle();

    expect(find.text('Access needed'), findsWidgets);
    expect(find.textContaining('Sales'), findsWidgets);
  });

  testWidgets('a revoked permission hides the module after a refresh', (tester) async {
    final StaffBackend backend = StaffBackend(
      session: staffSession(permissions: <String>['sales:read', 'inventory:read']),
      mePermissions: <String>['sales:read', 'inventory:read'],
    );
    await pumpStaff(
      tester,
      session: staffSession(permissions: <String>['sales:read', 'inventory:read']),
      backend: backend,
    );

    final BuildContext context = tester.element(find.byType(StaffShell));
    GoRouter.of(context).go(AppRoutes.sales);
    await tester.pumpAndSettle();
    expect(inBar('Sales'), findsOneWidget);

    backend.mePermissions = <String>['inventory:read'];
    final ProviderContainer container = ProviderScope.containerOf(context);
    // The refresh is a real HTTP round trip; run it outside the widget fake
    // async zone, then pump the navigation it causes.
    await tester.runAsync(() => container.read(permissionsProvider.notifier).refresh());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // The current route was guarded again as soon as the claims shrank.
    expect(find.text('Access needed'), findsWidgets);

    GoRouter.of(tester.element(find.text('Access needed').first)).go(AppRoutes.home);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(inBar('Sales'), findsNothing);
    expect(inBar('Inventory'), findsOneWidget);
  });

  testWidgets('a permission granted mid-session arrives after a refresh', (tester) async {
    final StaffBackend backend = StaffBackend(
      session: staffSession(permissions: <String>['inventory:read']),
      mePermissions: <String>['inventory:read'],
    );
    await pumpStaff(
      tester,
      session: staffSession(permissions: <String>['inventory:read']),
      backend: backend,
    );
    expect(inBar('Sales'), findsNothing);

    backend.mePermissions = <String>['inventory:read', 'sales:read'];
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(StaffShell)),
    );
    await tester.runAsync(() => container.read(permissionsProvider.notifier).refresh());
    await tester.pumpAndSettle();

    expect(inBar('Sales'), findsOneWidget);
  });

  testWidgets('a customer session cannot enter the staff shell', (tester) async {
    await pumpStaff(
      tester,
      session: staffSession(role: Role.customer, permissions: <String>[]),
    );

    expect(find.text('Staff account required'), findsWidgets);
    expect(find.byType(StaffShell), findsNothing);
  });

  testWidgets('a signed-out deep link carries the target to sign in', (tester) async {
    await pumpStaff(tester);

    final BuildContext context = tester.element(find.text('Staff sign in'));
    GoRouter.of(context).go(AppRoutes.inventory);
    await tester.pumpAndSettle();

    expect(find.text('Staff sign in'), findsOneWidget);
    expect(
      GoRouterState.of(tester.element(find.text('Staff sign in'))).uri.queryParameters['from'],
      AppRoutes.inventory,
    );
  });
}
