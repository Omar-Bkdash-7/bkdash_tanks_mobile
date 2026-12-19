import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/e2e_app.dart';
import 'support/e2e_environment.dart';

/// S9.4 — accountant report against staging: open the finance module and prove
/// all four report tabs render from the live gateway in the run's language.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('accountant opens and reads the four financial reports', (WidgetTester tester) async {
    final E2EEnvironment env = E2EEnvironment.fromDefines();
    final E2EMailbox mailbox = E2EMailbox(baseUrl: env.mailboxUrl, token: env.mailboxToken);
    addTearDown(mailbox.close);

    await launchStaffE2EApp(tester, env, env.financeEmail, mailbox);
    final AppLocalizations l10n = l10nOf(tester);
    expectLanguageDirection(tester, env);
    logStep('ACCOUNTANT', '${env.language.name} shell ready');

    await openMoreModule(tester, l10n.staff_module_finance);
    await waitForKey(tester, 'finance_reports_open', timeout: const Duration(seconds: 60));
    await tapKey(tester, 'finance_reports_open');
    await waitForKey(tester, 'finance_report_tab_profitLoss', timeout: const Duration(seconds: 60));
    await waitForKey(tester, 'finance_report_meta', timeout: const Duration(seconds: 90));

    await waitForKey(
      tester,
      'finance_report_profitLoss_totals',
      timeout: const Duration(seconds: 90),
    );

    await tapKey(tester, 'finance_report_tab_cashFlow');
    await waitForAnyKey(tester, const <String>[
      'finance_report_cashFlow_totals',
      'finance_report_cashFlow_empty',
    ], timeout: const Duration(seconds: 90));

    await tapKey(tester, 'finance_report_tab_expenses');
    await waitForAnyKey(tester, const <String>[
      'finance_report_expenses_totals',
      'finance_report_expenses_empty',
    ], timeout: const Duration(seconds: 90));

    await tapKey(tester, 'finance_report_tab_tankCost');
    await waitForAnyKey(tester, const <String>[
      'finance_report_tankCost_totals',
      'finance_report_tankCost_empty',
    ], timeout: const Duration(seconds: 90));
    logStep('ACCOUNTANT', 'all four reports rendered');
  }, timeout: const Timeout(Duration(minutes: 15)));
}
