import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/staff_harness.dart';

void main() {
  testWidgets('the offline hint shows the shell banner', (tester) async {
    final AppLocalizations en = await AppLocalizations.delegate.load(const Locale('en'));

    await pumpStaff(tester, session: staffSession(), offline: true);
    expect(find.byType(BkdOfflineBanner), findsOneWidget);
    expect(find.text(en.offline_banner), findsOneWidget);
  });

  testWidgets('the banner is hidden while online', (tester) async {
    final Session session = staffSession();
    await pumpStaff(tester, session: session);
    expect(find.byType(BkdOfflineBanner), findsNothing);
  });
}
