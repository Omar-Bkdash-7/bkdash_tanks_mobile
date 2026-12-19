import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../inventory/application/paged_list.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/users_controller.dart';
import '../domain/admin_rules.dart';
import '../domain/staff_user.dart';
import 'admin_labels.dart';

/// The user administration list of S9.1 (`users:manage`, or ADMIN).
///
/// Rows carry the role and status chips, the last login when the server sends
/// one, and the actions the claims and the self-protection rules allow: a user
/// cannot suspend their own account or change their own permissions.
class UsersScreen extends ConsumerWidget {
  const UsersScreen({super.key});

  Set<String> _selectedFilters(AdminUsersQuery query) => <String>{
    if (query.status != null) 'status:${query.status!.wireName}',
    if (query.role != null) 'role:${query.role!.wireName}',
  };

  List<BkdFilterOption> _filters(AppLocalizations l10n) => <BkdFilterOption>[
    for (final status in UserStatus.values)
      BkdFilterOption(id: 'status:${status.wireName}', label: userStatusLabel(l10n, status)),
    for (final role in AdminUserRole.values)
      BkdFilterOption(id: 'role:${role.wireName}', label: adminRoleLabel(l10n, role)),
  ];

  void _applyFilters(AdminUsersController controller, Set<String> selected) {
    UserStatus? status;
    AdminUserRole? role;
    for (final id in selected) {
      if (id.startsWith('status:')) {
        status = UserStatus.values.where((value) => id == 'status:${value.wireName}').firstOrNull;
      } else if (id.startsWith('role:')) {
        role = AdminUserRole.values.where((value) => id == 'role:${value.wireName}').firstOrNull;
      }
    }
    controller.setFilters(status: status, role: role);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final PagedState<AdminUser, AdminUsersQuery> state = ref.watch(adminUsersControllerProvider);
    final AdminUsersController controller = ref.read(adminUsersControllerProvider.notifier);
    final bool canManage = permissions?.can(Permission.usersManage) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.admin_title)),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              key: const Key('admin_new_user'),
              onPressed: () => context.push(AppRoutes.adminNew),
              icon: const Icon(Icons.person_add_alt_outlined),
              label: Text(l10n.admin_newUser),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BkdPagedList<AdminUser>(
              items: state.items,
              hasMore: state.hasMore,
              loadingMore: state.loadingMore,
              loadingFirstPage: state.loadingFirstPage,
              forbidden: state.forbidden || permissions == null || !canManage,
              errorMessage: state.errorMessage,
              errorSupportCode: state.failure?.correlationId,
              footerError: state.footerErrorMessage,
              filters: _filters(l10n),
              selectedFilters: _selectedFilters(state.query),
              onFiltersChanged: (selected) => _applyFilters(controller, selected),
              onRefresh: controller.refresh,
              onLoadMore: controller.loadMore,
              onRetryLoadMore: controller.loadMore,
              onRetryError: controller.refresh,
              empty: BkdEmptyState(
                title: l10n.admin_emptyTitle,
                message: l10n.admin_emptyBody,
                icon: Icons.group_outlined,
              ),
              itemBuilder: (context, user) => _UserRow(user: user, canManage: canManage),
            ),
          ),
        ),
      ),
    );
  }
}

final class _Cancelled implements Exception {
  const _Cancelled();
}

final class _UserRow extends ConsumerStatefulWidget {
  const _UserRow({required this.user, required this.canManage});

  final AdminUser user;
  final bool canManage;

  @override
  ConsumerState<_UserRow> createState() => _UserRowState();
}

class _UserRowState extends ConsumerState<_UserRow> {
  Future<bool> _confirm({
    required String title,
    required String body,
    required String confirmLabel,
    required Key confirmKey,
  }) async {
    final l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.common_actionCancel),
          ),
          TextButton(
            key: confirmKey,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _changeStatus(UserStatus status, String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    final AdminUser user = widget.user;
    final bool confirmed = status == UserStatus.suspended
        ? await _confirm(
            title: l10n.admin_suspendTitle(user.fullName),
            body: l10n.admin_suspendBody,
            confirmLabel: l10n.admin_suspendConfirm,
            confirmKey: Key('admin_user_confirm_${user.id}'),
          )
        : await _confirm(
            title: l10n.admin_activateTitle(user.fullName),
            body: l10n.admin_activateBody,
            confirmLabel: l10n.admin_activateConfirm,
            confirmKey: Key('admin_user_confirm_${user.id}'),
          );
    if (!confirmed || !mounted) throw const _Cancelled();

    try {
      await ref.read(adminWritesProvider).setStatus(user, status, idempotencyKey: idempotencyKey);
      if (!mounted) return;
      BkdSnackBars.success(
        context,
        status == UserStatus.suspended ? l10n.admin_suspended : l10n.admin_activated,
      );
    } on Object catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, adminFailureMessage(l10n, failure));
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final AdminUser user = widget.user;
    final String? currentUserId = ref.watch(adminCurrentUserIdProvider);
    final bool isSelf = user.id == currentUserId;
    final bool canEdit = widget.canManage && canEditUserPermissions(user, currentUserId);
    final bool canSuspend = widget.canManage && canSuspendUser(user, currentUserId);
    final bool canActivate = widget.canManage && canActivateUser(user);
    final DateTime? lastLogin = user.lastLoginAt == null
        ? null
        : DateTime.tryParse(user.lastLoginAt!);

    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        key: Key('admin_user_${user.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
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
                      Text(
                        user.phone,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (lastLogin != null)
                        Text(
                          l10n.admin_lastLogin(DateFormatter().dateTime(lastLogin.toLocal())),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: BkdSpacing.xs),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    BkdStatusChip(
                      label: adminRoleLabel(l10n, user.role),
                      tone: user.role == AdminUserRole.admin ? BkdTone.info : BkdTone.neutral,
                    ),
                    const SizedBox(height: BkdSpacing.xxs),
                    BkdStatusChip(
                      label: userStatusLabel(l10n, user.status),
                      tone: userStatusTone(user.status),
                    ),
                  ],
                ),
              ],
            ),
            if (isSelf || canEdit || canSuspend || canActivate) ...<Widget>[
              const SizedBox(height: BkdSpacing.sm),
              Row(
                children: <Widget>[
                  if (isSelf)
                    Expanded(
                      child: Text(
                        l10n.admin_ownAccount,
                        key: const Key('admin_user_self_note'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    const Spacer(),
                  if (canEdit)
                    TextButton(
                      key: Key('admin_user_permissions_${user.id}'),
                      onPressed: () =>
                          context.push(AppRoutes.adminUserPermissions(user.id), extra: user),
                      child: Text(l10n.admin_editPermissions),
                    ),
                  if (canSuspend)
                    BkdIdempotentButton(
                      key: Key('admin_user_suspend_${user.id}'),
                      label: l10n.admin_suspend,
                      variant: BkdButtonVariant.destructive,
                      onSubmit: (key) => _changeStatus(UserStatus.suspended, key),
                    ),
                  if (canActivate)
                    BkdIdempotentButton(
                      key: Key('admin_user_activate_${user.id}'),
                      label: l10n.admin_activate,
                      variant: BkdButtonVariant.secondary,
                      onSubmit: (key) => _changeStatus(UserStatus.active, key),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
