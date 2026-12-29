import 'dart:convert';
import 'dart:typed_data';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/features/admin/application/users_controller.dart';
import 'package:bkdash_staff/features/admin/data/users_repository.dart';
import 'package:bkdash_staff/features/admin/domain/admin_rules.dart';
import 'package:bkdash_staff/features/admin/domain/permission_catalogue.dart';
import 'package:bkdash_staff/features/admin/domain/staff_user.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/admin_harness.dart';
import '../../support/staff_harness.dart';

/// Answers every request with one fixed body and keeps the request.
final class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.answer);

  Object? Function(RequestOptions options) answer;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final Object? body = answer(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(_FakeAdapter adapter) {
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return dio;
}

void main() {
  group('admin domain (S9.1)', () {
    test('parses a page and keeps the effective permission rows', () {
      final AdminUserPage page = AdminUserPage.fromJson(<String, Object?>{
        'users': <Map<String, Object?>>[
          adminUserBody(
            permissions: <String>['sales:read', 'users:manage'],
            lastLoginAt: '2026-12-16T08:00:00.000Z',
          ),
          adminUserBody(id: 'u-2', role: 'ADMIN', permissions: <String>[]),
        ],
        'total': 2,
        'limit': 20,
        'offset': 0,
      });

      expect(page.users, hasLength(2));
      expect(page.users.first.permissions, <Permission>{
        Permission.salesRead,
        Permission.usersManage,
      });
      expect(page.users.first.lastLoginAt, '2026-12-16T08:00:00.000Z');
      expect(page.users.last.role, AdminUserRole.admin);
      expect(page.users.last.permissions, isEmpty);
    });

    test('contract breaks fail loudly', () {
      expect(() => AdminUser.fromJson(adminUserBody()..['role'] = 'OWNER'), throwsFormatException);
      expect(
        () => AdminUser.fromJson(adminUserBody()..remove('permissions')),
        throwsFormatException,
      );
    });

    test('create omits permissions for ADMIN and sorts them for STAFF', () {
      final AdminUserCreate admin = const AdminUserCreate(
        email: 'a@bkdash.example',
        phone: '+9637701112223',
        fullName: 'Admin',
        role: AdminUserRole.admin,
        locale: 'ar',
      );
      final Map<String, Object?> adminBody = admin.toJson();
      expect(adminBody['role'], 'ADMIN');
      expect(adminBody.containsKey('permissions'), isFalse);

      final AdminUserCreate staff = const AdminUserCreate(
        email: 's@bkdash.example',
        phone: '+9637701112223',
        fullName: 'Staff',
        role: AdminUserRole.staff,
        locale: 'en',
        permissions: <Permission>{Permission.usersManage, Permission.salesRead},
      );
      expect(staff.toJson()['permissions'], <String>['users:manage', 'sales:read']);
    });

    test('the catalogue holds all 26 permissions grouped without gaps', () {
      expect(Permission.values, hasLength(26));
      final List<Permission> grouped = <Permission>[
        for (final module in permissionModuleOrder) ...permissionsOfModule(module),
      ];
      expect(grouped.toSet(), Permission.values.toSet());
      for (final preset in permissionPresets) {
        expect(preset.permissions, isNotEmpty);
      }
    });

    test('self-protection hides own suspend and own permission editing', () {
      final AdminUser own = AdminUser.fromJson(adminUserBody(id: 'me', role: 'ADMIN'));
      final AdminUser active = AdminUser.fromJson(adminUserBody(id: 'other'));
      final AdminUser suspended = AdminUser.fromJson(
        adminUserBody(id: 'other', status: 'SUSPENDED'),
      );
      final AdminUser pending = AdminUser.fromJson(adminUserBody(id: 'other', status: 'PENDING'));

      expect(canSuspendUser(own, 'me'), isFalse);
      expect(canEditUserPermissions(own, 'me'), isFalse);
      expect(canEditUserPermissions(active, 'me'), isTrue);
      expect(canSuspendUser(active, 'me'), isTrue);
      expect(canSuspendUser(pending, 'me'), isFalse);
      expect(canActivateUser(suspended), isTrue);
      expect(canActivateUser(pending), isFalse);
      expect(canActivateUser(active), isFalse);
    });
  });

  group('AdminWrites self-protection', () {
    test('refuses to suspend or edit the signed-in account before any request', () async {
      final FakeUsers users = FakeUsers(
        rows: <Map<String, Object?>>[adminUserBody(id: 'me', role: 'STAFF')],
      );
      final AdminUser self = AdminUser.fromJson(users.rows.first);
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          adminCurrentUserIdProvider.overrideWithValue('me'),
          usersRepositoryProvider.overrideWithValue(users),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container
            .read(adminWritesProvider)
            .setStatus(self, UserStatus.suspended, idempotencyKey: 'admin-self-key'),
        throwsA(isA<SelfProtectionFailure>()),
      );
      await expectLater(
        container
            .read(adminWritesProvider)
            .setPermissions(self, const <Permission>{}, idempotencyKey: 'admin-self-key'),
        throwsA(isA<SelfProtectionFailure>()),
      );
      expect(users.keys, isEmpty);
      expect(users.lastStatusValue, isNull);
      expect(users.lastPermissions, isNull);
    });
  });

  group('UsersRepository', () {
    test('list sends only the contract query parameters', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (_) => <String, Object?>{
          'users': <Map<String, Object?>>[adminUserBody()],
          'total': 1,
          'limit': 20,
          'offset': 0,
        },
      );
      final UsersRepository repository = UsersRepository(_dio(adapter));

      final AdminUserPage page = await repository.list(
        status: UserStatus.suspended,
        role: AdminUserRole.staff,
        limit: 50,
        offset: 10,
      );

      expect(page.total, 1);
      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.path, '/v1/users');
      expect(request.queryParameters, <String, Object?>{
        'status': 'SUSPENDED',
        'role': 'STAFF',
        'limit': 50,
        'offset': 10,
      });
    });

    test('create sends the key in the header and in the request extra', () async {
      final _FakeAdapter adapter = _FakeAdapter((_) => <String, Object?>{'userId': 'u-new'});
      final UsersRepository repository = UsersRepository(_dio(adapter));

      final String id = await repository.create(
        const AdminUserCreate(
          email: 'new@bkdash.example',
          phone: '+9637701112223',
          fullName: 'New Staff',
          role: AdminUserRole.staff,
          locale: 'en',
          permissions: <Permission>{Permission.salesRead, Permission.inventoryRead},
        ),
        idempotencyKey: 'users-create-key',
      );

      expect(id, 'u-new');
      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/v1/users');
      expect(request.headers[Idempotency.header], 'users-create-key');
      expect(request.extra[Idempotency.extraKey], 'users-create-key');
      final Map<String, Object?> body = request.data as Map<String, Object?>;
      expect(body, <String, Object?>{
        'email': 'new@bkdash.example',
        'phone': '+9637701112223',
        'fullName': 'New Staff',
        'role': 'STAFF',
        'locale': 'en',
        'permissions': <String>['inventory:read', 'sales:read'],
      });
    });

    test('setPermissions replaces the list with the sent wire names', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (_) => <String, Object?>{
          'userId': 'u-1',
          'permissions': <String>['inventory:read'],
        },
      );
      final UsersRepository repository = UsersRepository(_dio(adapter));

      final Set<Permission> saved = await repository.setPermissions('u-1', <Permission>{
        Permission.inventoryRead,
      }, idempotencyKey: 'users-permissions-key');

      expect(saved, <Permission>{Permission.inventoryRead});
      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'PATCH');
      expect(request.path, '/v1/users/u-1/permissions');
      expect(request.headers[Idempotency.header], 'users-permissions-key');
      expect(request.data, <String, Object?>{
        'permissions': <String>['inventory:read'],
      });
    });

    test('setStatus sends the target status and reads the answer', () async {
      final _FakeAdapter adapter = _FakeAdapter(
        (_) => <String, Object?>{'userId': 'u-1', 'status': 'SUSPENDED'},
      );
      final UsersRepository repository = UsersRepository(_dio(adapter));

      final UserStatus applied = await repository.setStatus(
        'u-1',
        UserStatus.suspended,
        idempotencyKey: 'users-status-key',
      );

      expect(applied, UserStatus.suspended);
      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'PATCH');
      expect(request.path, '/v1/users/u-1/status');
      expect(request.headers[Idempotency.header], 'users-status-key');
      expect(request.data, <String, Object?>{'status': 'SUSPENDED'});
    });
  });

  group('UsersScreen (S9.1)', () {
    testWidgets('lists users with role, status and last login', (tester) async {
      final FakeUsers users = FakeUsers(
        rows: <Map<String, Object?>>[
          adminUserBody(lastLoginAt: '2026-12-16T08:00:00.000Z'),
          adminUserBody(
            id: 'u-2',
            email: 'owner@bkdash.example',
            fullName: 'Omar',
            role: 'ADMIN',
            permissions: <String>[],
          ),
        ],
      );
      await pumpAdmin(tester, users: users);

      expect(find.text('Users'), findsOneWidget);
      expect(find.text('Sara Ali'), findsOneWidget);
      expect(find.text('Omar'), findsOneWidget);
      expect(find.textContaining('Last login:'), findsOneWidget);
      expect(find.byKey(const Key('admin_new_user')), findsOneWidget);
      expect(find.byKey(const Key('admin_user_permissions_u-1')), findsOneWidget);
      expect(find.byKey(const Key('admin_user_permissions_u-2')), findsNothing);
    });

    testWidgets('without users:manage the list is forbidden and shows no action', (tester) async {
      final FakeUsers users = FakeUsers();
      await pumpAdmin(tester, users: users, permissions: const <String>['sales:read']);

      expect(find.text('You do not have permission for this action'), findsOneWidget);
      expect(find.byKey(const Key('admin_new_user')), findsNothing);
      expect(find.byKey(const Key('admin_user_suspend_u-1')), findsNothing);
      expect(find.byKey(const Key('admin_user_permissions_u-1')), findsNothing);
    });

    testWidgets('filters send status and role to the contract', (tester) async {
      final FakeUsers users = FakeUsers(
        rows: <Map<String, Object?>>[
          adminUserBody(),
          adminUserBody(id: 'u-2', fullName: 'Mona', status: 'SUSPENDED'),
        ],
      );
      await pumpAdmin(tester, users: users);

      await tester.tap(find.widgetWithText(FilterChip, 'Suspended'));
      await tester.pumpAndSettle();

      expect(users.lastStatus, UserStatus.suspended);
      expect(find.text('Mona'), findsOneWidget);
      expect(find.text('Sara Ali'), findsNothing);

      await tester.tap(find.byKey(const Key('admin_new_user')));
      // The FAB still opens the create form from the filtered list.
      await tester.pumpAndSettle();
      expect(find.text('New user'), findsWidgets);
    });

    testWidgets('own account has no permissions or suspend action', (tester) async {
      final FakeUsers users = FakeUsers(
        rows: <Map<String, Object?>>[
          adminUserBody(
            id: staffTestUserId,
            fullName: 'Signed-in Admin',
            role: 'ADMIN',
            permissions: <String>[],
          ),
        ],
      );
      await pumpAdmin(tester, users: users, role: Role.admin, permissions: const <String>[]);

      expect(find.byKey(const Key('admin_user_self_note')), findsOneWidget);
      expect(find.byKey(const Key('admin_user_suspend_$staffTestUserId')), findsNothing);
      expect(find.byKey(const Key('admin_user_permissions_$staffTestUserId')), findsNothing);
    });

    testWidgets('suspending another user confirms once and refreshes the list', (tester) async {
      final FakeUsers users = FakeUsers();
      await pumpAdmin(tester, users: users);

      await tester.tap(find.byKey(const Key('admin_user_suspend_u-1')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Suspend Sara Ali?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('admin_user_confirm_u-1')));
      await tester.pumpAndSettle();

      expect(users.lastStatusUserId, 'u-1');
      expect(users.lastStatusValue, UserStatus.suspended);
      expect(users.keys, hasLength(1));
      expect(find.text('The user was suspended.'), findsOneWidget);
      expect(find.byKey(const Key('admin_user_activate_u-1')), findsOneWidget);
    });

    testWidgets('cancelling the confirm dialog sends nothing', (tester) async {
      final FakeUsers users = FakeUsers();
      await pumpAdmin(tester, users: users);

      await tester.tap(find.byKey(const Key('admin_user_suspend_u-1')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(users.keys, isEmpty);
      expect(users.lastStatusValue, isNull);
    });

    testWidgets('activating a suspended user sends ACTIVE', (tester) async {
      final FakeUsers users = FakeUsers(
        rows: <Map<String, Object?>>[adminUserBody(status: 'SUSPENDED')],
      );
      await pumpAdmin(tester, users: users);

      await tester.tap(find.byKey(const Key('admin_user_activate_u-1')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const Key('admin_user_confirm_u-1')));
      await tester.pumpAndSettle();

      expect(users.lastStatusValue, UserStatus.active);
      expect(find.text('The user was activated.'), findsOneWidget);
    });

    testWidgets('Arabic title renders', (tester) async {
      await pumpAdmin(tester, locale: const Locale('ar'));
      expect(find.text('المستخدمون'), findsOneWidget);
    });
  });

  group('UserPermissionsScreen (S9.1)', () {
    testWidgets('preset applies, then adjustment is saved exactly as selected', (tester) async {
      final FakeUsers users = FakeUsers(
        rows: <Map<String, Object?>>[
          adminUserBody(permissions: <String>['sales:read']),
        ],
      );
      await pumpAdmin(tester, users: users);

      await tester.tap(find.byKey(const Key('admin_user_permissions_u-1')));
      await tester.pumpAndSettle();

      // Warehouse preset: inventory read/write/adjust and procurement read.
      await tester.ensureVisible(find.byKey(const Key('admin_preset_warehouse')));
      await tester.tap(find.byKey(const Key('admin_preset_warehouse')));
      await tester.pumpAndSettle();

      // Adjust it: add sales:read and drop procurement:read.
      final Finder salesRead = find.byKey(const Key('admin_permission_sales:read'));
      await tester.ensureVisible(salesRead);
      await tester.pumpAndSettle();
      await tester.tap(salesRead);
      await tester.pumpAndSettle();
      final Finder procurementRead = find.byKey(const Key('admin_permission_procurement:read'));
      await tester.ensureVisible(procurementRead);
      await tester.pumpAndSettle();
      await tester.tap(procurementRead);
      await tester.pumpAndSettle();

      final Finder save = find.byKey(const Key('admin_permissions_save'));
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(users.lastPermissionsUserId, 'u-1');
      expect(users.lastPermissions, <Permission>{
        Permission.salesRead,
        Permission.inventoryRead,
        Permission.inventoryWrite,
        Permission.inventoryAdjust,
      });
      expect(users.keys, hasLength(1));
      expect(find.text('The permissions were saved.'), findsOneWidget);
    });

    testWidgets('a staff manager cannot edit their own permissions', (tester) async {
      final AdminUser own = AdminUser.fromJson(
        adminUserBody(id: staffTestUserId, permissions: <String>['users:manage']),
      );
      await pumpAdmin(tester, location: '/more/admin/$staffTestUserId/permissions', userExtra: own);

      expect(find.byKey(const Key('admin_self_protected')), findsOneWidget);
      expect(
        find.text('You cannot suspend your own account or change its permissions.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('admin_permissions_save')), findsNothing);
    });

    testWidgets('deep link without the row shows the empty state', (tester) async {
      await pumpAdmin(tester, location: '/more/admin/u-1/permissions');
      expect(find.byKey(const Key('admin_user_missing')), findsOneWidget);
      expect(find.byKey(const Key('admin_permissions_save')), findsNothing);
    });
  });

  group('UserFormScreen (S9.1)', () {
    testWidgets('validates required fields before the network', (tester) async {
      final FakeUsers users = FakeUsers();
      await pumpAdmin(tester, users: users, location: '/more/admin/new');

      final Finder save = find.byKey(const Key('admin_user_save'));
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(users.lastCreate, isNull);
      expect(find.text('This field is required.'), findsWidgets);
    });

    testWidgets('creates a staff user with the chosen preset and adjustments', (tester) async {
      final FakeUsers users = FakeUsers();
      await pumpAdmin(tester, users: users, location: '/more/admin/new');

      await tester.enterText(find.byKey(const Key('admin_full_name')), 'New Staff');
      await tester.enterText(find.byKey(const Key('admin_email')), 'new.staff@bkdash.example');
      await tester.enterText(find.byKey(const Key('admin_phone')), '+9647701112224');
      await tester.ensureVisible(find.byKey(const Key('admin_preset_salesClerk')));
      await tester.tap(find.byKey(const Key('admin_preset_salesClerk')));
      await tester.pumpAndSettle();

      final Finder save = find.byKey(const Key('admin_user_save'));
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(users.keys, hasLength(1));
      final AdminUserCreate write = users.lastCreate!;
      expect(write.email, 'new.staff@bkdash.example');
      expect(write.phone, '+9647701112224');
      expect(write.fullName, 'New Staff');
      expect(write.role, AdminUserRole.staff);
      expect(write.locale, 'ar');
      expect(write.permissions, <Permission>{
        Permission.salesRead,
        Permission.salesWrite,
        Permission.salesConfirm,
        Permission.salesPay,
      });
      expect(users.lastCreate!.toJson()['permissions'], <String>[
        'sales:read',
        'sales:write',
        'sales:confirm',
        'sales:pay',
      ]);
      expect(find.text('The user was created. They receive a sign-in invitation.'), findsOneWidget);
    });

    testWidgets('an admin account hides the permission editor and omits permissions', (
      tester,
    ) async {
      final FakeUsers users = FakeUsers();
      await pumpAdmin(tester, users: users, location: '/more/admin/new');

      await tester.enterText(find.byKey(const Key('admin_full_name')), 'Second Admin');
      await tester.enterText(find.byKey(const Key('admin_email')), 'admin2@bkdash.example');
      await tester.enterText(find.byKey(const Key('admin_phone')), '+9647701112225');
      await tester.tap(find.text('Administrator'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_preset_salesClerk')), findsNothing);
      expect(find.text('Administrators hold every permission automatically.'), findsOneWidget);

      final Finder save = find.byKey(const Key('admin_user_save'));
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();

      final AdminUserCreate write = users.lastCreate!;
      expect(write.role, AdminUserRole.admin);
      expect(write.toJson().containsKey('permissions'), isFalse);
    });

    testWidgets('a duplicate email or phone answers with a clear sentence', (tester) async {
      final FakeUsers users = FakeUsers(createFailure: const BusinessFailure('duplicate_email'));
      await pumpAdmin(tester, users: users, location: '/more/admin/new');

      await tester.enterText(find.byKey(const Key('admin_full_name')), 'New Staff');
      await tester.enterText(find.byKey(const Key('admin_email')), 'new.staff@bkdash.example');
      await tester.enterText(find.byKey(const Key('admin_phone')), '+9647701112224');
      final Finder save = find.byKey(const Key('admin_user_save'));
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(find.text('Email already registered'), findsOneWidget);
      expect(users.keys, hasLength(1));
    });

    testWidgets('a malformed phone stops before the network', (tester) async {
      final FakeUsers users = FakeUsers();
      await pumpAdmin(tester, users: users, location: '/more/admin/new');

      await tester.enterText(find.byKey(const Key('admin_full_name')), 'New Staff');
      await tester.enterText(find.byKey(const Key('admin_email')), 'new.staff@bkdash.example');
      await tester.enterText(find.byKey(const Key('admin_phone')), '07701112223');
      final Finder save = find.byKey(const Key('admin_user_save'));
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(users.lastCreate, isNull);
      expect(find.text('Enter a valid phone number for the selected country'), findsOneWidget);
    });
  });
}
