import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/diagnostics.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../application/session_cleanup.dart';
import 'sign_out_dialog.dart';

/// The account branch: who is signed in, diagnostics and the way out.
///
/// Profile editing, language and session management arrive with C5; this is
/// the minimum the scaffold needs to prove the session reached a screen.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  bool _signingOut = false;

  Future<void> _signOut() async {
    if (!await confirmSignOut(context)) return;
    if (!mounted) return;

    setState(() => _signingOut = true);
    // The router leaves this screen when the session state changes, so there is
    // no "done" state to show; the finally clause only protects a widget that
    // failed before the session changed.
    try {
      await ref.read(sessionSignOutProvider).run();
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final config = ref.watch(effectiveAppConfigProvider);
    final state = ref.watch(sessionStateProvider);
    final current = switch (state) {
      SessionSignedIn(:final session) => session,
      SessionExpired(:final session) => session,
      SessionUnknown() || SessionSignedOut() => null,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.nav_account)),
      body: ListView(
        padding: const EdgeInsets.all(BkdSpacing.md),
        children: <Widget>[
          if (current != null)
            BkdCard(
              child: Column(
                children: <Widget>[
                  BkdKeyValueRow(label: l10n.account_user_id, value: current.userId),
                  BkdKeyValueRow(label: l10n.account_role, value: current.role.wireName),
                ],
              ),
            ),
          const SizedBox(height: BkdSpacing.md),
          BkdButton(
            key: const Key('account_settings'),
            label: l10n.account_settings,
            icon: Icons.tune,
            variant: BkdButtonVariant.secondary,
            expand: true,
            onPressed: () => context.push(AppRoutes.settings),
          ),
          const SizedBox(height: BkdSpacing.sm),
          BkdButton(
            label: l10n.account_diagnostics,
            icon: Icons.bug_report_outlined,
            variant: BkdButtonVariant.secondary,
            expand: true,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => BkdDiagnosticsScreen(
                  report: diagnosticsReport(config, generatedAt: ref.read(clockProvider).now()),
                ),
              ),
            ),
          ),
          const SizedBox(height: BkdSpacing.sm),
          BkdButton(
            label: l10n.account_sign_out,
            icon: Icons.logout,
            variant: BkdButtonVariant.destructive,
            expand: true,
            loading: _signingOut,
            onPressed: _signingOut ? null : _signOut,
          ),
        ],
      ),
    );
  }
}
