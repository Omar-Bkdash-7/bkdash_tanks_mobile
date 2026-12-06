import 'dart:convert' as convert;

import 'package:dio/dio.dart' show Dio, Options, ResponseType, CancelToken;

import 'models/auth_controller_logout_request.dart' as models show AuthControllerLogoutRequest;
import 'models/auth_controller_logout_response.dart' as models show AuthControllerLogoutResponse;
import 'models/auth_controller_me_response.dart' as models show AuthControllerMeResponse;
import 'models/auth_controller_refresh_request.dart' as models show AuthControllerRefreshRequest;
import 'models/auth_controller_register_request.dart' as models show AuthControllerRegisterRequest;
import 'models/auth_controller_register_response.dart'
    as models
    show AuthControllerRegisterResponse;
import 'models/auth_controller_request_otp_request.dart'
    as models
    show AuthControllerRequestOtpRequest;
import 'models/auth_controller_verify_otp_request.dart'
    as models
    show AuthControllerVerifyOtpRequest;
import 'models/auth_controller_verify_otp_response.dart'
    as models
    show AuthControllerVerifyOtpResponse;

class AuthClient {
  AuthClient(this._transport);

  final Dio _transport;

  /// Log out
  ///
  /// Revokes the session family and emits auth.session.revoked. Idempotent and constant: an unknown or already dead token answers the same { ok: true }.
  Future<models.AuthControllerLogoutResponse> authControllerLogout({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
    },
    CancelToken? cancelToken,
    Options? options,
    required models.AuthControllerLogoutRequest body,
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
      },
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/auth/logout",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.AuthControllerLogoutResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// The verified identity of the caller
  ///
  /// Answers the claims the JWT guard verified LOCALLY — no database read, no round trip to auth: sub, role, permissions and the session id.
  Future<models.AuthControllerMeResponse> authControllerMe({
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
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/auth/me",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.AuthControllerMeResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Request a login code
  ///
  /// Always answers { ok: true } — for an existing account, an unknown one and a suppressed resend alike (04-auth.md OTP rule 3: no account enumeration).
  Future<models.AuthControllerLogoutResponse> authControllerRequestOtp({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
    },
    CancelToken? cancelToken,
    Options? options,
    required models.AuthControllerRequestOtpRequest body,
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
      },
      validateStatus: (status) => status != null && (status == 202),
    );
    final response = await _transport.request<dynamic>(
      "/v1/auth/otp/request",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.AuthControllerLogoutResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Verify the login code
  ///
  /// Claims the code atomically, activates a PENDING account on its first success and opens the session: an access token the gateway verifies locally plus the refresh token that opens the rotation family.
  Future<models.AuthControllerVerifyOtpResponse> authControllerVerifyOtp({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
    },
    CancelToken? cancelToken,
    Options? options,
    required models.AuthControllerVerifyOtpRequest body,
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
      },
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/auth/otp/verify",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.AuthControllerVerifyOtpResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Rotate the refresh token
  ///
  /// Every use rotates the family (04-auth.md rule 5). Presenting an already rotated or revoked token answers 401 and the whole family stays revoked.
  Future<models.AuthControllerVerifyOtpResponse> authControllerRefresh({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
    },
    CancelToken? cancelToken,
    Options? options,
    required models.AuthControllerRefreshRequest body,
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
      },
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/auth/refresh",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.AuthControllerVerifyOtpResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Self-register a CUSTOMER
  ///
  /// Creates a CUSTOMER in PENDING (docs/design/04-auth.md rule 6) and publishes auth.user.registered through the outbox. The account is activated by the first successful OTP verification.
  Future<models.AuthControllerRegisterResponse> authControllerRegister({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
    },
    CancelToken? cancelToken,
    Options? options,
    required models.AuthControllerRegisterRequest body,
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
      },
      validateStatus: (status) => status != null && (status == 201),
    );
    final response = await _transport.request<dynamic>(
      "/v1/auth/register",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.AuthControllerRegisterResponse.fromJson(response.data as Map<String, Object?>);
  }
}
