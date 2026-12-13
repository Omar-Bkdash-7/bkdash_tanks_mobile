import 'dart:convert';
import 'dart:typed_data';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/bootstrap.dart';
import '../../../app/providers.dart';
import '../../orders/domain/checkout_rules.dart';
import '../data/statement_repository.dart';
import '../domain/statement.dart';

/// `GET /me/statement` on the same transport as every other call.
final statementRepositoryProvider = Provider<StatementRepository>((ref) {
  return StatementRepository(ref.watch(authStackProvider).http.api.me);
});

/// One currency and one window of the signed-in customer's ledger.
final statementProvider = FutureProvider.autoDispose.family<CustomerStatement, StatementQuery>((
  ref,
  query,
) {
  return ref.watch(statementRepositoryProvider).statement(query);
});

/// The same window rendered by the server as CSV.
///
/// It is a second read rather than a local rendering: the server's document is
/// the one a customer sends to an accountant, and re-rendering it here would
/// create two truths.
final statementCsvProvider = FutureProvider.autoDispose.family<String, StatementQuery>((
  ref,
  query,
) {
  return ref.watch(statementRepositoryProvider).csv(query);
});

/// Hands the CSV to the platform's share sheet.
///
/// The signature is a seam, not a plugin call at the use site: a widget test
/// records the document and the filename without opening a sheet, and a phone
/// gets the real [SharePlus] implementation below.
typedef StatementCsvShare = Future<void> Function({
  required String csv,
  required String fileName,
  required String subject,
});

final statementShareProvider = Provider<StatementCsvShare>((ref) {
  return ({required String csv, required String fileName, required String subject}) async {
    final result = await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[
          XFile.fromData(
            Uint8List.fromList(utf8.encode(csv)),
            mimeType: 'text/csv',
            name: fileName,
          ),
        ],
        fileNameOverrides: <String>[fileName],
        title: subject,
        subject: subject,
      ),
    );
    if (result.status == ShareResultStatus.unavailable) {
      throw const UnknownFailure(message: 'the share sheet is not available');
    }
  };
});

/// The factory's calendar for the date presets.
///
/// `/v1/config` publishes the zone; the statement's "this month" must be the
/// factory's month, not the phone's.
final statementCalendarProvider = Provider<FactoryCalendar>((ref) {
  final config = ref.watch(bootstrapProvider).requireValue.systemConfig;
  return FactoryCalendar.fromTimezone(config.factoryTimezone);
});
