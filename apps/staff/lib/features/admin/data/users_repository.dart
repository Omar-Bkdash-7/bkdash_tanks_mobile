import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import '../domain/staff_user.dart';

/// What the user administration screens need from the network (S9.1).
abstract interface class UsersSource {
  /// `GET /v1/users` — newest first; the contract has no search parameter.
  Future<AdminUserPage> list({UserStatus? status, AdminUserRole? role, int limit, int offset});

  /// `POST /v1/users` — creates a PENDING staff or admin account.
  Future<String> create(AdminUserCreate write, {required String idempotencyKey});

  /// `PATCH /v1/users/:id/permissions` — a full replacement.
  Future<Set<Permission>> setPermissions(
    String userId,
    Set<Permission> permissions, {
    required String idempotencyKey,
  });

  /// `PATCH /v1/users/:id/status` — suspend or activate.
  Future<UserStatus> setStatus(String userId, UserStatus status, {required String idempotencyKey});
}

/// The user administration routes in the app's types.
final class UsersRepository implements UsersSource {
  UsersRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<AdminUserPage> list({
    UserStatus? status,
    AdminUserRole? role,
    int limit = 20,
    int offset = 0,
  }) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/users',
      queryParameters: <String, Object?>{
        'status': ?status?.wireName,
        'role': ?role?.wireName,
        'limit': limit,
        'offset': offset,
      },
    );
    return AdminUserPage.fromJson(_object(response, 'GET /v1/users'));
  }

  @override
  Future<String> create(AdminUserCreate write, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/users',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    final Map<String, Object?> data = _object(response, 'POST /v1/users');
    final Object? userId = data['userId'];
    if (userId is! String || userId.isEmpty) {
      throw const FormatException('POST /v1/users must carry a userId');
    }
    return userId;
  }

  @override
  Future<Set<Permission>> setPermissions(
    String userId,
    Set<Permission> permissions, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.patch<dynamic>(
      '/v1/users/$userId/permissions',
      data: <String, Object?>{'permissions': sortedPermissionNames(permissions)},
      options: _keyed(idempotencyKey),
    );
    final Map<String, Object?> data = _object(response, 'PATCH /v1/users/:id/permissions');
    final Object? rows = data['permissions'];
    if (rows is! List<Object?> || rows.any((row) => row is! String)) {
      throw const FormatException('PATCH /v1/users/:id/permissions must carry a permissions list');
    }
    return Permission.parseAll(rows.whereType<String>());
  }

  @override
  Future<UserStatus> setStatus(
    String userId,
    UserStatus status, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.patch<dynamic>(
      '/v1/users/$userId/status',
      data: <String, Object?>{'status': status.wireName},
      options: _keyed(idempotencyKey),
    );
    final Map<String, Object?> data = _object(response, 'PATCH /v1/users/:id/status');
    return UserStatus.parse(data['status']);
  }

  Map<String, Object?> _object(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    return data;
  }
}
