import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Hands a financial report CSV to the platform share sheet.
///
/// The provider is a seam: a widget test records the document without opening
/// a sheet, and the app uses the real [SharePlus] implementation.
typedef FinancialReportCsvShare = Future<void> Function({
  required String csv,
  required String fileName,
  required String subject,
});

/// Hands a rendered report PDF file to the platform share sheet.
typedef FinancialReportPdfShare = Future<void> Function({
  required File file,
  required String subject,
});

final financialReportCsvShareProvider = Provider<FinancialReportCsvShare>((ref) {
  return ({required String csv, required String fileName, required String subject}) async {
    final ShareResult result = await SharePlus.instance.share(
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

final financialReportPdfShareProvider = Provider<FinancialReportPdfShare>((ref) {
  return ({required File file, required String subject}) async {
    final ShareResult result = await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path, mimeType: 'application/pdf')],
        title: subject,
        subject: subject,
      ),
    );
    if (result.status == ShareResultStatus.unavailable) {
      throw const UnknownFailure(message: 'the share sheet is not available');
    }
  };
});

/// Runs one share and announces its result with the shared snackbars.
Future<void> shareFinancialReport(
  BuildContext context, {
  required Future<void> Function() share,
  required AppLocalizations l10n,
}) async {
  try {
    await share();
    if (!context.mounted) return;
    BkdSnackBars.success(context, l10n.finance_reportShared);
  } on Object {
    if (!context.mounted) return;
    BkdSnackBars.error(context, l10n.finance_reportShareFailed);
  }
}
