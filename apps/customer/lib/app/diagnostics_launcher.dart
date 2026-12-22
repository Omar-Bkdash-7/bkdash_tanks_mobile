import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'bootstrap.dart';
import 'diagnostics.dart';
import 'providers.dart';

/// Opens the diagnostics screen with a fresh, PII-free report.
///
/// Shared by the Welcome and Account screens so both build the report from the
/// same sources: the effective configuration, the contract version from
/// `/v1/config`, the app clock and the correlation history.
void openCustomerDiagnostics(BuildContext context, WidgetRef ref) {
  final report = diagnosticsReport(
    ref.read(effectiveAppConfigProvider),
    systemConfig: ref.read(systemConfigProvider).value,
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
  Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => BkdDiagnosticsScreen(report: report)));
}
