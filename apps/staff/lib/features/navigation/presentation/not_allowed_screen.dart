import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../domain/staff_module.dart';
import 'module_labels.dart';

/// The state a route guard shows instead of a screen the account cannot use.
///
/// Its retry is the 403 path of design/02: re-read `/auth/me`, then continue to
/// the intended module when the permission arrived. The server still answers
/// 403 for the action itself; this screen only decides what is visible.
class NotAllowedScreen extends ConsumerStatefulWidget {
  const NotAllowedScreen({super.key});

  @override
  ConsumerState<NotAllowedScreen> createState() => _NotAllowedScreenState();
}

class _NotAllowedScreenState extends ConsumerState<NotAllowedScreen> {
  bool _checking = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final String from =
        AppRoutes.intendedTarget(GoRouterState.of(context).uri.queryParameters['from']) ??
        AppRoutes.home;
    final StaffModule? module = moduleForRoute(from);
    final String moduleLabel = module == null
        ? l10n.staff_module_home
        : staffModuleLabel(l10n, module.id);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.staff_not_allowed_title)),
      body: SafeArea(
        child: BkdErrorState(
          title: l10n.staff_not_allowed_title,
          message: l10n.staff_not_allowed_body(moduleLabel),
          onRetry: _checking ? null : () => _checkAgain(from),
        ),
      ),
    );
  }

  Future<void> _checkAgain(String from) async {
    setState(() => _checking = true);
    final bool refreshed = await ref.read(permissionsProvider.notifier).refresh();
    if (!mounted) return;
    setState(() => _checking = false);

    // `refresh()` updates the session controller synchronously, while
    // `permissionsProvider` follows the session *stream* one microtask later.
    // Reading the controller keeps a just-granted permission from being judged
    // by the claims of the previous frame.
    final Session? session = ref.read(authModuleProvider).controller.session;
    final Permissions? permissions = session == null ? null : Permissions.of(session);
    final Set<Permission>? required = requiredPermissionsFor(from);
    final bool allowed = required == null || (permissions?.canAny(required) ?? false);
    if (allowed) {
      context.go(from);
      return;
    }

    // A successful `/auth/me` that still lacks the permission is final; a
    // failed one may be a network blip, so both keep the user here with the
    // server's own sentence rather than a fabricated reason.
    final AppLocalizations l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(refreshed ? l10n.common_forbidden : l10n.error_network)));
  }
}
