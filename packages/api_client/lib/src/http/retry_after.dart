import 'dart:io';

/// Reads an HTTP `Retry-After` value in either documented form: delay seconds
/// (`120`) or an HTTP date (`Wed, 21 Oct 2026 07:28:00 GMT`).
///
/// A missing or malformed header is null, never `Duration.zero`: the caller
/// wants to distinguish "the server said when" from "it did not", so it can
/// fall back to its own backoff instead of retrying immediately.
Duration? parseRetryAfter(String? header, {DateTime Function()? clock}) {
  final String? value = header?.trim();
  if (value == null || value.isEmpty) return null;

  final int? seconds = int.tryParse(value);
  if (seconds != null) return seconds < 0 ? null : Duration(seconds: seconds);

  try {
    final DateTime at = HttpDate.parse(value);
    final Duration wait = at.difference((clock ?? DateTime.now)().toUtc());
    return wait.isNegative ? Duration.zero : wait;
  } on Object {
    return null;
  }
}
