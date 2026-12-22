import 'package:bkdash_customer/app/navigation/route_redirect.dart';
import 'package:bkdash_customer/app/routes.dart';
import 'package:flutter_test/flutter_test.dart';

/// One row of the navigation table: a stage, where the user is, what is
/// carried, and where the app must land (null = stay).
final class _Case {
  const _Case(this.stage, this.location, {this.intended, this.carried, this.expected});

  final RouteStage stage;
  final String location;
  final String? intended;
  final String? carried;
  final String? expected;
}

const List<_Case> _cases = <_Case>[
  _Case(RouteStage.booting, '/welcome', expected: '/splash'),
  _Case(RouteStage.booting, '/orders', intended: '/orders', expected: '/splash?from=%2Forders'),
  _Case(RouteStage.startupFailed, '/splash', expected: '/startup-error'),
  _Case(
    RouteStage.updateRequired,
    '/orders',
    intended: '/orders',
    expected: '/update?from=%2Forders',
  ),
  _Case(RouteStage.onboarding, '/welcome', expected: '/onboarding'),
  _Case(
    RouteStage.onboarding,
    '/orders',
    intended: '/orders',
    expected: '/onboarding?from=%2Forders',
  ),
  _Case(RouteStage.onboarding, '/onboarding'),
  _Case(
    RouteStage.signedOut,
    '/onboarding',
    intended: '/orders',
    expected: '/welcome?from=%2Forders',
  ),
  _Case(RouteStage.signedOut, '/onboarding', expected: '/welcome'),
  _Case(RouteStage.signedOut, '/orders', intended: '/orders', expected: '/welcome?from=%2Forders'),
  _Case(RouteStage.signedOut, '/welcome'),
  _Case(
    RouteStage.signedOut,
    '/pending',
    intended: '/orders',
    carried: '/orders',
    expected: '/welcome?from=%2Forders',
  ),
  _Case(RouteStage.signedOut, '/no-such-screen', expected: '/welcome'),
  _Case(RouteStage.sessionLost, '/welcome'),
  _Case(RouteStage.sessionLost, '/login', intended: '/orders'),
  _Case(
    RouteStage.sessionLost,
    '/catalogue',
    intended: '/orders',
    expected: '/login?from=%2Forders',
  ),
  _Case(RouteStage.sessionLost, '/orders', expected: '/login?from=%2Forders'),
  _Case(RouteStage.sessionLost, '/register'),
  _Case(RouteStage.sessionLost, '/splash', expected: '/login'),
  _Case(
    RouteStage.accountLoading,
    '/orders',
    intended: '/orders',
    expected: '/splash?from=%2Forders',
  ),
  _Case(RouteStage.accountLoading, '/splash', intended: '/orders', carried: '/orders'),
  _Case(
    RouteStage.notProvisioned,
    '/orders',
    intended: '/orders',
    expected: '/preparing?from=%2Forders',
  ),
  _Case(
    RouteStage.notProvisioned,
    '/pending',
    intended: '/orders',
    carried: '/orders',
    expected: '/preparing?from=%2Forders',
  ),
  _Case(
    RouteStage.pendingApproval,
    '/orders',
    intended: '/orders',
    expected: '/pending?from=%2Forders',
  ),
  _Case(RouteStage.blocked, '/blocked'),
  _Case(
    RouteStage.accountFailed,
    '/orders',
    intended: '/orders',
    expected: '/account-error?from=%2Forders',
  ),
  _Case(RouteStage.active, '/catalogue'),
  _Case(RouteStage.active, '/settings'),
  _Case(
    RouteStage.active,
    '/welcome',
    intended: '/orders',
    carried: '/orders',
    expected: '/orders',
  ),
  _Case(RouteStage.active, '/splash', intended: '/orders', carried: '/orders', expected: '/orders'),
  _Case(RouteStage.active, '/welcome', expected: '/catalogue'),
  _Case(RouteStage.active, '/no-such-screen'),
];

void main() {
  group('redirectFor', () {
    for (final _Case c in _cases) {
      test('${c.stage.name} at ${c.location} → ${c.expected ?? 'stay'}', () {
        expect(
          redirectFor(
            stage: c.stage,
            location: c.location,
            intended: c.intended,
            carried: c.carried,
          ),
          c.expected,
        );
      });
    }

    test('every destination is stable when evaluated again', () {
      for (final _Case c in _cases) {
        final String? first = redirectFor(
          stage: c.stage,
          location: c.location,
          intended: c.intended,
          carried: c.carried,
        );
        if (first == null) continue;
        final Uri destination = Uri.parse(first);
        expect(
          redirectFor(
            stage: c.stage,
            location: destination.path,
            intended: AppRoutes.intendedTarget(destination.queryParameters['from']) ?? c.intended,
            carried: AppRoutes.intendedTarget(destination.queryParameters['from']),
          ),
          isNull,
          reason: '${c.stage.name} would loop at $destination',
        );
      }
    });
  });

  group('intendedTarget', () {
    test('accepts only signed-in shell locations', () {
      expect(AppRoutes.intendedTarget('/orders'), '/orders');
      expect(AppRoutes.intendedTarget('/account'), '/account');
      expect(AppRoutes.intendedTarget('/orders?status=REQUESTED'), '/orders?status=REQUESTED');
    });

    test('rejects gates, auth screens, other origins and malformed values', () {
      expect(AppRoutes.intendedTarget(null), isNull);
      expect(AppRoutes.intendedTarget(''), isNull);
      expect(AppRoutes.intendedTarget('/pending'), isNull);
      expect(AppRoutes.intendedTarget('/welcome'), isNull);
      expect(AppRoutes.intendedTarget('//evil.example'), isNull);
      expect(AppRoutes.intendedTarget('https://evil.example/orders'), isNull);
      expect(AppRoutes.intendedTarget('javascript:alert(1)'), isNull);
      expect(AppRoutes.intendedTarget('orders'), isNull);
    });
  });

  group('withFrom', () {
    test('encodes the target once and round-trips it', () {
      final String route = AppRoutes.withFrom('/preparing', '/orders?status=REQUESTED');
      final Uri uri = Uri.parse(route);

      expect(uri.path, '/preparing');
      expect(uri.queryParameters['from'], '/orders?status=REQUESTED');
      expect(AppRoutes.intendedTarget(uri.queryParameters['from']), '/orders?status=REQUESTED');
    });

    test('leaves the route alone without a target', () {
      expect(AppRoutes.withFrom('/welcome', null), '/welcome');
    });
  });

  group('App Links and cold start', () {
    const String host = 'dev.bkdash.example';

    test('accepts an https link on this host and keeps its path and query', () {
      expect(AppRoutes.coldStartLocation('https://$host/order/o-1', linkHost: host), '/order/o-1');
      expect(
        AppRoutes.coldStartLocation('https://$host/orders?status=REQUESTED', linkHost: host),
        '/orders?status=REQUESTED',
      );
      expect(AppRoutes.coldStartLocation('/order/o-1', linkHost: host), '/order/o-1');
    });

    test('rejects another host, scheme, credentials, port and non-destination', () {
      expect(AppRoutes.coldStartLocation('https://evil.example/order/o-1', linkHost: host), isNull);
      expect(AppRoutes.coldStartLocation('http://$host/order/o-1', linkHost: host), isNull);
      expect(AppRoutes.coldStartLocation('https://user@$host/order/o-1', linkHost: host), isNull);
      expect(AppRoutes.coldStartLocation('https://$host:8443/order/o-1', linkHost: host), isNull);
      expect(AppRoutes.coldStartLocation('https://$host/pending', linkHost: host), isNull);
      expect(AppRoutes.coldStartLocation('https://$host/no-such-screen', linkHost: host), isNull);
      expect(AppRoutes.coldStartLocation('/', linkHost: host), isNull);
      expect(AppRoutes.coldStartLocation(null, linkHost: host), isNull);
      expect(AppRoutes.coldStartLocation('', linkHost: host), isNull);
    });

    test('warm links pass the same host check', () {
      expect(AppRoutes.isTrustedLinkUri(Uri.parse('https://$host/orders'), linkHost: host), isTrue);
      expect(AppRoutes.isTrustedLinkUri(Uri.parse('/orders'), linkHost: host), isTrue);
      expect(
        AppRoutes.isTrustedLinkUri(Uri.parse('https://evil.example/orders'), linkHost: host),
        isFalse,
      );
      expect(AppRoutes.isTrustedLinkUri(Uri.parse('http://$host/orders'), linkHost: host), isFalse);
      expect(
        AppRoutes.isTrustedLinkUri(Uri.parse('https://$host:444/orders'), linkHost: host),
        isFalse,
      );
    });
  });
}
