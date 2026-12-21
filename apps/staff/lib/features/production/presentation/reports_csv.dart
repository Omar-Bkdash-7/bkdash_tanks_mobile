import 'package:bkdash_l10n/bkdash_l10n.dart';

import '../domain/production_report.dart';

/// CSV is quoted per the RFC's simplest rule: a field with a separator, a quote
/// or a newline is wrapped, and its quotes are doubled.
String _csvLine(List<Object?> values) =>
    values.map((value) => _csvField('${value ?? ''}')).join(',');

String _csvField(String value) {
  if (!value.contains(RegExp('[,"\n]'))) return value;
  return '"${value.replaceAll('"', '""')}"';
}

String wasteReportCsv(AppLocalizations l10n, WasteReport report) {
  return <String>[
    _csvLine(<Object?>[
      l10n.reports_run,
      l10n.reports_material,
      l10n.reports_planned,
      l10n.reports_actual,
      l10n.reports_wasteQty,
      l10n.reports_wastePercent,
    ]),
    for (final row in report.rows)
      _csvLine(<Object?>[
        row.runNo,
        row.materialName,
        row.plannedQty,
        row.actualQty,
        row.wasteQty,
        row.wastePercent,
      ]),
  ].join('\n');
}

String outputReportCsv(AppLocalizations l10n, OutputReport report, {required bool includeCosts}) {
  return <String>[
    _csvLine(<Object?>[
      l10n.reports_item,
      l10n.reports_good,
      l10n.reports_reject,
      l10n.reports_runs,
      if (includeCosts) l10n.reports_cost,
    ]),
    for (final row in report.rows)
      _csvLine(<Object?>[
        row.itemName,
        row.goodQty,
        row.rejectQty,
        row.runs,
        if (includeCosts) row.totalCostBase,
      ]),
  ].join('\n');
}

String fuelReportCsv(AppLocalizations l10n, FuelReport report, {required bool includeCosts}) {
  return <String>[
    _csvLine(<Object?>[
      l10n.reports_equipment,
      l10n.reports_quantity,
      if (includeCosts) l10n.reports_cost,
      l10n.reports_logs,
    ]),
    for (final row in report.rows)
      _csvLine(<Object?>[
        row.equipmentName ?? row.equipmentCode ?? row.equipmentId,
        row.quantity,
        if (includeCosts) row.totalCostBase,
        row.logs,
      ]),
  ].join('\n');
}
