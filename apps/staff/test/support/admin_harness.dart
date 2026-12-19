import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/features/admin/application/users_controller.dart';
import 'package:bkdash_staff/features/admin/data/users_repository.dart';
import 'package:bkdash_staff/features/admin/domain/staff_user.dart';
import 'package:bkdash_staff/features/admin/presentation/user_form_screen.dart';
import 'package:bkdash_staff/features/admin/presentation/user_permissions_screen.dart';
import 'package:bkdash_staff/features/admin/presentation/users_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'staff_harness.dart';

/// One user in the contract's shape (S9.1).
Map<String, Object?> adminUserBody({
  String id = 'u-1',
  String email = 'sales@bkdash.example',
  String phone = '+9637701112223',
  String fullName = 'Sara Ali',
  String role = 'STAFF',
  String status = 'ACTIVE',
  String locale = 'en',
  List<String> permissions = const <String>['sales:read', 'sales:write'],
  String? lastLoginAt,
  Map<String, Object?> extra = const <String, Object?>{},
}) => <String, Object?>{
  'id': id,
  'email': email,
  'phone': phone,
  'fullName': fullName,
  'role': role,
  'status': status,
  'locale': locale,
  'permissions': permissions,
  ...extra,
  'lastLoginAt': ?lastLoginAt,
};

/// A users source over mutable rows that records every request.
final class FakeUsers implements UsersSource {
  FakeUsers({List<Map<String, Object?>>? rows, this.listFailure, this.createFailure})
    : rows = rows ?? <Map<String, Object?>>[adminUserBody()];

  final List<Map<String, Object?>> rows;
  AppFailure? listFailure;
  AppFailure? createFailure;
  AppFailure? permissionsFailure;
  AppFailure? statusFailure;

  int listCalls = 0;
  UserStatus? lastStatus;
  AdminUserRole? lastRole;
  int lastLimit = 20;
  int lastOffset = 0;
  AdminUserCreate? lastCreate;
  String? lastPermissionsUserId;
  Set<Permission>? lastPermissions;
  String? lastStatusUserId;
  UserStatus? lastStatusValue;
  final List<String> keys = <String>[];

  @override
  Future<AdminUserPage> list({
    UserStatus? status,
    AdminUserRole? role,
    int limit = 20,
    int offset = 0,
  }) async {
    listCalls++;
    lastStatus = status;
    lastRole = role;
    lastLimit = limit;
    lastOffset = offset;
    final AppFailure? thrown = listFailure;
    if (thrown != null) throw thrown;
    final List<Map<String, Object?>> matched = rows
        .where(
          (row) =>
              (status == null || row['status'] == status.wireName) &&
              (role == null || row['role'] == role.wireName),
        )
        .toList();
    return AdminUserPage.fromJson(<String, Object?>{
      'users': matched.skip(offset).take(limit).toList(),
      'total': matched.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<String> create(AdminUserCreate write, {required String idempotencyKey}) async {
    lastCreate = write;
    keys.add(idempotencyKey);
    final AppFailure? thrown = createFailure;
    if (thrown != null) throw thrown;
    rows.add(
      adminUserBody(
        id: 'u-new',
        email: write.email,
        phone: write.phone,
        fullName: write.fullName,
        role: write.role.wireName,
        status: 'PENDING',
        locale: write.locale,
        permissions: sortedPermissionNames(write.permissions),
      ),
    );
    return 'u-new';
  }

  @override
  Future<Set<Permission>> setPermissions(
    String userId,
    Set<Permission> permissions, {
    required String idempotencyKey,
  }) async {
    lastPermissionsUserId = userId;
    lastPermissions = <Permission>{...permissions};
    keys.add(idempotencyKey);
    final AppFailure? thrown = permissionsFailure;
    if (thrown != null) throw thrown;
    final Map<String, Object?> row = rows.firstWhere(
      (row) => row['id'] == userId,
      orElse: () => rows.first,
    );
    final List<String> names = sortedPermissionNames(permissions);
    row['permissions'] = names;
    return Permission.parseAll(names);
  }

  @override
  Future<UserStatus> setStatus(
    String userId,
    UserStatus status, {
    required String idempotencyKey,
  }) async {
    lastStatusUserId = userId;
    lastStatusValue = status;
    keys.add(idempotencyKey);
    final AppFailure? thrown = statusFailure;
    if (thrown != null) throw thrown;
    final Map<String, Object?> row = rows.firstWhere(
      (row) => row['id'] == userId,
      orElse: () => rows.first,
    );
    row['status'] = status.wireName;
    return status;
  }
}

/// Mounts the S9.1 routes over a real session so permissions and the write
/// layer behave as in the app. The signed-in account defaults to an ACTIVE
/// STAFF manager with `users:manage`.
Future<GoRouter> pumpAdmin(
  WidgetTester tester, {
  String location = '/more/admin',
  FakeUsers? users,
  Role role = Role.staff,
  List<String> permissions = const <String>['users:manage'],
  Locale locale = const Locale('en'),
  Size size = const Size(900, 2400),
  AdminUser? userExtra,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final AuthModule module = staffAuthModule(
    session: staffSession(role: role, permissions: permissions),
  );
  addTearDown(module.dispose);
  await module.controller.restore();

  final FakeUsers source = users ?? FakeUsers();
  final GoRouter router = GoRouter(
    initialLocation: location,
    routes: <RouteBase>[
      GoRoute(
        path: '/more/admin',
        builder: (context, state) => const UsersScreen(),
        routes: <RouteBase>[
          GoRoute(path: 'new', builder: (context, state) => const UserFormScreen()),
          GoRoute(
            path: ':userId/permissions',
            builder: (context, state) {
              final Object? extra = state.extra ?? userExtra;
              return UserPermissionsScreen(
                userId: state.pathParameters['userId']!,
                user: extra is AdminUser ? extra : null,
              );
            },
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        authModuleProvider.overrideWithValue(module),
        usersRepositoryProvider.overrideWithValue(source),
      ],
      child: MaterialApp.router(
        theme: BkdTheme.light(brand: BkdBrand.staff),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}
