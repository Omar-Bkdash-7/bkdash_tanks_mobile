import 'dart:convert' as convert;

import 'package:dio/dio.dart' show Dio, Options, ResponseType, CancelToken;

import '../categories/models/categories_controller_upload_image_request.dart'
    as models
    show CategoriesControllerUploadImageRequest;
import 'models/items_controller_create_request.dart' as models show ItemsControllerCreateRequest;
import 'models/items_controller_create_response.dart' as models show ItemsControllerCreateResponse;
import 'models/items_controller_list_response.dart' as models show ItemsControllerListResponse;
import 'models/items_controller_upload_image_response.dart'
    as models
    show ItemsControllerUploadImageResponse;

class ItemsClient {
  ItemsClient(this._transport);

  final Dio _transport;

  /// List the catalogue (cached for five seconds)
  ///
  /// Filters: search (Arabic/English name or SKU), type, category, group, tank facets and includeArchived. Costs are not part of this row; the stock balances carry them and hide them without costs:read.
  Future<models.ItemsControllerListResponse> itemsControllerList({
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
      "/v1/items",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.ItemsControllerListResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Create a catalogue item
  Future<models.ItemsControllerCreateResponse> itemsControllerCreate({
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

    /// The item; the service derives allowNegative from type
    required models.ItemsControllerCreateRequest body,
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
      "/v1/items",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.ItemsControllerCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Update an item
  ///
  /// Absent = unchanged, null = cleared (except imageKey, which cannot be cleared). An item without an image must supply imageKey when it is updated. sku and unitCode are immutable once the item has a movement (409). Replacing imageKey deletes the previous stored image on a best-effort basis.
  Future<models.ItemsControllerCreateResponse> itemsControllerUpdate({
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
    required String itemId,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(itemId))) {
      throw ArgumentError('Invalid path segment.');
    }
    final _options = (options ?? Options()).copyWith(
      method: "PATCH",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {
        ...?options?.headers,
        'Accept': "application/json",
        if (idempotencyKey != null) "Idempotency-Key": idempotencyKey,
      },
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/items/" + Uri.encodeComponent(itemId),
      options: _options,
      cancelToken: cancelToken,
    );
    return models.ItemsControllerCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Archive an item
  ///
  /// Idempotent: archiving an archived item is still 200.
  Future<models.ItemsControllerCreateResponse> itemsControllerArchive({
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
    required String itemId,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(itemId))) {
      throw ArgumentError('Invalid path segment.');
    }
    final _options = (options ?? Options()).copyWith(
      method: "POST",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {
        ...?options?.headers,
        'Accept': "application/json",
        if (idempotencyKey != null) "Idempotency-Key": idempotencyKey,
      },
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/items/" + Uri.encodeComponent(itemId) + "/archive",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.ItemsControllerCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Upload an item image
  ///
  /// JPEG, PNG or WebP up to 5 MiB, as base64 JSON. Returns an `imageKey` and a short-lived signed `imageUrl`; attach the key to an item with `POST /items` or `PATCH /items/{itemId}`. The bucket stays private and the signed URL expires after one hour.
  Future<models.ItemsControllerUploadImageResponse> itemsControllerUploadImage({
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
    required models.CategoriesControllerUploadImageRequest body,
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
      "/v1/items/images",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.ItemsControllerUploadImageResponse.fromJson(
      response.data as Map<String, Object?>,
    );
  }
}
