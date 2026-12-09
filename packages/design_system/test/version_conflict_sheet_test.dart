import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  testWidgets('the conflict sheet returns reload-and-reapply with the edit lists', (tester) async {
    BkdConflictChoice? choice;
    await pumpBkd(
      tester,
      Builder(
        builder: (context) => BkdButton(
          label: 'Open',
          onPressed: () async {
            choice = await showBkdVersionConflictSheet(
              context: context,
              conflict: const BkdVersionConflict(
                serverVersion: 5,
                localVersion: 4,
                changedBy: 'Sara',
                changedAtLabel: '09/12/2026 09:30',
                reapplicableEdits: <String>['Delivery fee'],
                droppedEdits: <String>['Line 2 — the item was removed'],
              ),
            );
          },
        ),
      ),
      locale: en,
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('The document changed'), findsOneWidget);
    expect(find.text('Changed by'), findsOneWidget);
    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('4 → 5'), findsOneWidget);
    expect(find.text('Edits that can be re-applied'), findsOneWidget);
    expect(find.text('Delivery fee'), findsOneWidget);
    expect(find.text('Edits that no longer apply'), findsOneWidget);

    await tester.tap(find.text('Reload and keep my edits'));
    await tester.pumpAndSettle();

    expect(choice, BkdConflictChoice.reloadAndReapply);
  });

  testWidgets('without re-appliable edits the sheet only offers a reload', (tester) async {
    BkdConflictChoice? choice;
    await pumpBkd(
      tester,
      Builder(
        builder: (context) => BkdButton(
          label: 'Open',
          onPressed: () async {
            choice = await showBkdVersionConflictSheet(
              context: context,
              conflict: const BkdVersionConflict(changedBy: 'Omar'),
            );
          },
        ),
      ),
      locale: en,
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Reload and keep my edits'), findsNothing);
    await tester.tap(find.text('Reload'));
    await tester.pumpAndSettle();

    expect(choice, BkdConflictChoice.reload);
  });

  testWidgets('dismissing keeps the local edits and returns null', (tester) async {
    BkdConflictChoice? choice = BkdConflictChoice.reload;
    await pumpBkd(
      tester,
      Builder(
        builder: (context) => BkdButton(
          label: 'Open',
          onPressed: () async {
            choice = await showBkdVersionConflictSheet(
              context: context,
              conflict: const BkdVersionConflict(),
            );
          },
        ),
      ),
      locale: en,
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();

    expect(choice, isNull);
  });
}
