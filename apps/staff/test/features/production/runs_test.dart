import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/features/production/domain/production_run.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/production_harness.dart';

void main() {
  group('run parsing', () {
    test('reads a run and its transition flags', () {
      final ProductionRun planned = ProductionRun.fromJson(runBody());

      expect(planned.runNo, 'RUN-0001');
      expect(planned.status, RunStatus.planned);
      expect(planned.canStart, isTrue);
      expect(planned.canComplete, isTrue);
      expect(planned.canCancel, isTrue);
      expect(planned.canResend, isFalse);
      expect(planned.canReverse, isFalse);
      expect(planned.outputs.single.goodQty, '10.000');
      expect(planned.materials.single.plannedQty, '25.000');
    });

    test('a failed completion offers resend, an applied one offers reverse', () {
      final ProductionRun failed = ProductionRun.fromJson(
        runBody(status: 'COMPLETED', inventoryStatus: 'FAILED'),
      );
      final ProductionRun applied = ProductionRun.fromJson(
        runBody(status: 'COMPLETED', inventoryStatus: 'APPLIED'),
      );

      expect(failed.canResend, isTrue);
      expect(failed.canReverse, isFalse);
      expect(applied.canResend, isFalse);
      expect(applied.canReverse, isTrue);
      expect(applied.canEdit, isFalse);
    });

    test('an output without a recipe reads null and is left out of actuals', () {
      final ProductionRun run = ProductionRun.fromJson(runBody(bomId: null));

      expect(run.outputs.single.bomId, isNull);
      // The gateway requires a recipe uuid and rejects null, so the actuals
      // must not carry an outputs array at all.
      final Map<String, Object?> body = RunActuals(
        outputs: null,
        materials: const <RunMaterialInput>[],
        expectedVersion: 1,
      ).toJson();
      expect(body.containsKey('outputs'), isFalse);
    });

    test('the completion body carries the version only when it has one', () {
      expect(const RunCompletion().toJson(), <String, Object?>{});
      expect(
        RunCompletion(businessDate: BusinessDate(2026, 12, 14), expectedVersion: 3).toJson(),
        <String, Object?>{'businessDate': '2026-12-14', 'expectedVersion': 3},
      );
    });

    test('the actuals carry the version the completion needs', () {
      final RunActuals actuals = RunActuals(
        outputs: const <RunOutputInput>[
          RunOutputInput(bomId: 'bom-1', goodQty: '9', rejectQty: '1'),
        ],
        materials: const <RunMaterialInput>[
          RunMaterialInput(materialItemId: 'item-1', actualQty: '24'),
        ],
        expectedVersion: 2,
      );

      final Map<String, Object?> json = actuals.toJson();
      expect(json['expectedVersion'], 2);
      expect((json['outputs']! as List<Object?>).single, <String, Object?>{
        'bomId': 'bom-1',
        'goodQty': '9',
        'rejectQty': '1',
      });
    });
  });

  group('run list', () {
    testWidgets('lists a run with its state', (tester) async {
      await pumpProduction(tester, location: '/production/runs');

      expect(find.textContaining('RUN-0001'), findsOneWidget);
      expect(find.text('Planned'), findsWidgets);
    });

    testWidgets('a state chip sends the state', (tester) async {
      final FakeRuns runs = FakeRuns();
      await pumpProduction(tester, location: '/production/runs', runs: runs);

      await tester.tap(find.widgetWithText(FilterChip, 'In progress'));
      await tester.pumpAndSettle();

      expect(runs.lastStatusFilter, 'IN_PROGRESS');

      await tester.tap(find.widgetWithText(FilterChip, 'Planned'));
      await tester.pumpAndSettle();

      expect(runs.lastStatusFilter, 'PLANNED');
      expect(
        tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Planned')).selected,
        isTrue,
      );
      expect(
        tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'In progress')).selected,
        isFalse,
      );
    });

    testWidgets('the plan action needs production:write', (tester) async {
      await pumpProduction(
        tester,
        location: '/production/runs',
        permissions: const <String>['production:read'],
      );

      expect(find.byKey(const Key('run_new')), findsNothing);
    });
  });

  group('plan a run', () {
    testWidgets('picks an active recipe and posts the plan once', (tester) async {
      final FakeRuns runs = FakeRuns();
      await pumpProduction(
        tester,
        location: '/production/runs/new',
        runs: runs,
        boms: FakeBoms(rows: <Map<String, Object?>>[bomBody(status: 'ACTIVE')]),
      );

      await tester.tap(find.byKey(const Key('run_bom_pick')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('production_bom_bom-1')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('run_goodQty')), '10');
      await tester.pump();
      await tester.tap(find.byKey(const Key('run_save')));
      await tester.pumpAndSettle();

      final RunPlan plan = runs.lastPlan!;
      expect(plan.outputs.single.bomId, 'bom-1');
      expect(plan.outputs.single.goodQty, '10');
      expect(plan.equipmentId, isNull);
      expect(runs.keys, hasLength(1));
    });

    testWidgets('the calendar starts on the local plan day and sends it', (tester) async {
      final FakeRuns runs = FakeRuns();
      final DateTime instant = DateTime.utc(2026, 12, 14, 22, 30);
      final DateTime local = instant.toLocal();
      final BusinessDate localDay = BusinessDate(local.year, local.month, local.day);
      await pumpProduction(
        tester,
        location: '/production/runs/new',
        runs: runs,
        clock: FixedClock(instant),
        boms: FakeBoms(rows: <Map<String, Object?>>[bomBody(status: 'ACTIVE')]),
      );

      await tester.tap(find.byKey(const Key('run_bom_pick')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('production_bom_bom-1')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('run_goodQty')), '10');
      await tester.pump();

      await tester.tap(find.byKey(const Key('run_plannedDate')));
      await tester.pumpAndSettle();
      final DatePickerDialog dialog = tester.widget(find.byType(DatePickerDialog));
      // A UTC midnight would read as the previous day west of UTC; the
      // calendar must open on the plan's own local day.
      final DateTime initial = dialog.initialDate!;
      expect(initial.isUtc, isFalse);
      expect(initial, DateTime(localDay.year, localDay.month, localDay.day));

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('run_save')));
      await tester.pumpAndSettle();

      expect(runs.lastPlan!.plannedDate, localDay);
    });

    testWidgets('a plan without a recipe never leaves the device', (tester) async {
      final FakeRuns runs = FakeRuns();
      await pumpProduction(tester, location: '/production/runs/new', runs: runs);

      await tester.enterText(find.byKey(const Key('run_goodQty')), '10');
      await tester.pump();
      await tester.tap(find.byKey(const Key('run_save')));
      await tester.pumpAndSettle();

      expect(runs.lastPlan, isNull);
    });
  });

  group('run detail', () {
    testWidgets('start sends one keyed request and the new state shows', (tester) async {
      final FakeRuns runs = FakeRuns();
      await pumpProduction(tester, location: '/production/runs/run-1', runs: runs);

      await tester.tap(find.byKey(const Key('run_start')));
      await tester.pumpAndSettle();

      expect(runs.lastStartedId, 'run-1');
      expect(runs.keys, hasLength(1));
      expect(find.text('The run started.'), findsOneWidget);
    });

    testWidgets('a 409 leaves the run planned and shows the failure', (tester) async {
      final FakeRuns runs = FakeRuns(
        startFailure: const BusinessFailure('run_wrong_state', message: 'wrong state'),
      );
      await pumpProduction(tester, location: '/production/runs/run-1', runs: runs);

      await tester.tap(find.byKey(const Key('run_start')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('run_start')), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('completion posts the actuals and then the completion', (tester) async {
      final FakeRuns runs = FakeRuns(rows: <Map<String, Object?>>[runBody(status: 'IN_PROGRESS')]);
      await pumpProduction(tester, location: '/production/runs/run-1', runs: runs);

      await tester.tap(find.byKey(const Key('run_complete')));
      await tester.pumpAndSettle();

      expect(find.text('Complete the run'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('run_actual_ro-1')), '9');
      await tester.enterText(find.byKey(const Key('run_material_rm-1')), '26');
      await tester.pump();
      await tester.tap(find.byKey(const Key('run_confirm_complete')));
      await tester.pumpAndSettle();

      expect(runs.lastActuals!.outputs!.single.goodQty, '9');
      expect(runs.lastActuals!.materials.single.actualQty, '26');
      expect(runs.lastActuals!.expectedVersion, 1);
      expect(runs.lastCompletion, isNotNull);
      expect(runs.keys, hasLength(2));
    });

    testWidgets('cancel requires a reason before the request', (tester) async {
      final FakeRuns runs = FakeRuns();
      await pumpProduction(tester, location: '/production/runs/run-1', runs: runs);

      await tester.tap(find.byKey(const Key('run_cancel')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'no material');
      await tester.pump();
      await tester.tap(find.text('Cancel run').last);
      await tester.pumpAndSettle();

      expect(runs.lastCancelledId, 'run-1');
      expect(runs.lastCancelReason, 'no material');
      expect(runs.keys, hasLength(1));
    });

    testWidgets('resend confirms once, then sends', (tester) async {
      final FakeRuns runs = FakeRuns(
        rows: <Map<String, Object?>>[runBody(status: 'COMPLETED', inventoryStatus: 'FAILED')],
      );
      await pumpProduction(tester, location: '/production/runs/run-1', runs: runs);

      await tester.tap(find.byKey(const Key('run_resend')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('run_resend_confirm')));
      await tester.pumpAndSettle();

      expect(runs.lastResentId, 'run-1');
      expect(runs.keys, hasLength(1));
    });

    testWidgets('reverse needs a reason and a second confirmation', (tester) async {
      final FakeRuns runs = FakeRuns(
        rows: <Map<String, Object?>>[runBody(status: 'COMPLETED', inventoryStatus: 'APPLIED')],
      );
      await pumpProduction(tester, location: '/production/runs/run-1', runs: runs);

      await tester.tap(find.byKey(const Key('run_reverse')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'wrong output');
      await tester.pump();
      await tester.tap(find.text('Continue').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('run_reverse_confirm')));
      await tester.pumpAndSettle();

      expect(runs.lastReversedId, 'run-1');
      expect(runs.lastReverseReason, 'wrong output');
      expect(runs.keys, hasLength(1));
    });

    testWidgets('completing a run without a recipe omits the outputs array', (tester) async {
      final FakeRuns runs = FakeRuns(
        rows: <Map<String, Object?>>[runBody(status: 'IN_PROGRESS', bomId: null)],
      );
      await pumpProduction(tester, location: '/production/runs/run-1', runs: runs);

      await tester.tap(find.byKey(const Key('run_complete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('run_confirm_complete')));
      await tester.pumpAndSettle();

      final Map<String, Object?> body = runs.lastActuals!.toJson();

      expect(runs.lastActuals!.outputs, isNull);
      expect(body.containsKey('outputs'), isFalse);
      expect(body['materials'], <Map<String, Object?>>[
        <String, Object?>{'materialItemId': 'item-1', 'actualQty': '25.000'},
      ]);
    });

    testWidgets('a completed run offers no start or complete', (tester) async {
      await pumpProduction(
        tester,
        location: '/production/runs/run-1',
        runs: FakeRuns(
          rows: <Map<String, Object?>>[runBody(status: 'COMPLETED', inventoryStatus: 'APPLIED')],
        ),
      );

      expect(find.byKey(const Key('run_start')), findsNothing);
      expect(find.byKey(const Key('run_complete')), findsNothing);
      expect(find.byKey(const Key('run_reverse')), findsOneWidget);
    });
  });
}
