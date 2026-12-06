import 'dart:convert' as convert;

import 'package:dio/dio.dart' show Dio, Options, ResponseType, CancelToken;

import 'models/users_controller_create_request.dart' as models show UsersControllerCreateRequest;
import 'models/users_controller_create_response.dart' as models show UsersControllerCreateResponse;
import 'models/users_controller_list_response.dart' as models show UsersControllerListResponse;
import 'models/users_controller_list_role.dart' as models show UsersControllerListRole;
import 'models/users_controller_list_status.dart' as models show UsersControllerListStatus;
import 'models/users_controller_set_permissions_request.dart'
    as models
    show UsersControllerSetPermissionsRequest;
import 'models/users_controller_set_permissions_response.dart'
    as models
    show UsersControllerSetPermissionsResponse;
import 'models/users_controller_set_status_request.dart'
    as models
    show UsersControllerSetStatusRequest;
import 'models/users_controller_set_status_response.dart'
    as models
    show UsersControllerSetStatusResponse;

class UsersClient {
  UsersClient(this._transport);

  final Dio _transport;

  /// List users, newest first (ADMIN only)
  ///
  /// The EFFECTIVE permission set per row: the rows for STAFF, empty for ADMIN (implicit catalog) and CUSTOMER (none).
  Future<models.UsersControllerListResponse> usersControllerList({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,
    models.UsersControllerListStatus? status,
    models.UsersControllerListRole? role,
    int? offset,
    int? limit,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/users",
      options: _options,
      queryParameters: <String, Object?>{
        if (status != null) "status": status.toJson(),
        if (role != null) "role": role.toJson(),
        if (offset != null) "offset": offset,
        if (limit != null) "limit": limit,
      },
      cancelToken: cancelToken,
    );
    return models.UsersControllerListResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Create a STAFF or ADMIN account (ADMIN only)
  ///
  /// The account starts PENDING; the invitation event auth.user.created carries the acceptance email. Duplicates answer 409 with the field.
  Future<models.UsersControllerCreateResponse> usersControllerCreate({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
    required models.UsersControllerCreateRequest body,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "POST",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      contentType: "application/json",
      headers: {
        for (final entry in (options?.headers ?? const <String, Object?>{}).entries)
          if (entry.key.toLowerCase() != 'content-type') entry.key: entry.value,
        'Accept': "application/json",
        if (idempotencyKey != null) "Idempotency-Key": idempotencyKey,
      },
      validateStatus: (status) => status != null && (status == 201),
    );
    final response = await _transport.request<dynamic>(
      "/v1/users",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.UsersControllerCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Replace a STAFF account permission set (ADMIN only)
  ///
  /// A FULL replacement: an empty array revokes everything. The next refresh of the account re-resolves the claim — no event, no push.
  Future<models.UsersControllerSetPermissionsResponse> usersControllerSetPermissions({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,
    required String userId,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
    required models.UsersControllerSetPermissionsRequest body,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(userId))) {
      throw ArgumentError('Invalid path segment.');
    }
    final _options = (options ?? Options()).copyWith(
      method: "PATCH",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      contentType: "application/json",
      headers: {
        for (final entry in (options?.headers ?? const <String, Object?>{}).entries)
          if (entry.key.toLowerCase() != 'content-type') entry.key: entry.value,
        'Accept': "application/json",
        if (idempotencyKey != null) "Idempotency-Key": idempotencyKey,
      },
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/users/" + Uri.encodeComponent(userId) + "/permissions",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.UsersControllerSetPermissionsResponse.fromJson(
      response.data as Map<String, Object?>,
    );
  }

  /// Change a user status (ADMIN only)
  ///
  /// SUSPENDED revokes every live session of the user and emits auth.user.status-changed + auth.session.revoked. Idempotent: the end state already held answers 200 without events. PENDING can only be activated by the first successful OTP (04-auth.md rule 6).
  Future<models.UsersControllerSetStatusResponse> usersControllerSetStatus({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,
    required String userId,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
    required models.UsersControllerSetStatusRequest body,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(userId))) {
      throw ArgumentError('Invalid path segment.');
    }
    final _options = (options ?? Options()).copyWith(
      method: "PATCH",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      contentType: "application/json",
      headers: {
        for (final entry in (options?.headers ?? const <String, Object?>{}).entries)
          if (entry.key.toLowerCase() != 'content-type') entry.key: entry.value,
        'Accept': "application/json",
        if (idempotencyKey != null) "Idempotency-Key": idempotencyKey,
      },
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/users/" + Uri.encodeComponent(userId) + "/status",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.UsersControllerSetStatusResponse.fromJson(response.data as Map<String, Object?>);
  }
}
