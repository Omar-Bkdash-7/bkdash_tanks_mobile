import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/bootstrap.dart';
import '../../../app/diagnostics.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../legal/presentation/legal_links_row.dart';
import '../../support/presentation/support_contact_actions.dart';
import '../application/account_controller.dart';
import '../application/session_cleanup.dart';
import '../domain/account_profile.dart';
import '../domain/account_state.dart';
import 'sign_out_dialog.dart';

/// The account branch: who is signed in, settings, support and the way out.
///
/// The identifiers come from `/me` and are read-only; C5 owns profile changes.
/// The support and legal actions appear only when the deployment publishes
/// them, so a gateway older than those config blocks shows neither.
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

  void _openDiagnostics() {
    final AppConfig config = ref.read(effectiveAppConfigProvider);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BkdDiagnosticsScreen(
          report: diagnosticsReport(
            config,
            systemConfig: ref.read(systemConfigProvider).value,
            generatedAt: ref.read(clockProvider).now(),
            correlationIds: ref.read(correlationHistoryProvider).codes,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final AccountState? account = ref.watch(accountProfileProvider).value;
    final AccountProfile? profile = account is AccountLoaded ? account.profile : null;
    final CustomerDetails? customer = profile?.customer;
    final SystemConfig? systemConfig = ref.watch(systemConfigProvider).value;
    final LegalLinks? legal = systemConfig?.legal;
    final SupportContact? support = systemConfig?.support;

    final SessionState session = ref.watch(sessionStateProvider);
    final Session? current = switch (session) {
      SessionSignedIn(:final session) => session,
      SessionExpired(:final session) => session,
      SessionUnknown() || SessionSignedOut() => null,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.nav_account)),
      body: ListView(
        padding: const EdgeInsets.all(BkdSpacing.md),
        children: <Widget>[
          _ProfileCard(customer: customer, userId: current?.userId, role: current?.role.wireName),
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
            onPressed: _openDiagnostics,
          ),
          if (support != null || legal != null) ...<Widget>[
            const SizedBox(height: BkdSpacing.md),
            _HelpCard(links: legal, support: support),
          ],
          const SizedBox(height: BkdSpacing.sm),
          // Store reviewers and customers both look for deletion here: it is
          // deliberately a visible Account action, not a hidden diagnostics
          // option. The screen explains and re-authenticates before the call.
          BkdButton(
            key: const Key('account_delete'),
            label: l10n.account_delete,
            icon: Icons.delete_forever_outlined,
            variant: BkdButtonVariant.secondary,
            expand: true,
            onPressed: _signingOut ? null : () => context.push(AppRoutes.deleteAccount),
          ),
          const SizedBox(height: BkdSpacing.sm),
          BkdButton(
            key: const Key('account_sign_out'),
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

/// The read-only identifiers: the customer's own record first, the token's
/// account id and role underneath for a support call.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.customer, required this.userId, required this.role});

  final CustomerDetails? customer;
  final String? userId;
  final String? role;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final CustomerDetails? details = customer;
    final bool hasAccount = userId != null || role != null;

    return BkdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (details != null) ...<Widget>[
            Text(details.name, style: theme.textTheme.titleMedium),
            const SizedBox(height: BkdSpacing.xs),
            BkdKeyValueRow(
              label: l10n.account_customer_code,
              // The code, phone and e-mail are Latin-script identifiers; the
              // isolation keeps them readable in an Arabic paragraph.
              value: isolateLtr(details.code),
            ),
            if (details.contactName != null)
              BkdKeyValueRow(label: l10n.account_contact_name, value: details.contactName!),
            if (details.phone != null)
              BkdKeyValueRow(label: l10n.account_phone, value: isolateLtr(details.phone!)),
            if (details.email != null)
              BkdKeyValueRow(label: l10n.account_email, value: isolateLtr(details.email!)),
            if (details.address != null)
              BkdKeyValueRow(label: l10n.account_address, value: details.address!),
            if (details.city != null)
              BkdKeyValueRow(label: l10n.account_city, value: details.city!),
          ],
          if (details != null && hasAccount) const Divider(height: BkdSpacing.lg),
          if (userId != null) BkdKeyValueRow(label: l10n.account_user_id, value: userId!),
          if (role != null) BkdKeyValueRow(label: l10n.account_role, value: role!),
        ],
      ),
    );
  }
}

/// The factory's own contact channels and legal pages, as `/v1/config` sends
/// them. The card is absent when the deployment publishes neither.
class _HelpCard extends StatelessWidget {
  const _HelpCard({required this.links, required this.support});

  final LegalLinks? links;
  final SupportContact? support;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return BkdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.account_help, style: theme.textTheme.titleMedium),
          const SizedBox(height: BkdSpacing.xs),
          if (support != null) SupportContactActions(alignment: WrapAlignment.start),
          if (links != null) LegalLinksRow(links: links, alignment: WrapAlignment.start),
        ],
      ),
    );
  }
}
