import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/users_controller.dart';
import '../domain/admin_rules.dart';
import '../domain/staff_user.dart';
import 'admin_labels.dart';
import 'permissions_editor.dart';

/// The permission editor of one STAFF account (S9.1).
///
/// The screen opens from the users list, which hands it the row; the save is a
/// FULL replacement of the account's permission list, so the list sent is
/// exactly the checked set. An administrator can never edit their own account:
/// the screen and the write layer both refuse it.
class UserPermissionsScreen extends ConsumerStatefulWidget {
  const UserPermissionsScreen({super.key, required this.userId, this.user});

  final String userId;
  final AdminUser? user;

  @override
  ConsumerState<UserPermissionsScreen> createState() => _UserPermissionsScreenState();
}

class _UserPermissionsScreenState extends ConsumerState<UserPermissionsScreen> {
  late Set<Permission> _selected = <Permission>{...?widget.user?.permissions};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final String? currentUserId = ref.watch(adminCurrentUserIdProvider);
    final bool canManage = permissions?.can(Permission.usersManage) ?? false;
    final AdminUser? user = widget.user;

    final Widget body;
    if (!canManage) {
      body = SingleChildScrollView(
        padding: const EdgeInsets.all(BkdSpacing.md),
        child: BkdForbiddenState(message: l10n.common_forbidden),
      );
    } else if (user == null || user.id != widget.userId) {
      body = BkdEmptyState(
        key: const Key('admin_user_missing'),
        title: l10n.admin_title,
        message: l10n.admin_noPermissionEdit,
        icon: Icons.group_outlined,
      );
    } else if (user.id == currentUserId) {
      body = BkdEmptyState(
        key: const Key('admin_self_protected'),
        title: user.fullName,
        message: l10n.admin_selfProtected,
        icon: Icons.lock_outline,
      );
    } else if (user.role != AdminUserRole.staff) {
      body = BkdEmptyState(
        key: const Key('admin_admin_catalogue'),
        title: user.fullName,
        message: l10n.admin_permissionsAdminNote,
        icon: Icons.admin_panel_settings_outlined,
      );
    } else {
      body = ListView(
        padding: const EdgeInsets.all(BkdSpacing.md),
        children: <Widget>[
          BkdCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(user.fullName, style: theme.textTheme.titleSmall),
                const SizedBox(height: BkdSpacing.xxs),
                Text(
                  user.email,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: BkdSpacing.md),
          BkdCard(
            child: AdminPermissionsEditor(
              selected: _selected,
              onChanged: (next) => setState(() => _selected = next),
            ),
          ),
          const SizedBox(height: BkdSpacing.lg),
          BkdIdempotentButton(
            key: const Key('admin_permissions_save'),
            label: l10n.admin_save,
            icon: Icons.check,
            expand: true,
            onSubmit: _save,
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.admin_editPermissions)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: body),
        ),
      ),
    );
  }

  Future<void> _save(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    final AdminUser? user = widget.user;
    if (user == null) throw const SelfProtectionFailure();
    try {
      await ref
          .read(adminWritesProvider)
          .setPermissions(user, _selected, idempotencyKey: idempotencyKey);
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.admin_permissionsSaved);
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.admin);
      }
    } on Object catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, adminFailureMessage(l10n, failure));
      rethrow;
    }
  }
}
