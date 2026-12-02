import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  group('BkdDocumentStatus', () {
    test('every status has the intended tone', () {
      const expected = {
        BkdDocumentStatus.draft: BkdTone.neutral,
        BkdDocumentStatus.pending: BkdTone.warning,
        BkdDocumentStatus.processing: BkdTone.processing,
        BkdDocumentStatus.approved: BkdTone.success,
        BkdDocumentStatus.completed: BkdTone.success,
        BkdDocumentStatus.cancelled: BkdTone.danger,
        BkdDocumentStatus.rejected: BkdTone.danger,
        BkdDocumentStatus.voided: BkdTone.neutral,
      };

      expect(BkdDocumentStatus.values, hasLength(expected.length));
      for (final entry in expected.entries) {
        expect(entry.key.tone, entry.value, reason: entry.key.name);
        expect(entry.key.icon, isNotNull, reason: entry.key.name);
      }
    });
  });

  group('BkdStatusChip', () {
    testWidgets('renders colour, icon and text together', (tester) async {
      await pumpBkd(
        tester,
        const BkdStatusChip(label: 'Pending', tone: BkdTone.warning, icon: Icons.schedule),
      );

      expect(find.text('Pending'), findsOneWidget);
      expect(find.byIcon(Icons.schedule), findsOneWidget);

      final scheme = Theme.of(tester.element(find.text('Pending'))).colorScheme;
      final colors = BkdColors.of(tester.element(find.text('Pending')));
      final text = tester.widget<Text>(find.text('Pending'));
      expect(text.style!.color, colors.tone(BkdTone.warning, scheme).foreground);
    });

    testWidgets('the status factory picks the mapped tone and icon', (tester) async {
      await pumpBkd(tester, BkdStatusChip.forStatus(BkdDocumentStatus.rejected, label: 'Rejected'));

      expect(find.text('Rejected'), findsOneWidget);
      expect(find.byIcon(BkdDocumentStatus.rejected.icon), findsOneWidget);
    });

    testWidgets('a plain chip uses the neutral dot', (tester) async {
      await pumpBkd(tester, const BkdStatusChip(label: 'Draft', tone: BkdTone.neutral));
      expect(find.byIcon(Icons.circle), findsOneWidget);
    });
  });

  group('BkdDocumentTimeline', () {
    testWidgets('shows done, current and pending steps with their notes', (tester) async {
      await pumpBkd(
        tester,
        const BkdDocumentTimeline(
          steps: [
            BkdTimelineStep(
              label: 'Created',
              timestamp: '01/12/2026 09:10',
              state: BkdTimelineStepState.done,
            ),
            BkdTimelineStep(
              label: 'Confirmed',
              timestamp: '01/12/2026 09:14',
              state: BkdTimelineStepState.done,
            ),
            BkdTimelineStep(
              label: 'Processing',
              note: 'Waiting for the warehouse',
              state: BkdTimelineStepState.current,
            ),
            BkdTimelineStep(label: 'Completed'),
          ],
        ),
      );

      expect(find.text('Created'), findsOneWidget);
      expect(find.text('01/12/2026 09:10'), findsOneWidget);
      expect(find.text('Waiting for the warehouse'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);

      expect(find.byIcon(Icons.check), findsNWidgets(2));
      expect(find.byIcon(Icons.circle), findsOneWidget);
      expect(find.byIcon(Icons.circle_outlined), findsOneWidget);
    });

    testWidgets('the last step has no connector', (tester) async {
      await pumpBkd(
        tester,
        const BkdDocumentTimeline(
          steps: [BkdTimelineStep(label: 'Only', state: BkdTimelineStepState.done)],
        ),
      );

      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.byIcon(Icons.circle), findsNothing);
    });
  });
}
