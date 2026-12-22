import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/app/navigation/route_redirect.dart';
import 'package:bkdash_staff/app/routes.dart';
import 'package:flutter_test/flutter_test.dart';

/// The whole navigation map as a table: no router, no network, no widgets.
void main() {
  group('startup stages', () {
    test('a booting app shows the splash and carries the deep link', () {
      expect(
        redirectFor(stage: StaffRouteStage.booting, location: AppRoutes.sales),
        AppRoutes.withFrom(AppRoutes.splash, AppRoutes.sales),
      );
    });

    test('a failed bootstrap shows the startup error', () {
      expect(
        redirectFor(stage: StaffRouteStage.startupFailed, location: AppRoutes.login),
        AppRoutes.startupError,
      );
    });

    test('a hard update gate holds every other route', () {
      expect(
        redirectFor(
          stage: StaffRouteStage.updateRequired,
          location: AppRoutes.home,
          intended: AppRoutes.sales,
        ),
        AppRoutes.withFrom(AppRoutes.update, AppRoutes.sales),
      );
    });

    test('a stage does not redirect to itself twice', () {
      expect(redirectFor(stage: StaffRouteStage.booting, location: AppRoutes.splash), isNull);
    });
  });

  group('onboarding', () {
    test('a first launch opens onboarding from any route', () {
      expect(
        redirectFor(stage: StaffRouteStage.onboarding, location: AppRoutes.login),
        AppRoutes.onboarding,
      );
    });

    test('onboarding itself is left alone', () {
      expect(
        redirectFor(stage: StaffRouteStage.onboarding, location: AppRoutes.onboarding),
        isNull,
      );
    });
  });

  group('signed out', () {
    test('a public auth route stays', () {
      expect(redirectFor(stage: StaffRouteStage.signedOut, location: AppRoutes.login), isNull);
      expect(redirectFor(stage: StaffRouteStage.signedOut, location: AppRoutes.otp), isNull);
    });

    test('a protected route becomes login with the target', () {
      expect(
        redirectFor(stage: StaffRouteStage.signedOut, location: AppRoutes.sales),
        AppRoutes.withFrom(AppRoutes.login, AppRoutes.sales),
      );
    });

    test('onboarding completed becomes login, not the shell', () {
      expect(
        redirectFor(
          stage: StaffRouteStage.signedOut,
          location: AppRoutes.onboarding,
          intended: AppRoutes.inventory,
        ),
        AppRoutes.withFrom(AppRoutes.login, AppRoutes.inventory),
      );
    });

    test('an unknown deep link is not carried through login', () {
      expect(redirectFor(stage: StaffRouteStage.signedOut, location: '/crafted'), AppRoutes.login);
    });

    test('an order deep link keeps its detail target through login', () {
      expect(
        redirectFor(stage: StaffRouteStage.signedOut, location: AppRoutes.order('o-1')),
        AppRoutes.withFrom(AppRoutes.login, AppRoutes.order('o-1')),
      );
    });
  });

  group('role gate', () {
    test('a customer session is sent to the staff-only explanation', () {
      expect(
        redirectFor(stage: StaffRouteStage.wrongRole, location: AppRoutes.home),
        AppRoutes.wrongApp,
      );
    });

    test('the explanation itself stays while the role is wrong', () {
      expect(redirectFor(stage: StaffRouteStage.wrongRole, location: AppRoutes.wrongApp), isNull);
    });
  });

  group('active shell', () {
    const Permissions inventoryOnly = Permissions(
      role: Role.staff,
      granted: <Permission>{Permission.inventoryRead},
    );
    const Permissions admin = Permissions(role: Role.admin);

    test('a permitted route stays', () {
      expect(
        redirectFor(
          stage: StaffRouteStage.active,
          location: AppRoutes.inventory,
          permissions: inventoryOnly,
        ),
        isNull,
      );
    });

    test('a missing permission becomes the not-allowed explanation', () {
      expect(
        redirectFor(
          stage: StaffRouteStage.active,
          location: AppRoutes.sales,
          permissions: inventoryOnly,
        ),
        AppRoutes.withFrom(AppRoutes.notAllowed, AppRoutes.sales),
      );
    });

    test('an admin holds every module implicitly', () {
      expect(
        redirectFor(stage: StaffRouteStage.active, location: AppRoutes.admin, permissions: admin),
        isNull,
      );
    });

    test('a carried target wins over the shell root', () {
      expect(
        redirectFor(
          stage: StaffRouteStage.active,
          location: AppRoutes.home,
          intended: AppRoutes.finance,
          permissions: admin,
        ),
        AppRoutes.finance,
      );
    });

    test('the not-allowed screen can be left by its own retry', () {
      expect(redirectFor(stage: StaffRouteStage.active, location: AppRoutes.notAllowed), isNull);
    });

    test('a wrong-app explanation is left once the session is usable', () {
      expect(
        redirectFor(stage: StaffRouteStage.active, location: AppRoutes.wrongApp),
        AppRoutes.home,
      );
    });

    test('an unknown deep link keeps the router error screen', () {
      expect(
        redirectFor(stage: StaffRouteStage.active, location: '/crafted', permissions: admin),
        isNull,
      );
    });

    test('a nested sales route inherits the Sales permission', () {
      expect(
        redirectFor(
          stage: StaffRouteStage.active,
          location: AppRoutes.order('o-1'),
          permissions: inventoryOnly,
        ),
        AppRoutes.withFrom(AppRoutes.notAllowed, AppRoutes.order('o-1')),
      );
      expect(
        redirectFor(
          stage: StaffRouteStage.active,
          location: AppRoutes.order('o-1'),
          permissions: admin,
        ),
        isNull,
      );
    });
  });

  group('intended targets', () {
    test('only signed-in shell routes are carried', () {
      expect(AppRoutes.intendedTarget(AppRoutes.sales), AppRoutes.sales);
      expect(AppRoutes.intendedTarget('${AppRoutes.sales}?filter=open'), isNotNull);
      expect(AppRoutes.intendedTarget(AppRoutes.login), isNull);
      expect(AppRoutes.intendedTarget(AppRoutes.notAllowed), isNull);
      expect(AppRoutes.intendedTarget('https://evil.example/sales'), isNull);
      expect(AppRoutes.intendedTarget('//evil.example/sales'), isNull);
      expect(AppRoutes.intendedTarget('/crafted'), isNull);
      expect(AppRoutes.intendedTarget(null), isNull);
    });

    test('the S2 list and detail routes are carried', () {
      for (final String target in <String>[
        AppRoutes.priceLists,
        AppRoutes.orders,
        AppRoutes.invoices,
        AppRoutes.orderNew,
        AppRoutes.invoiceNew,
        AppRoutes.order('o-1'),
        AppRoutes.invoice('i-1'),
        AppRoutes.priceList('p-1'),
        AppRoutes.customerStatement('c-1', currency: 'USD'),
      ]) {
        expect(AppRoutes.intendedTarget(target), target, reason: target);
      }
    });

    test('a dot segment cannot climb out of a permitted prefix', () {
      expect(AppRoutes.intendedTarget('/sales/orders/../../login'), isNull);
      expect(AppRoutes.intendedTarget('/sales/orders/%2e%2e/%2e%2e/login'), isNull);
      expect(AppRoutes.intendedTarget('/salesman'), isNull);
    });
  });

  group('App Links and cold start', () {
    const String host = 'dev.bkdash.example';

    test('accepts an https link on this host and keeps its path and query', () {
      expect(
        AppRoutes.coldStartLocation('https://$host/sales/orders/o-1', linkHost: host),
        '/sales/orders/o-1',
      );
      expect(
        AppRoutes.coldStartLocation('https://$host/sales/invoices/i-1', linkHost: host),
        '/sales/invoices/i-1',
      );
      expect(
        AppRoutes.coldStartLocation('https://$host/sales/orders?filter=open', linkHost: host),
        '/sales/orders?filter=open',
      );
      expect(
        AppRoutes.coldStartLocation('/sales/invoices/i-1', linkHost: host),
        '/sales/invoices/i-1',
      );
    });

    test('rejects another host, scheme, credentials, port and non-destination', () {
      expect(
        AppRoutes.coldStartLocation('https://evil.example/sales/orders/o-1', linkHost: host),
        isNull,
      );
      expect(AppRoutes.coldStartLocation('http://$host/sales/orders/o-1', linkHost: host), isNull);
      expect(
        AppRoutes.coldStartLocation('https://user@$host/sales/orders/o-1', linkHost: host),
        isNull,
      );
      expect(
        AppRoutes.coldStartLocation('https://$host:8443/sales/orders/o-1', linkHost: host),
        isNull,
      );
      expect(AppRoutes.coldStartLocation('https://$host/login', linkHost: host), isNull);
      expect(AppRoutes.coldStartLocation('https://$host/not-allowed', linkHost: host), isNull);
      expect(AppRoutes.coldStartLocation('https://$host/salesman', linkHost: host), isNull);
      expect(AppRoutes.coldStartLocation('https://$host/', linkHost: host), isNull);
      expect(AppRoutes.coldStartLocation(null, linkHost: host), isNull);
      expect(AppRoutes.coldStartLocation('', linkHost: host), isNull);
    });

    test('warm links pass the same host check', () {
      expect(AppRoutes.isTrustedLinkUri(Uri.parse('https://$host/sales'), linkHost: host), isTrue);
      expect(AppRoutes.isTrustedLinkUri(Uri.parse('/sales'), linkHost: host), isTrue);
      expect(
        AppRoutes.isTrustedLinkUri(Uri.parse('https://evil.example/sales'), linkHost: host),
        isFalse,
      );
      expect(AppRoutes.isTrustedLinkUri(Uri.parse('http://$host/sales'), linkHost: host), isFalse);
      expect(
        AppRoutes.isTrustedLinkUri(Uri.parse('https://$host:444/sales'), linkHost: host),
        isFalse,
      );
    });
  });
}
