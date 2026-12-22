import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../../../app/diagnostics.dart';
import '../../../app/providers.dart';

/// Builds the PII-free diagnostics report with the current support codes.
///
/// The report is built from the effective configuration, the contract version
/// from `/v1/config`, the app clock and the correlation history. No session,
/// email or token enters it.
DiagnosticsReport currentStaffDiagnostics(WidgetRef ref) {
  final AppConfig config = ref.read(effectiveAppConfigProvider);
  final SystemConfig? systemConfig = ref.read(systemConfigProvider).value;
  return diagnosticsReport(
    config,
    systemConfig: systemConfig,
    generatedAt: ref.read(clockProvider).now(),
    correlationIds: ref.read(correlationHistoryProvider).codes,
    requestTimings: ref
        .read(authStackProvider)
        .http
        .timings
        .top()
        .map((EndpointTiming timing) => timing.describe())
        .toList(growable: false),
  );
}

/// Opens the diagnostics screen with a fresh report (S9.2).
void openStaffDiagnostics(BuildContext context, WidgetRef ref) {
  final DiagnosticsReport report = currentStaffDiagnostics(ref);
  Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => BkdDiagnosticsScreen(report: report)));
}
