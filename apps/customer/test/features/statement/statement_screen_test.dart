import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/app/routes.dart';
import 'package:bkdash_customer/features/preferences/domain/app_preferences.dart';
import 'package:bkdash_customer/features/statement/application/statement_providers.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/app_harness.dart';
import '../../support/fake_me_backend.dart';
import 'statement_fixture.dart';

/// The same three routes every statement test needs: `/me`, the shell's orders
/// list, and the statement itself.
DioResponder _backend({
  required Map<String, Object?> Function(RequestOptions request) statement,
  List<RequestOptions>? requests,
  int statementStatus = 200,
}) {
  return (RequestOptions request) async {
    if (request.path == '/v1/me') {
      return jsonResponse(meJson(status: 'ACTIVE'));
    }
    if (request.path == '/v1/me/orders' && request.method == 'GET') {
      return jsonResponse(<String, Object?>{
        'orders': <Object?>[],
        'total': 0,
        'limit': 20,
        'offset': 0,
      });
    }
    if (request.path == '/v1/me/statement') {
      requests?.add(request);
      if (statementStatus != 200) {
        return jsonResponse(<String, Object?>{
          'code': 'internal_error',
          'message': 'the server failed',
        }, statusCode: statementStatus);
      }
      return jsonResponse(statement(request));
    }
    return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
  };
}

Future<void> _pumpStatement(
  WidgetTester tester, {
  required DioResponder responder,
  AppPreferences preferences = const AppPreferences.chosen(language: AppLanguage.en),
  List<Override> overrides = const <Override>[],
  bool allowIsolate = false,
}) async {
  final DateTime now = DateTime.utc(2026, 1, 15, 9);
  tester.view.physicalSize = const Size(390, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpCustomer(
    tester,
    session: signedInSession(),
    responder: responder,
    storedPreferences: preferences,
    clock: FixedClock(now),
    overrides: overrides,
  );
  GoRouter.of(tester.element(find.byType(Scaffold).first)).go(AppRoutes.statement);
  if (allowIsolate) {
    // Dio decodes a response over 50 KB in an isolate; fake-async pumps never
    // yield to it, so this one test gives the isolate real wall-clock time.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the server balances and the running balance after each row', (tester) async {
    final Map<String, Object?> body = statementJson(
      opening: '1000.00',
      closing: '850.50',
      entries: <Map<String, Object?>>[
        statementEntryJson(id: 'e-1', type: 'INVOICE', amount: '250.50', note: 'INV-1'),
        statementEntryJson(id: 'e-2', type: 'PAYMENT', amount: '-400.00'),
      ],
    );
    await _pumpStatement(tester, responder: _backend(statement: (_) => body));

    expect(find.text('Opening balance'), findsOneWidget);
    expect(find.text('Closing balance'), findsOneWidget);
    expect(find.text('${isolateLtr('1,000.00')} SYP'), findsOneWidget);
    expect(find.text('${isolateLtr('850.50')} SYP'), findsOneWidget);
    expect(find.text('Invoice'), findsOneWidget);
    expect(find.text('Payment'), findsOneWidget);
    expect(find.textContaining('Running balance: ${isolateLtr('1,250.50')} SYP'), findsOneWidget);
    expect(find.textContaining('Running balance: ${isolateLtr('850.50')} SYP'), findsOneWidget);
  });

  testWidgets('an Arabic RTL screen keeps a negative amount as one LTR run', (tester) async {
    final Map<String, Object?> body = statementJson(
      opening: '0.00',
      closing: '-149.50',
      entries: <Map<String, Object?>>[
        statementEntryJson(id: 'e-1', type: 'INVOICE', amount: '250.50'),
        statementEntryJson(id: 'e-2', type: 'PAYMENT', amount: '-400.00'),
      ],
    );
    await _pumpStatement(
      tester,
      responder: _backend(statement: (_) => body),
      preferences: const AppPreferences.chosen(language: AppLanguage.ar),
    );

    final Finder negative = find.text('${isolateLtr('-149.50')} SYP');
    expect(negative, findsOneWidget);
    expect(
      Directionality.of(tester.element(negative)),
      TextDirection.rtl,
      reason: 'the surrounding screen is RTL; only the number is isolated LTR',
    );
    expect(find.textContaining('الرصيد التراكمي: ${isolateLtr('-149.50')} SYP'), findsOneWidget);
  });

  testWidgets('an empty window explains the range and keeps the balances', (tester) async {
    final Map<String, Object?> body = statementJson(
      opening: '125.00',
      closing: '125.00',
      entries: <Map<String, Object?>>[],
    );
    await _pumpStatement(tester, responder: _backend(statement: (_) => body));

    expect(find.byKey(const Key('statement_empty')), findsOneWidget);
    expect(find.text('No entries in this period'), findsOneWidget);
    expect(find.text('${isolateLtr('125.00')} SYP'), findsNWidgets(2));
  });

  testWidgets('the preset chips ask the factory calendar for their window', (tester) async {
    final List<RequestOptions> requests = <RequestOptions>[];
    Map<String, Object?> body(RequestOptions request) {
      return statementJson(
        currency: request.queryParameters['currency']! as String,
        closing: '0.00',
        entries: <Map<String, Object?>>[],
      );
    }

    await _pumpStatement(
      tester,
      responder: _backend(statement: body, requests: requests),
    );

    expect(requests.single.queryParameters, containsPair('currency', 'SYP'));
    expect(requests.single.queryParameters, containsPair('from', '2026-01-01'));
    expect(requests.single.queryParameters, isNot(contains('to')));
    expect(find.textContaining('01/01/2026'), findsOneWidget);

    await tester.tap(find.byKey(const Key('statement_preset_30_days')));
    await tester.pumpAndSettle();

    expect(requests.last.queryParameters, containsPair('from', '2025-12-17'));
    expect(find.textContaining('17/12/2025'), findsOneWidget);

    await tester.tap(find.text('USD'));
    await tester.pumpAndSettle();

    expect(requests.last.queryParameters, containsPair('currency', 'USD'));
  });

  testWidgets('share sends the server CSV, not a locally rendered copy', (tester) async {
    final List<RequestOptions> requests = <RequestOptions>[];
    const String csv = 'date,type,amount\n2026-01-10,INVOICE,250.50\n';
    final Map<String, Object?> body = statementJson(
      closing: '250.50',
      entries: <Map<String, Object?>>[
        statementEntryJson(id: 'e-1', type: 'INVOICE', amount: '250.50'),
      ],
      format: 'CSV',
      csv: csv,
    );
    final List<({String csv, String fileName, String subject})> shared =
        <({String csv, String fileName, String subject})>[];
    Future<void> recordShare({
      required String csv,
      required String fileName,
      required String subject,
    }) async {
      shared.add((csv: csv, fileName: fileName, subject: subject));
    }

    await _pumpStatement(
      tester,
      responder: _backend(statement: (_) => body, requests: requests),
      overrides: <Override>[statementShareProvider.overrideWithValue(recordShare)],
    );

    await tester.tap(find.byKey(const Key('statement_share_csv')));
    await tester.pumpAndSettle();

    expect(shared.single.csv, csv);
    expect(shared.single.fileName, 'statement-SYP-2026-01-01_today.csv');
    expect(shared.single.subject, 'Statement (SYP)');
    expect(
      requests.map((RequestOptions request) => request.queryParameters['format']),
      contains('CSV'),
    );
  });

  testWidgets('a long statement builds only the rows near the viewport', (tester) async {
    final List<Map<String, Object?>> entries = <Map<String, Object?>>[
      for (int i = 1; i <= 299; i++)
        statementEntryJson(id: 'e-$i', type: 'INVOICE', amount: '1.00', businessDate: '2026-01-10'),
    ];
    final Map<String, Object?> body = statementJson(closing: '299.00', entries: entries);
    await _pumpStatement(tester, responder: _backend(statement: (_) => body), allowIsolate: true);

    expect(find.byKey(const ValueKey<String>('statement_entry_e-1')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('statement_entry_e-299')), findsNothing);
    expect(find.byType(BkdCard).evaluate().length, lessThan(50));

    final ScrollableState scrollable = tester.state<ScrollableState>(find.byType(Scrollable).first);
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pump();
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pump();

    expect(find.byKey(const ValueKey<String>('statement_entry_e-299')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('statement_entry_e-1')), findsNothing);
  });

  testWidgets('a failed read names the statement and offers a retry', (tester) async {
    await _pumpStatement(
      tester,
      responder: _backend(
        statement: (_) => statementJson(closing: '0.00', entries: <Map<String, Object?>>[]),
        statementStatus: 500,
      ),
    );

    expect(find.text('Could not load the statement'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
