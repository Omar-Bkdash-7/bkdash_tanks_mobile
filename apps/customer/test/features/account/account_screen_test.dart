import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_customer/app/providers.dart';
import 'package:bkdash_customer/features/preferences/domain/app_preferences.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_observability/bkdash_observability.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fake_me_backend.dart';

Future<TestApp> _pumpAccount(
  WidgetTester tester, {
  FakeMeBackend? backend,
  SystemConfig? config,
  List<Override> overrides = const <Override>[],
}) async {
  final TestApp app = await pumpCustomer(
    tester,
    session: signedInSession(),
    backend: backend,
    config: config,
    overrides: overrides,
  );
  await tester.tap(find.text('Account'));
  await tester.pumpAndSettle();
  return app;
}

void main() {
  testWidgets('the account screen shows the read-only customer profile', (tester) async {
    final FakeMeBackend backend = FakeMeBackend(status: 'ACTIVE')
      ..contactName = 'Rana'
      ..phone = '+963 11 123 4567'
      ..email = 'rana@example.com'
      ..address = 'Factory road'
      ..city = 'Damascus';
    await _pumpAccount(tester, backend: backend);

    expect(find.text('Contract Customer'), findsOneWidget);
    expect(find.text('Customer code'), findsOneWidget);
    expect(find.textContaining('C-0001'), findsOneWidget);
    expect(find.text('Rana'), findsOneWidget);
    expect(find.textContaining('+963 11 123 4567'), findsOneWidget);
    expect(find.textContaining('rana@example.com'), findsOneWidget);
    expect(find.text('Factory road'), findsOneWidget);
    expect(find.text('Damascus'), findsOneWidget);
    // The token's identifiers stay available for a support call.
    expect(find.text(meTestUserId), findsOneWidget);
  });

  testWidgets('support and legal actions come from the config and open their targets', (
    tester,
  ) async {
    final List<Uri> opened = <Uri>[];
    await _pumpAccount(
      tester,
      config: testConfig(
        support: <String, Object?>{'phone': '+963 11 123 4567', 'email': 'help@bkdash.example'},
        legal: <String, Object?>{
          'termsUrl': 'https://bkdash.example/terms',
          'privacyUrl': 'https://bkdash.example/privacy',
        },
      ),
      overrides: <Override>[
        urlOpenerProvider.overrideWithValue((Uri url) async {
          opened.add(url);
          return true;
        }),
      ],
    );

    expect(find.text('Help and legal'), findsOneWidget);

    for (final Key key in const <Key>[
      Key('support_call'),
      Key('support_email'),
      Key('legal_terms'),
      Key('legal_privacy'),
    ]) {
      await tester.ensureVisible(find.byKey(key));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
    }

    expect(opened, <Uri>[
      Uri(scheme: 'tel', path: '+963111234567'),
      Uri(scheme: 'mailto', path: 'help@bkdash.example'),
      Uri.parse('https://bkdash.example/terms'),
      Uri.parse('https://bkdash.example/privacy'),
    ]);
  });

  testWidgets('a deployment without support or legal content hides the card', (tester) async {
    await _pumpAccount(tester);

    expect(find.text('Help and legal'), findsNothing);
    expect(find.byKey(const Key('support_call')), findsNothing);
    expect(find.byKey(const Key('legal_terms')), findsNothing);
  });

  testWidgets('diagnostics carry the build, contract and support codes, never PII', (tester) async {
    final FakeMeBackend backend = FakeMeBackend(status: 'ACTIVE')
      ..contactName = 'Rana'
      ..phone = '+963111234567'
      ..email = 'rana@example.com'
      ..address = 'Factory road'
      ..city = 'Damascus';
    final CorrelationHistory history = CorrelationHistory()..add('support-42');
    await _pumpAccount(
      tester,
      backend: backend,
      overrides: <Override>[correlationHistoryProvider.overrideWithValue(history)],
    );

    await tester.ensureVisible(find.text('App diagnostics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('App diagnostics'));
    await tester.pumpAndSettle();

    final BkdDiagnosticsScreen screen = tester.widget<BkdDiagnosticsScreen>(
      find.byType(BkdDiagnosticsScreen),
    );
    final String report = screen.report.toShareText();
    expect(report, contains('0.1.0'));
    expect(report, contains('DEV'));
    expect(report, contains('9.9.9'));
    expect(report, contains('support-42'));
    expect(report, isNot(contains('+963111234567')));
    expect(report, isNot(contains('rana@example.com')));
    expect(report, isNot(contains('Rana')));
    expect(report, isNot(contains('Factory road')));
    expect(report, isNot(contains('Damascus')));
    expect(report, isNot(contains(meTestCustomerId)));
    expect(report, isNot(contains(meTestUserId)));
  });

  testWidgets('the app still opens the account screen when a stored preference is Arabic', (
    tester,
  ) async {
    // Guards the RTL layout of the new profile card at the default test width.
    final FakeMeBackend backend = FakeMeBackend(status: 'ACTIVE')
      ..contactName = 'رنا'
      ..phone = '+963111234567'
      ..email = 'rana@example.com'
      ..address = 'طريق المصنع'
      ..city = 'دمشق';
    await pumpCustomer(
      tester,
      session: signedInSession(),
      backend: backend,
      storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    );
    await tester.tap(find.text('حسابي'));
    await tester.pumpAndSettle();

    expect(find.text('جهة الاتصال'), findsOneWidget);
    expect(find.text('دمشق'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
