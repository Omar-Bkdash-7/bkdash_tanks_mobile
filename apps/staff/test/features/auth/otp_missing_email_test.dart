import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/features/auth/presentation/otp_missing_email_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// A deep link to `/otp` carries the address the code belongs to. Without it
/// the screen says why and offers the only useful exit: sign in again.
void main() {
  testWidgets('a code link without an address explains and returns to sign in', (tester) async {
    final GoRouter router = GoRouter(
      initialLocation: '/otp',
      routes: <RouteBase>[
        GoRoute(path: '/otp', builder: (context, state) => const OtpMissingEmailScreen()),
        GoRoute(
          path: '/login',
          builder: (context, state) => const Scaffold(body: Text('login-route')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        theme: BkdTheme.light(brand: BkdBrand.staff),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Enter the code'), findsOneWidget);
    expect(find.text('This link has no email address. Start again from sign in.'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('login-route'), findsOneWidget);
  });
}
