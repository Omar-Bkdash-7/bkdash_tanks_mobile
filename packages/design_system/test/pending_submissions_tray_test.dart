import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  final l10n = l10nAr;

  BkdPendingSubmission submission({bool verified = false, String id = 'one'}) {
    return BkdPendingSubmission(
      id: id,
      idempotencyKey: '0123456789abcdef0123456789abcdef',
      title: 'Order INV-2026-000123',
      subtitle: 'Al Noor Trading',
      amountLabel: '1,250.00 SYP',
      createdAt: DateTime.utc(2026, 12, 9, 9, 30),
      verified: verified,
    );
  }

  testWidgets('discard is disabled until a status check verified the posting', (tester) async {
    BkdPendingSubmission? discarded;
    await pumpBkd(
      tester,
      BkdPendingSubmissionsTray(
        items: <BkdPendingSubmission>[submission()],
        onDiscard: (item) => discarded = item,
      ),
    );

    expect(find.text(l10n.document_pendingDiscardBlocked), findsOneWidget);
    final discard = find.widgetWithText(TextButton, l10n.document_pendingDiscard);
    expect(tester.widget<TextButton>(discard).onPressed, isNull);

    await tester.tap(discard);
    await tester.pump();
    expect(discarded, isNull);
  });

  testWidgets('a verified posting can be discarded', (tester) async {
    BkdPendingSubmission? discarded;
    await pumpBkd(
      tester,
      BkdPendingSubmissionsTray(
        items: <BkdPendingSubmission>[submission(verified: true)],
        onDiscard: (item) => discarded = item,
      ),
    );

    expect(find.text(l10n.document_pendingDiscardBlocked), findsNothing);
    await tester.tap(find.widgetWithText(TextButton, l10n.document_pendingDiscard));
    await tester.pump();

    expect(discarded?.id, 'one');
  });

  testWidgets('check and retry report the submission, and check shows a spinner', (tester) async {
    BkdPendingSubmission? checked;
    BkdPendingSubmission? retried;
    await pumpBkd(
      tester,
      BkdPendingSubmissionsTray(
        items: <BkdPendingSubmission>[submission()],
        checkingId: 'one',
        onCheck: (item) => checked = item,
        onRetry: (item) => retried = item,
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, l10n.document_pendingRetry));
    await tester.pump();

    expect(retried?.id, 'one');
    expect(checked, isNull);
  });

  testWidgets('an empty tray shows the calm empty state', (tester) async {
    await pumpBkd(tester, const BkdPendingSubmissionsTray(items: <BkdPendingSubmission>[]));

    expect(find.text(l10n.document_pendingEmpty), findsOneWidget);
    expect(find.text(l10n.document_pendingDiscard), findsNothing);
  });
}
