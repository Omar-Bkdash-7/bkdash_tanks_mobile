import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../inventory/application/paged_list.dart';
import '../data/users_repository.dart';
import '../domain/admin_rules.dart';
import '../domain/staff_user.dart';

final usersRepositoryProvider = Provider<UsersSource>((ref) {
  return UsersRepository(ref.watch(authStackProvider).http.dio);
});

/// The signed-in account's id, for the self-protection rules of S9.1.
final adminCurrentUserIdProvider = Provider<String?>((ref) {
  final SessionState state = ref.watch(sessionStateProvider);
  return switch (state) {
    SessionSignedIn(:final session) || SessionExpired(:final session) => session.claims.userId,
    SessionUnknown() || SessionSignedOut() => null,
  };
});

/// The filters of the users list. The contract offers status and role only.
final class AdminUsersQuery {
  const AdminUsersQuery({this.status, this.role});

  final UserStatus? status;
  final AdminUserRole? role;

  @override
  bool operator ==(Object other) =>
      other is AdminUsersQuery && other.status == status && other.role == role;

  @override
  int get hashCode => Object.hash(status, role);
}

final adminUsersControllerProvider =
    NotifierProvider<AdminUsersController, PagedState<AdminUser, AdminUsersQuery>>(
      AdminUsersController.new,
    );

/// The paged user list of S9.1 on the shared paging engine.
final class AdminUsersController extends PagedController<AdminUser, AdminUsersQuery> {
  AdminUsersController() : super(const AdminUsersQuery());

  @override
  String get listLabel => 'the users';

  @override
  Object keyOf(AdminUser item) => item.id;

  @override
  Future<PagedPage<AdminUser>> fetchPage({
    required AdminUsersQuery query,
    required int limit,
    required int offset,
  }) async {
    final AdminUserPage page = await ref
        .read(usersRepositoryProvider)
        .list(status: query.status, role: query.role, limit: limit, offset: offset);
    return PagedPage<AdminUser>(items: page.users, total: page.total);
  }

  /// Replaces the filters and reads the first page of the new result.
  void setFilters({UserStatus? status, AdminUserRole? role}) {
    final AdminUsersQuery next = AdminUsersQuery(status: status, role: role);
    if (next == state.query) return;
    state = PagedState<AdminUser, AdminUsersQuery>(query: next, loading: true);
    unawaited(refresh());
  }
}

/// The user writes of S9.1, each guarded by the self-protection rules and
/// followed by the list refresh it makes stale.
final class AdminWrites {
  AdminWrites(this._ref);

  final Ref _ref;

  String? get _currentUserId => _ref.read(adminCurrentUserIdProvider);

  Future<String> create(AdminUserCreate write, {required String idempotencyKey}) async {
    final String userId = await _ref
        .read(usersRepositoryProvider)
        .create(write, idempotencyKey: idempotencyKey);
    _afterList();
    return userId;
  }

  Future<Set<Permission>> setPermissions(
    AdminUser user,
    Set<Permission> permissions, {
    required String idempotencyKey,
  }) async {
    if (!canEditUserPermissions(user, _currentUserId)) {
      throw const SelfProtectionFailure();
    }
    final Set<Permission> saved = await _ref
        .read(usersRepositoryProvider)
        .setPermissions(user.id, permissions, idempotencyKey: idempotencyKey);
    _afterList();
    return saved;
  }

  Future<UserStatus> setStatus(
    AdminUser user,
    UserStatus status, {
    required String idempotencyKey,
  }) async {
    if (status == UserStatus.active && !canActivateUser(user)) {
      throw ArgumentError.value(status, 'status', 'cannot be applied to this user');
    }
    if (status == UserStatus.suspended && !canSuspendUser(user, _currentUserId)) {
      if (user.id == _currentUserId) throw const SelfProtectionFailure();
      throw ArgumentError.value(status, 'status', 'cannot be applied to this user');
    }
    final UserStatus applied = await _ref
        .read(usersRepositoryProvider)
        .setStatus(user.id, status, idempotencyKey: idempotencyKey);
    _afterList();
    return applied;
  }

  void _afterList() => unawaited(_ref.read(adminUsersControllerProvider.notifier).refresh());
}

final adminWritesProvider = Provider<AdminWrites>(AdminWrites.new);
