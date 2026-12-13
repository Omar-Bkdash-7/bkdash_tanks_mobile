import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/foundation.dart' show compute;

import '../domain/statement.dart';

/// The one reader of `GET /v1/me/statement`.
///
/// The generated client knows the route and the transport maps failures to
/// [AppFailure]s; this repository only turns the wire document into the app's
/// entity. A large document is mapped in a background isolate, so a 5,000-row
/// statement cannot hold the frame that shows it: the JSON itself is already
/// decoded off the UI isolate by Dio's background transformer, and this takes
/// the second, equally linear step — building the app's entries — off it too.
final class StatementRepository {
  StatementRepository(this._client);

  final MeClient _client;

  /// Rows above which the mapping moves to a background isolate.
  ///
  /// A normal month is tens of rows; the threshold keeps the common case free
  /// of isolate start-up cost while covering the long history design/02 calls
  /// out.
  static const int isolateThreshold = 300;

  /// One currency and one window.
  Future<CustomerStatement> statement(
    StatementQuery query, {
    StatementFormat format = StatementFormat.json,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.meControllerStatement(
      currency: query.currency,
      from: query.from,
      to: query.to,
      format: _wireFormat(format),
      cancelToken: cancelToken,
    );
    return _toDomain(response);
  }

  /// The same window rendered by the server as CSV.
  ///
  /// The contract answers `format=CSV` with the JSON statement **and** the
  /// rendered document in `csv`, so this is a second read of the same window,
  /// not a local re-render that could drift from the server's columns.
  Future<String> csv(StatementQuery query, {CancelToken? cancelToken}) async {
    final response = await _client.meControllerStatement(
      currency: query.currency,
      from: query.from,
      to: query.to,
      format: MeControllerStatementFormat.csv,
      cancelToken: cancelToken,
    );
    final String? csv = response.csv;
    if (csv == null || csv.trim().isEmpty) {
      throw const FormatException('the CSV statement carries no csv');
    }
    return csv;
  }

  Future<CustomerStatement> _toDomain(SalesStatementResponse response) async {
    if (response.entries.length < isolateThreshold) {
      return _mapStatement(response);
    }
    return compute(_mapStatement, response);
  }

  static MeControllerStatementFormat _wireFormat(StatementFormat format) {
    return switch (format) {
      StatementFormat.json => MeControllerStatementFormat.json,
      StatementFormat.csv => MeControllerStatementFormat.csv,
    };
  }
}

/// The generated DTO to the app's entity, in one place so the isolate call and
/// the small-document path cannot disagree.
CustomerStatement _mapStatement(SalesStatementResponse response) {
  return CustomerStatement.fromJson(response.toJson());
}
