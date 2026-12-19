import 'package:bkdash_api_client/bkdash_api_client.dart' show Idempotency;
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/app/providers.dart';
import 'package:bkdash_staff/features/hr/application/attendance_controller.dart';
import 'package:bkdash_staff/features/hr/application/payroll_controller.dart';
import 'package:bkdash_staff/features/hr/application/workers_controller.dart';
import 'package:bkdash_staff/features/hr/data/payroll_repository.dart';
import 'package:bkdash_staff/features/hr/data/workers_repository.dart';
import 'package:bkdash_staff/features/hr/domain/payroll.dart';
import 'package:bkdash_staff/features/hr/domain/worker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/e2e_app.dart';
import 'support/e2e_environment.dart';

/// S9.4 — HR roll-call and payroll against staging: mark a worker present for
/// today, then calculate, approve and pay one item of a fresh payroll period.
///
/// The worker is monthly-paid so the item has a positive salary even though the
/// unique non-overlapping period is in the past; the roll-call proves today's
/// attendance UI and server record separately.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('HR clerk records attendance and pays a payroll item', (WidgetTester tester) async {
    final E2EEnvironment env = E2EEnvironment.fromDefines();
    final E2EMailbox mailbox = E2EMailbox(baseUrl: env.mailboxUrl, token: env.mailboxToken);
    addTearDown(mailbox.close);

    final ProviderContainer container = await launchStaffE2EApp(tester, env, env.hrEmail, mailbox);
    final AppLocalizations l10n = l10nOf(tester);
    expectLanguageDirection(tester, env);
    logStep('HR', '${env.language.name} shell ready');

    final String base =
        (await container.read(authStackProvider).http.api.config.configControllerGet())
            .baseCurrency;
    final WorkersSource workers = container.read(workersRepositoryProvider);
    final PayrollSource payroll = container.read(payrollRepositoryProvider);

    // Fresh monthly worker with a base-currency salary from 2020.
    final Worker worker = await workers.create(
      WorkerWrite(
        code: 'W${env.suffix}',
        fullName: 'E2E worker ${env.suffix}',
        jobTitle: 'E2E',
        payType: PayType.monthly,
        payCurrency: base,
      ),
      idempotencyKey: Idempotency.newKey(),
    );
    await workers.addRate(
      worker.workerId,
      WorkerRateWrite(rate: '1000', currency: base, effectiveFrom: BusinessDate(2020, 1, 1)),
      idempotencyKey: Idempotency.newKey(),
    );
    final String workerId = worker.workerId;

    // A payroll period on an unused day, so repeated nightly runs never collide.
    final List<PayrollPeriod> existing = await _allPeriods(payroll);
    BusinessDate day = BusinessDate(2020, 1, 1);
    bool overlaps(BusinessDate date) => existing.any(
      (PayrollPeriod period) =>
          period.status != PayrollStatus.cancelled &&
          date.iso8601.compareTo(period.startDate.iso8601) >= 0 &&
          date.iso8601.compareTo(period.endDate.iso8601) <= 0,
    );
    while (overlaps(day)) {
      day = day.addDays(1);
    }
    final PayrollPeriod period = await payroll.create(
      PayrollCreateWrite(name: 'E2E payroll ${env.suffix}', startDate: day, endDate: day),
      idempotencyKey: Idempotency.newKey(),
    );
    final String periodId = period.periodId;

    // Roll-call for today.
    await openMoreModule(tester, l10n.staff_module_hr);
    await waitForKey(tester, 'hr_attendance_button', timeout: const Duration(seconds: 60));
    await tapKey(tester, 'hr_attendance_button');
    await waitForKey(tester, 'attendance_submit', timeout: const Duration(seconds: 90));
    final String presentKey = 'attendance_${workerId}_PRESENT';
    await scrollToKey(tester, presentKey);
    await tapKey(tester, presentKey);
    await tapKey(tester, 'attendance_submit');
    await waitForKey(tester, 'attendance_confirm');
    await tapKey(tester, 'attendance_confirm');
    await waitUntil(
      tester,
      () => container.read(attendanceControllerProvider).recordedFor(workerId) != null,
      timeout: const Duration(seconds: 90),
      description: 'the recorded attendance mark',
    );
    await scrollToKey(tester, 'attendance_recorded_$workerId');
    logStep('HR', 'roll-call recorded');

    // Payroll period lifecycle.
    await openTab(tester, Icons.more_horiz);
    await waitFor(tester, find.text(l10n.staff_module_hr), description: 'the More screen');
    await tapFinder(tester, find.text(l10n.staff_module_hr).last);
    await waitForKey(tester, 'hr_payroll_button', timeout: const Duration(seconds: 60));
    await tapKey(tester, 'hr_payroll_button');
    await waitForKey(tester, 'payroll_new', timeout: const Duration(seconds: 60));
    await scrollToKey(tester, 'payroll_row_$periodId');
    await tapKey(tester, 'payroll_row_$periodId');
    await waitForKey(tester, 'payroll_calculate', timeout: const Duration(seconds: 60));
    await tapKey(tester, 'payroll_calculate');
    await waitForKey(tester, 'payroll_calculate_confirm', timeout: const Duration(seconds: 60));
    if (find.byKey(const Key('payroll_no_fx')).evaluate().isEmpty) {
      final Finder fxFields = find.byWidgetPredicate(
        (Widget widget) =>
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith('payroll_fx_'),
      );
      final int count = fxFields.evaluate().length;
      for (int i = 0; i < count; i++) {
        await tester.enterText(fxFields.at(i), '1');
        await tester.pump(const Duration(milliseconds: 100));
      }
    }
    await tapKey(tester, 'payroll_calculate_confirm');
    await waitUntil(
      tester,
      () async => (await payroll.get(periodId)).period.status == PayrollStatus.calculated,
      timeout: const Duration(seconds: 90),
      description: 'the calculated payroll period',
    );
    await waitForKey(tester, 'payroll_approve', timeout: const Duration(seconds: 60));
    await tapKey(tester, 'payroll_approve');
    await waitForKey(tester, 'payroll_approve_confirm');
    await tapKey(tester, 'payroll_approve_confirm');
    await waitUntil(
      tester,
      () async => (await payroll.get(periodId)).period.status == PayrollStatus.approved,
      timeout: const Duration(seconds: 90),
      description: 'the approved payroll period',
    );

    final PayrollPeriodDetail detail = await payroll.get(periodId);
    PayrollItem? item;
    for (final PayrollItem row in detail.items) {
      if (row.workerId == workerId) item = row;
    }
    if (item == null) {
      throw StateError('the payroll period has no item for the new worker');
    }
    final String itemId = item.itemId;
    await scrollToKey(tester, 'payroll_pay_$itemId');
    await tapKey(tester, 'payroll_pay_$itemId');
    await waitForKey(tester, 'payroll_pay_submit', timeout: const Duration(seconds: 60));
    await tapKey(tester, 'payroll_pay_submit');
    await waitForKey(tester, 'payroll_pay_confirm');
    await tapKey(tester, 'payroll_pay_confirm');
    await waitUntil(
      tester,
      () async {
        final PayrollPeriodDetail current = await payroll.get(periodId);
        return current.items.any(
          (PayrollItem row) => row.itemId == itemId && row.status == PayrollItemStatus.paid,
        );
      },
      timeout: const Duration(seconds: 90),
      description: 'the paid payroll item',
    );
    await scrollToKey(tester, 'payroll_receipt_$itemId');
    logStep('HR', 'payroll item paid');
  }, timeout: const Timeout(Duration(minutes: 15)));
}

Future<List<PayrollPeriod>> _allPeriods(PayrollSource source) async {
  final List<PayrollPeriod> all = <PayrollPeriod>[];
  int offset = 0;
  while (true) {
    final PayrollPeriodPage page = await source.list(limit: 100, offset: offset);
    all.addAll(page.periods);
    offset += page.periods.length;
    if (page.periods.isEmpty || offset >= page.total) break;
  }
  return all;
}
