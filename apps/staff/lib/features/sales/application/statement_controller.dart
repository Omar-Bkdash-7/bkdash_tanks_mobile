import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/statement.dart';
import 'customers_controller.dart';

/// The window presets design/03 offers; the custom window comes from the
/// picker and is carried by [StatementQuery] itself.
enum StatementRangePreset { thisMonth, lastMonth, lastThirtyDays, thisYear, allTime }

/// One currency and one window of a customer's ledger.
///
/// The dates are the contract's `YYYY-MM-DD` strings, or null for "no bound".
final class StatementQuery {
  const StatementQuery({required this.customerId, required this.currency, this.from, this.to});

  final String customerId;
  final String currency;
  final String? from;
  final String? to;

  @override
  bool operator ==(Object other) =>
      other is StatementQuery &&
      other.customerId == customerId &&
      other.currency == currency &&
      other.from == from &&
      other.to == to;

  @override
  int get hashCode => Object.hash(customerId, currency, from, to);
}

/// The window a preset covers, counted from the factory's today.
///
/// "This month", "30 days" and "this year" stay open at the top, so an entry
/// posted today is never outside its own period. "Last month" is closed on
/// both sides.
({String? from, String? to}) statementWindow(StatementRangePreset preset, BusinessDate today) {
  final DateTime day = DateTime.utc(today.year, today.month, today.day);

  String date(DateTime value) => BusinessDate.fromDateTime(value).iso8601;

  return switch (preset) {
    StatementRangePreset.thisMonth => (from: date(DateTime.utc(day.year, day.month)), to: null),
    StatementRangePreset.lastMonth => (
      from: date(DateTime.utc(day.year, day.month - 1)),
      to: date(DateTime.utc(day.year, day.month, 0)),
    ),
    StatementRangePreset.lastThirtyDays => (
      from: date(day.subtract(const Duration(days: 29))),
      to: null,
    ),
    StatementRangePreset.thisYear => (from: date(DateTime.utc(day.year)), to: null),
    StatementRangePreset.allTime => (from: null, to: null),
  };
}

/// The statement of one currency and window.
final statementProvider = FutureProvider.autoDispose.family<CustomerStatement, StatementQuery>((
  ref,
  query,
) {
  return ref
      .watch(customersRepositoryProvider)
      .statement(query.customerId, currency: query.currency, from: query.from, to: query.to);
});

/// The same window rendered as CSV.
///
/// The contract answers `format=CSV` with the JSON statement **and** the
/// rendered document in `csv`, so the share is a second read of the same
/// window, not a local re-render.
final statementCsvProvider = FutureProvider.autoDispose.family<String, StatementQuery>((
  ref,
  query,
) async {
  final CustomerStatement statement = await ref
      .watch(customersRepositoryProvider)
      .statement(
        query.customerId,
        currency: query.currency,
        from: query.from,
        to: query.to,
        format: StatementFormat.csv,
      );
  final String? csv = statement.csv;
  if (csv == null || csv.trim().isEmpty) {
    throw const FormatException('the CSV statement carries no csv');
  }
  return csv;
});

/// Hands the CSV to the device: the clipboard, which every staff build has.
///
/// The repository has no share plugin, so this follows the diagnostics screen:
/// the text goes to the clipboard and the screen says so. A platform share
/// sheet would replace this one provider.
final statementShareProvider = Provider<Future<void> Function(String csv)>(
  (ref) =>
      (csv) => Clipboard.setData(ClipboardData(text: csv)),
);
