import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/app/providers.dart';
import 'package:bkdash_staff/features/dashboard/application/dashboard_controller.dart';
import 'package:bkdash_staff/features/dashboard/data/dashboard_repository.dart';
import 'package:bkdash_staff/features/dashboard/domain/dashboard_snapshot.dart';
import 'package:bkdash_staff/features/home/presentation/action_queue_section.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/staff_harness.dart';

/// One dashboard body in the contract's shape; [payablesOk] flips the
/// suppliers part between present and `{ ok: false, reason }`.
Map<String, Object?> dashboardBody({bool payablesOk = true}) => <String, Object?>{
  'generatedAt': '2026-12-09T10:00:00.000Z',
  'businessDate': '2026-12-09',
  'baseCurrency': 'SYP',
  'partial': !payablesOk,
  'customers': <String, Object?>{
    'ok': true,
    'data': <String, Object?>{
      'totalExposureBase': '1250000.00',
      'customers': 12,
      'overLimit': 2,
      'fxRate': '15000.000000',
    },
  },
  'suppliers': payablesOk
      ? <String, Object?>{
          'ok': true,
          'data': <String, Object?>{
            'payables': <Object?>[
              <String, Object?>{'currency': 'SYP', 'outstanding': '400000.00'},
              <String, Object?>{'currency': 'USD', 'outstanding': '10.00'},
            ],
            'buckets': <Object?>[
              <String, Object?>{'bucket': 'current', 'outstanding': '400000.00'},
            ],
          },
        }
      : <String, Object?>{'ok': false, 'reason': 'unavailable'},
  'stock': <String, Object?>{
    'ok': true,
    'data': <String, Object?>{
      'items': 44,
      'lowStock': 3,
      'valueBase': '9876543.00',
      'truncated': false,
    },
  },
  'accounts': <String, Object?>{
    'ok': true,
    'data': <String, Object?>{
      'accounts': <Object?>[],
      'totals': <Object?>[
        <String, Object?>{'currency': 'SYP', 'balance': '500000.00'},
        <String, Object?>{'currency': 'USD', 'balance': '250.00'},
      ],
      'truncated': false,
    },
  },
  'todaySales': <String, Object?>{
    'ok': true,
    'data': <String, Object?>{'revenueBase': '330000.00'},
  },
};

/// A source that counts its calls and answers one prepared body.
final class _FakeDashboardSource implements DashboardSource {
  int calls = 0;

  @override
  Future<DashboardSnapshot> fetch() async {
    calls++;
    return DashboardSnapshot.fromJson(dashboardBody());
  }
}

void main() {
  group('DashboardSnapshot', () {
    test('keeps the parts that answered when one is missing', () {
      final DashboardSnapshot snapshot = DashboardSnapshot.fromJson(
        dashboardBody(payablesOk: false),
      );

      expect(snapshot.partial, isTrue);
      expect(snapshot.receivables, isA<DashboardAvailable<Receivables>>());
      expect(snapshot.stock, isA<DashboardAvailable<StockValue>>());
      expect(snapshot.payables, isA<DashboardUnavailable<Payables>>());
      expect((snapshot.payables as DashboardUnavailable<Payables>).reason, 'unavailable');
    });

    test('reads the totals, the rate and the aging buckets', () {
      final DashboardSnapshot snapshot = DashboardSnapshot.fromJson(dashboardBody());
      final Receivables receivables =
          (snapshot.receivables as DashboardAvailable<Receivables>).value;
      final Payables payables = (snapshot.payables as DashboardAvailable<Payables>).value;
      final Cash cash = (snapshot.cash as DashboardAvailable<Cash>).value;

      expect(receivables.totalExposureBase, '1250000.00');
      expect(receivables.overLimit, 2);
      expect(receivables.fxRate, '15000.000000');
      expect(payables.payables.length, 2);
      expect(payables.buckets.single.key, 'current');
      expect(cash.totals.singleWhere((entry) => entry.currency == 'USD').outstanding, '250.00');
    });

    test('a part that is neither ok nor failed fails loudly', () {
      final Map<String, Object?> body = dashboardBody();
      body['stock'] = <String, Object?>{'ok': true};
      expect(() => DashboardSnapshot.fromJson(body), throwsFormatException);
    });
  });

  group('DashboardController cache', () {
    ProviderContainer containerWith(_FakeDashboardSource source, FixedClock clock) {
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          dashboardRepositoryProvider.overrideWithValue(source),
          clockProvider.overrideWithValue(clock),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('serves a fetch younger than 60 s without another call', () async {
      final _FakeDashboardSource source = _FakeDashboardSource();
      final ProviderContainer container = containerWith(
        source,
        FixedClock(DateTime.utc(2026, 12, 9, 10)),
      );

      await container.read(dashboardProvider.future);
      container.invalidate(dashboardProvider);
      await container.read(dashboardProvider.future);

      expect(source.calls, 1);
    });

    test('an explicit refresh always asks the server', () async {
      final _FakeDashboardSource source = _FakeDashboardSource();
      final ProviderContainer container = containerWith(
        source,
        FixedClock(DateTime.utc(2026, 12, 9, 10)),
      );

      await container.read(dashboardProvider.future);
      await container.read(dashboardProvider.notifier).refresh();

      expect(source.calls, 2);
    });

    test('an answer older than 60 s is fetched again', () async {
      final _FakeDashboardSource source = _FakeDashboardSource();
      final FixedClock clock = FixedClock(DateTime.utc(2026, 12, 9, 10));
      final ProviderContainer container = containerWith(source, clock);

      await container.read(dashboardProvider.future);
      clock.advance(const Duration(seconds: 61));
      container.invalidate(dashboardProvider);
      await container.read(dashboardProvider.future);

      expect(source.calls, 2);
    });
  });

  group('home', () {
    testWidgets('one missing card does not blank the others', (tester) async {
      final Session session = staffSession(permissions: <String>['reports:read', 'sales:read']);
      await pumpStaff(
        tester,
        session: session,
        responder: _homeResponder(session: session, payablesOk: () => false),
      );

      expect(find.text('Receivables'), findsOneWidget);
      expect(find.text('Stock value'), findsOneWidget);
      expect(find.textContaining('1,250,000.00'), findsOneWidget);
      expect(find.textContaining('This section is temporarily unavailable.'), findsOneWidget);
    });

    testWidgets('a failing card retries without reloading the screen', (tester) async {
      int calls = 0;
      final Session session = staffSession(permissions: <String>['reports:read', 'sales:read']);
      await pumpStaff(
        tester,
        session: session,
        responder: _homeResponder(
          session: session,
          payablesOk: () {
            calls++;
            return calls > 1;
          },
        ),
      );

      expect(find.textContaining('This section is temporarily unavailable.'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.textContaining('This section is temporarily unavailable.'), findsNothing);
      expect(find.text('Payables'), findsOneWidget);
    });

    testWidgets('the currency toggle converts the base figures', (tester) async {
      final Session session = staffSession(permissions: <String>['reports:read', 'sales:read']);
      await pumpStaff(
        tester,
        session: session,
        responder: _homeResponder(session: session),
      );

      expect(find.textContaining('1,250,000.00'), findsOneWidget);

      await tester.tap(find.text('USD'));
      await tester.pumpAndSettle();

      // 1,250,000 SYP at 15,000 SYP per USD.
      expect(find.textContaining('83.33'), findsOneWidget);
    });

    testWidgets('without reports:read the dashboard is explained, not empty', (tester) async {
      final Session session = staffSession(permissions: <String>['sales:read']);
      await pumpStaff(
        tester,
        session: session,
        responder: _homeResponder(session: session),
      );

      expect(find.text('The dashboard needs the reports permission.'), findsOneWidget);
      expect(find.text('Receivables'), findsNothing);
    });

    testWidgets('a reader sees no quick action', (tester) async {
      final Session reader = staffSession(permissions: <String>['sales:read']);
      await pumpStaff(
        tester,
        session: reader,
        responder: _homeResponder(session: reader),
      );

      expect(find.text('Quick actions'), findsNothing);
      expect(find.text('New invoice'), findsNothing);
    });

    testWidgets('quick actions follow the claimed permissions', (tester) async {
      final Session clerk = staffSession(
        permissions: <String>['sales:read', 'sales:write', 'sales:pay'],
      );
      await pumpStaff(
        tester,
        session: clerk,
        responder: _homeResponder(session: clerk),
      );

      expect(find.text('New invoice'), findsOneWidget);
      expect(find.text('Record payment'), findsOneWidget);
      expect(find.text('Cash sale'), findsOneWidget);
      expect(find.text('Stock check'), findsNothing);
      expect(find.text('Attendance'), findsNothing);
    });

    testWidgets('the queue lists the three counts and refreshes on resume', (tester) async {
      int orders = 4;
      final Session session = staffSession(permissions: <String>['sales:read']);
      await pumpStaff(
        tester,
        session: session,
        responder: (request) async {
          if (request.path == '/v1/orders' || request.path == '/v1/customers') {
            return jsonResponse(<String, Object?>{
              request.path == '/v1/orders' ? 'orders' : 'customers': <Object?>[],
              'total': request.path == '/v1/orders' ? orders : 2,
              'limit': 1,
              'offset': 0,
            });
          }
          if (request.path == '/v1/invoices') {
            return jsonResponse(<String, Object?>{
              'invoices': <Object?>[],
              'total': 1,
              'limit': 1,
              'offset': 0,
            });
          }
          return StaffBackend(session: session).responder(request);
        },
      );

      expect(find.textContaining('Orders waiting for confirmation: 4'), findsOneWidget);
      expect(find.textContaining('Customers waiting for approval: 2'), findsOneWidget);
      expect(find.textContaining('Drafts: 1'), findsOneWidget);

      orders = 7;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.textContaining('Orders waiting for confirmation: 7'), findsOneWidget);
    });

    testWidgets('an unreadable queue offers a retry instead of a silent gap', (tester) async {
      int attempts = 0;
      final Session session = staffSession(permissions: <String>['sales:read']);
      await pumpStaff(
        tester,
        session: session,
        responder: (request) async {
          if (request.path == '/v1/dashboard') return jsonResponse(dashboardBody());
          if (request.path == '/v1/orders' ||
              request.path == '/v1/customers' ||
              request.path == '/v1/invoices') {
            attempts++;
            return jsonResponse(<String, Object?>{
              'code': 'internal_error',
              'message': 'down',
            }, statusCode: 500);
          }
          return StaffBackend(session: session).responder(request);
        },
      );

      expect(find.text('The action queue could not be read.'), findsOneWidget);

      final int before = attempts;
      await tester.tap(
        find.descendant(of: find.byType(ActionQueueSection), matching: find.text('Retry')),
      );
      await tester.pump();
      // A 5xx GET is retried twice with jittered backoff (at most 900 ms), so
      // walk past both retries; a frame-only settle leaves their timers
      // pending on a fast machine and fails the test teardown.
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(attempts, greaterThan(before));
    });
  });
}

/// The home's transport: dashboard, the three lists, and the real auth answers
/// for [session] (so `/auth/me` returns the same claims the test signed in with).
DioResponder _homeResponder({
  Session? session,
  bool Function()? payablesOk,
  Map<String, Object?>? dashboard,
}) {
  final Session signedIn = session ?? staffSession();
  return (request) async {
    if (request.path == '/v1/dashboard') {
      return jsonResponse(dashboard ?? dashboardBody(payablesOk: payablesOk?.call() ?? true));
    }
    if (request.path == '/v1/orders' ||
        request.path == '/v1/customers' ||
        request.path == '/v1/invoices') {
      return jsonResponse(<String, Object?>{
        if (request.path == '/v1/orders') 'orders': <Object?>[],
        if (request.path == '/v1/customers') 'customers': <Object?>[],
        if (request.path == '/v1/invoices') 'invoices': <Object?>[],
        'total': 0,
        'limit': 1,
        'offset': 0,
      });
    }
    return StaffBackend(session: signedIn).responder(request);
  };
}
