import 'package:bkdash_customer/app/providers.dart';
import 'package:bkdash_customer/features/account/application/account_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fake_me_backend.dart';

void main() {
  testWidgets('pending explains, offers the configured contact and refreshes on a pull', (
    tester,
  ) async {
    Uri? opened;
    final app = await pumpCustomer(
      tester,
      session: signedInSession(),
      backend: FakeMeBackend(status: 'PENDING_APPROVAL'),
      config: testConfig(
        support: <String, Object?>{'phone': '+963 11 123 4567', 'email': 'sales@bkdash.example'},
      ),
      overrides: <Override>[
        urlOpenerProvider.overrideWithValue((Uri url) async {
          opened = url;
          return true;
        }),
      ],
    );

    expect(find.text('Your account is under review'), findsOneWidget);
    expect(find.text('Call the factory'), findsOneWidget);
    expect(find.text('Email the factory'), findsOneWidget);

    await tester.tap(find.text('Call the factory'));
    await tester.pumpAndSettle();
    expect(opened, Uri.parse('tel:+963111234567'));

    await tester.tap(find.text('Email the factory'));
    await tester.pumpAndSettle();
    expect(opened, Uri.parse('mailto:sales@bkdash.example'));

    app.backend.status = 'ACTIVE';
    await tester.fling(find.byType(CustomScrollView), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('blocked offers the configured contact and refreshes too', (tester) async {
    final app = await pumpCustomer(
      tester,
      session: signedInSession(),
      backend: FakeMeBackend(status: 'BLOCKED'),
      config: testConfig(support: <String, Object?>{'email': 'sales@bkdash.example'}),
    );

    expect(find.text('Account suspended'), findsOneWidget);
    expect(find.text('Email the factory'), findsOneWidget);
    expect(find.text('Call the factory'), findsNothing);

    app.backend.status = 'ACTIVE';
    await tester.fling(find.byType(CustomScrollView), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('preparing says when the automatic checks are spent and retries', (tester) async {
    final app = await pumpCustomer(
      tester,
      session: signedInSession(),
      backend: FakeMeBackend(status: null),
      overrides: <Override>[accountPollDelaysProvider.overrideWithValue(const <Duration>[])],
    );

    expect(find.text('Preparing your account'), findsOneWidget);
    expect(find.textContaining('taking longer than usual'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    app.backend.status = 'ACTIVE';
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('a contact action with no dialler explains instead of failing silently', (
    tester,
  ) async {
    await pumpCustomer(
      tester,
      session: signedInSession(),
      backend: FakeMeBackend(status: 'PENDING_APPROVAL'),
      config: testConfig(support: <String, Object?>{'phone': '+963111234567'}),
      overrides: <Override>[urlOpenerProvider.overrideWithValue((Uri url) async => false)],
    );

    await tester.tap(find.text('Call the factory'));
    await tester.pumpAndSettle();

    expect(find.text('Could not open the contact app'), findsOneWidget);
  });

  testWidgets('a gate without a configured contact shows no contact action', (tester) async {
    await pumpCustomer(
      tester,
      session: signedInSession(),
      backend: FakeMeBackend(status: 'PENDING_APPROVAL'),
    );

    expect(find.text('Call the factory'), findsNothing);
    expect(find.text('Email the factory'), findsNothing);
  });
}
