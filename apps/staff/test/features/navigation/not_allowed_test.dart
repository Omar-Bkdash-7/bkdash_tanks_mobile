import 'package:bkdash_staff/app/routes.dart';
import 'package:bkdash_staff/features/navigation/presentation/staff_shell.dart';
import 'package:bkdash_staff/features/sales/presentation/customers_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/staff_harness.dart';

/// The not-allowed screen is the 403 path of design/02: retry re-reads
/// `/auth/me`, then either opens the target or explains the server's answer.
void main() {
  Future<StaffBackend> openSalesWithoutPermission(WidgetTester tester) async {
    final StaffBackend backend = StaffBackend(
      session: staffSession(permissions: <String>['inventory:read']),
      mePermissions: <String>['inventory:read'],
    );
    await pumpStaff(
      tester,
      session: staffSession(permissions: <String>['inventory:read']),
      backend: backend,
    );

    GoRouter.of(tester.element(find.byType(StaffShell))).go(AppRoutes.sales);
    await tester.pumpAndSettle();
    expect(find.text('Access needed'), findsWidgets);
    return backend;
  }

  Future<void> retry(WidgetTester tester) async {
    await tester.tap(find.text('Retry'));
    await tester.pump();
    // `/auth/me` is a real request through the mock transport; let its event
    // loop turn finish before the navigation it causes is pumped.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }

  testWidgets('a permission granted elsewhere opens the target on retry', (tester) async {
    final StaffBackend backend = await openSalesWithoutPermission(tester);

    backend.mePermissions = <String>['inventory:read', 'sales:read'];
    await retry(tester);

    expect(find.byType(CustomersScreen), findsOneWidget);
    expect(find.text('Access needed'), findsNothing);
  });

  testWidgets('a successful refresh that still lacks the permission stays here', (tester) async {
    await openSalesWithoutPermission(tester);

    await retry(tester);

    expect(find.text('Access needed'), findsWidgets);
    expect(find.text('You do not have permission for this action'), findsOneWidget);
  });

  testWidgets('a failed refresh says so, without a fabricated denial', (tester) async {
    final StaffBackend backend = await openSalesWithoutPermission(tester);
    // 400 is not retried by the client (only 429/5xx are), so the screen gets
    // its failure on the first answer and shows the network explanation.
    backend.meStatus = 400;

    await retry(tester);

    expect(find.text('Access needed'), findsWidgets);
    expect(find.text('Could not reach the server'), findsOneWidget);
  });
}
