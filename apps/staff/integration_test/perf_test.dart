import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/features/dashboard/presentation/dashboard_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/e2e_app.dart';
import 'support/e2e_environment.dart';

/// S9.3 — profile-mode measurements of the staff dashboard and two list
/// screens on the reference device.
///
/// Run with `flutter drive --profile` (not `flutter test`, which is debug only):
///
/// ```
/// adb reverse tcp:8081 tcp:8081
/// adb reverse tcp:8025 tcp:8025
/// cd apps/staff
/// flutter drive --profile -d <device> \
///   --driver=test_driver/integration_test.dart \
///   --target=integration_test/perf_test.dart \
///   --flavor dev --dart-define-from-file=../../config/dev-device.json \
///   --dart-define=E2E_APP_ENV=dev \
///   --dart-define=E2E_API_BASE_URL=http://127.0.0.1:8081
/// ```
///
/// Frame summaries are written to `build/integration_response_data.json` by
/// the driver; the same numbers are printed to the flutter log with the
/// `[S9.3]` tag. `[S9.3][MEM]` markers bracket the five-scroll memory walk so a
/// host script can sample `adb shell dumpsys meminfo` at each marker.
void main() {
  final IntegrationTestWidgetsFlutterBinding binding =
      IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  void logFrames(String key) {
    final Map<String, dynamic>? perf = binding.reportData?[key] as Map<String, dynamic>?;
    if (perf == null) return;
    final int frames = perf['frame_count'] as int? ?? 0;
    final int missedBuild = perf['missed_frame_build_budget_count'] as int? ?? 0;
    final int missedRaster = perf['missed_frame_rasterizer_budget_count'] as int? ?? 0;
    logStep(
      'S9.3',
      '$key frames=$frames missedBuild=$missedBuild missedRaster=$missedRaster '
          'avgBuildMs=${perf['average_frame_build_time_millis']} '
          'worstBuildMs=${perf['worst_frame_build_time_millis']} '
          'avgRasterMs=${perf['average_frame_rasterizer_time_millis']} '
          'worstRasterMs=${perf['worst_frame_rasterizer_time_millis']}',
    );
  }

  Finder rowsWithKeyPrefix(String prefix) => find.byWidgetPredicate(
    (Widget widget) =>
        widget.key is ValueKey<String> && (widget.key as ValueKey<String>).value.startsWith(prefix),
  );

  testWidgets('finance dashboard and accounts list', (WidgetTester tester) async {
    final E2EEnvironment env = E2EEnvironment.fromDefines();
    final E2EMailbox mailbox = E2EMailbox(baseUrl: env.mailboxUrl, token: env.mailboxToken);
    addTearDown(mailbox.close);

    final Stopwatch launch = Stopwatch()..start();
    await launchStaffE2EApp(tester, env, env.financeEmail, mailbox);
    final int shellMs = launch.elapsedMilliseconds;
    logStep('S9.3', 'finance shell ready at ${shellMs}ms after launch');

    final Stopwatch dashboard = Stopwatch()..start();
    await waitFor(
      tester,
      find.byType(DashboardCards),
      timeout: const Duration(seconds: 90),
      description: 'dashboard cards',
    );
    logStep(
      'S9.3',
      'dashboard cards visible at ${launch.elapsedMilliseconds}ms after launch '
          '(${dashboard.elapsedMilliseconds}ms after shell)',
    );

    await binding.watchPerformance(() async {
      for (int i = 0; i < 4; i++) {
        final Finder list = find.byType(ListView).first;
        await tester.fling(list, const Offset(0, -500), 2500);
        await tester.pump(const Duration(milliseconds: 200));
        await tester.fling(list, const Offset(0, 500), 2500);
        await tester.pump(const Duration(milliseconds: 200));
      }
      await tester.pump(const Duration(milliseconds: 300));
    }, reportKey: 'dashboard_scroll');
    logFrames('dashboard_scroll');

    final AppLocalizations l10n = l10nOf(tester);
    await openTab(tester, Icons.more_horiz);
    await waitFor(tester, find.text(l10n.staff_module_finance), description: 'finance tile');
    final Stopwatch openAccounts = Stopwatch()..start();
    await tapFinder(tester, find.text(l10n.staff_module_finance).last);
    await waitFor(
      tester,
      rowsWithKeyPrefix('finance_account_'),
      timeout: const Duration(seconds: 60),
      description: 'first finance account row',
    );
    logStep('S9.3', 'finance accounts list first row after ${openAccounts.elapsedMilliseconds}ms');

    await binding.watchPerformance(() async {
      for (int i = 0; i < 5; i++) {
        final Finder list = find.byType(ListView).first;
        await tester.fling(list, const Offset(0, -400), 2000);
        await tester.pump(const Duration(milliseconds: 200));
        await tester.fling(list, const Offset(0, 400), 2000);
        await tester.pump(const Duration(milliseconds: 200));
      }
      await tester.pump(const Duration(milliseconds: 300));
    }, reportKey: 'accounts_scroll');
    logFrames('accounts_scroll');
  }, timeout: const Timeout(Duration(minutes: 15)));

  testWidgets('sales customers list open and scroll', (WidgetTester tester) async {
    final E2EEnvironment env = E2EEnvironment.fromDefines();
    final E2EMailbox mailbox = E2EMailbox(baseUrl: env.mailboxUrl, token: env.mailboxToken);
    addTearDown(mailbox.close);

    await launchStaffE2EApp(tester, env, env.salesEmail, mailbox);

    final Finder salesTab = find.descendant(
      of: find.byType(NavigationBar),
      matching: find.byIcon(Icons.point_of_sale_outlined),
    );
    await waitFor(tester, salesTab, description: 'sales bottom destination');

    final Stopwatch coldOpen = Stopwatch()..start();
    await tester.tap(salesTab.last);
    await tester.pump(const Duration(milliseconds: 100));
    await waitFor(
      tester,
      find.byType(BkdListTile),
      timeout: const Duration(seconds: 60),
      description: 'first customer row (cold)',
    );
    logStep('S9.3', 'customers list first row (cold open) after ${coldOpen.elapsedMilliseconds}ms');

    // Return to Home, then reopen the cached list: the shell keeps the branch
    // alive, so this is the warm open to first rows budget.
    await openTab(tester, Icons.dashboard_outlined);
    await tester.pump(const Duration(milliseconds: 400));
    final Stopwatch warmOpen = Stopwatch()..start();
    await tester.tap(salesTab.last);
    await tester.pump(const Duration(milliseconds: 100));
    await waitFor(
      tester,
      find.byType(BkdListTile),
      timeout: const Duration(seconds: 30),
      description: 'first customer row (warm)',
    );
    logStep('S9.3', 'customers list first row (warm open) after ${warmOpen.elapsedMilliseconds}ms');

    logStep('MEM', 'before_scrolls');
    await binding.watchPerformance(() async {
      for (int i = 0; i < 5; i++) {
        final Finder list = find.byType(ListView).first;
        await tester.fling(list, const Offset(0, -900), 3000);
        await tester.pump(const Duration(milliseconds: 250));
        await tester.fling(list, const Offset(0, 900), 3000);
        await tester.pump(const Duration(milliseconds: 250));
      }
      await tester.pump(const Duration(milliseconds: 300));
    }, reportKey: 'customers_scroll');
    logStep('MEM', 'after_scrolls');
    logFrames('customers_scroll');
  }, timeout: const Timeout(Duration(minutes: 15)));
}
