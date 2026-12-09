import 'dart:convert';

import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_staff/app/routes.dart';
import 'package:bkdash_staff/features/navigation/presentation/staff_shell.dart';
import 'package:bkdash_staff/features/pending/application/pending_submissions_controller.dart';
import 'package:bkdash_staff/features/pending/data/pending_submission_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/staff_harness.dart';

BkdPendingSubmission _pending({String id = 'one', bool verified = false}) {
  return BkdPendingSubmission(
    id: id,
    idempotencyKey: 'key-$id',
    title: 'Order INV-2026-000123',
    subtitle: 'Al Noor Trading',
    amountLabel: '1,250.00 SYP',
    createdAt: DateTime.utc(2026, 12, 9, 9, 30),
    verified: verified,
  );
}

void _go(WidgetTester tester, String location) {
  GoRouter.of(tester.element(find.byType(StaffShell))).go(location);
}

void main() {
  testWidgets('the More badge counts unresolved submissions only', (tester) async {
    await pumpStaff(
      tester,
      session: staffSession(),
      storedPending: <BkdPendingSubmission>[
        _pending(id: 'one'),
        _pending(id: 'two', verified: true),
      ],
    );

    final Finder bar = find.byType(NavigationBar);
    expect(find.descendant(of: bar, matching: find.text('1')), findsOneWidget);

    await tester.tap(find.descendant(of: bar, matching: find.text('More')));
    await tester.pumpAndSettle();

    expect(find.text('Pending submissions'), findsOneWidget);
    expect(find.text('Unresolved money postings'), findsOneWidget);
  });

  testWidgets('the tray lists the persisted postings and blocks discard until verified', (
    tester,
  ) async {
    await pumpStaff(
      tester,
      session: staffSession(),
      storedPending: <BkdPendingSubmission>[_pending()],
    );

    _go(tester, AppRoutes.pendingSubmissions);
    await tester.pumpAndSettle();

    expect(find.text('Order INV-2026-000123'), findsOneWidget);
    expect(find.text('1,250.00 SYP'), findsOneWidget);
    expect(find.text('Check the status before discarding.'), findsOneWidget);

    final Finder discard = find.widgetWithText(TextButton, 'Discard');
    expect(tester.widget<TextButton>(discard).onPressed, isNull);
  });

  testWidgets('a successful check enables discard and removes the record', (tester) async {
    var checks = 0;
    await pumpStaff(
      tester,
      session: staffSession(),
      storedPending: <BkdPendingSubmission>[_pending()],
      overrides: <Override>[
        pendingStatusCheckProvider.overrideWithValue((submission) async {
          checks++;
          expect(submission.id, 'one');
          return true;
        }),
      ],
    );

    _go(tester, AppRoutes.pendingSubmissions);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Check status'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    expect(checks, 1);
    expect(find.text('Check the status before discarding.'), findsNothing);

    await tester.tap(find.widgetWithText(TextButton, 'Discard'));
    await tester.pumpAndSettle();

    expect(find.text('Order INV-2026-000123'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(SharedPreferencesPendingSubmissionStore.key);
    expect(raw, isNotNull);
    expect(jsonDecode(raw!), isEmpty);
  });

  testWidgets('the document kit composes the document and the paged list', (tester) async {
    await pumpStaff(tester, session: staffSession());

    _go(tester, AppRoutes.documentKit);
    await tester.pump();
    // The saga banner owns an indeterminate spinner, so `pumpAndSettle` would
    // never return; the tab transition needs a fixed pump instead.
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Document kit'), findsWidgets);
    expect(find.text('INV-2026-000123'), findsOneWidget);
    expect(find.text('Confirm document'), findsOneWidget);
    expect(find.text('Show version conflict'), findsOneWidget);

    await tester.tap(find.text('Lists'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Recent documents'), findsOneWidget);
    expect(find.text('INV-2026-000121'), findsOneWidget);
    expect(find.text('INV-2026-000118'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '000120');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();

    expect(find.text('INV-2026-000120'), findsOneWidget);
    expect(find.text('INV-2026-000121'), findsNothing);
  });

  testWidgets('a timed-out confirm stores its key, and the retry clears the tray', (tester) async {
    await pumpStaff(tester, session: staffSession());

    _go(tester, AppRoutes.documentKit);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Confirm document'));
    await tester.pump();
    await tester.pump();

    expect(
      find.text('The server did not answer. The key is kept, so Retry is safe.'),
      findsOneWidget,
    );
    final prefs = await SharedPreferences.getInstance();
    final stored =
        jsonDecode(prefs.getString(SharedPreferencesPendingSubmissionStore.key)!) as List<Object?>;
    expect(stored, hasLength(1));
    expect((stored.single! as Map<String, Object?>)['idempotencyKey'], isNotEmpty);

    // Let the snackbar expire; the failed intent is still waiting for its retry.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Confirm document'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Confirmed'), findsOneWidget);
    final after = prefs.getString(SharedPreferencesPendingSubmissionStore.key);
    expect(after, isNotNull);
    expect(jsonDecode(after!), isEmpty);
  });
}
