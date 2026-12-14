/// The three production reports of S6.5: waste, output and fuel.
library;

import 'package:bkdash_core/bkdash_core.dart';

/// The inclusive business-date window a report reads.
final class ReportPeriod {
  const ReportPeriod({required this.from, required this.to});

  final BusinessDate from;
  final BusinessDate to;

  @override
  bool operator ==(Object other) => other is ReportPeriod && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);
}

/// One run's consumption of one material.
final class WasteRow {
  const WasteRow({
    required this.runId,
    required this.runNo,
    required this.businessDate,
    required this.equipmentId,
    required this.materialItemId,
    required this.materialSku,
    required this.materialName,
    required this.unitCode,
    required this.plannedQty,
    required this.actualQty,
    required this.wasteQty,
    required this.wastePercent,
  });

  factory WasteRow.fromJson(Map<String, Object?> json) {
    return WasteRow(
      runId: _string(json, 'runId'),
      runNo: _string(json, 'runNo'),
      businessDate: _optionalString(json, 'businessDate'),
      equipmentId: _optionalString(json, 'equipmentId'),
      materialItemId: _string(json, 'materialItemId'),
      materialSku: _string(json, 'materialSku'),
      materialName: _string(json, 'materialName'),
      unitCode: _string(json, 'unitCode'),
      plannedQty: _optionalString(json, 'plannedQty'),
      actualQty: _string(json, 'actualQty'),
      wasteQty: _optionalString(json, 'wasteQty'),
      wastePercent: _optionalString(json, 'wastePercent'),
    );
  }

  final String runId;
  final String runNo;
  final String? businessDate;
  final String? equipmentId;
  final String materialItemId;
  final String materialSku;
  final String materialName;
  final String unitCode;
  final String? plannedQty;
  final String actualQty;
  final String? wasteQty;
  final String? wastePercent;
}

/// The summed waste of the window.
final class WasteTotals {
  const WasteTotals({required this.plannedQty, required this.actualQty, required this.wasteQty});

  factory WasteTotals.fromJson(Map<String, Object?> json) => WasteTotals(
    plannedQty: _string(json, 'plannedQty'),
    actualQty: _string(json, 'actualQty'),
    wasteQty: _string(json, 'wasteQty'),
  );

  final String plannedQty;
  final String actualQty;
  final String wasteQty;
}

/// `GET /v1/production-runs/reports/waste`.
final class WasteReport {
  const WasteReport({
    required this.from,
    required this.to,
    required this.rows,
    required this.totals,
  });

  factory WasteReport.fromJson(Map<String, Object?> json) {
    return WasteReport(
      from: _string(json, 'from'),
      to: _string(json, 'to'),
      rows: _rows(json, WasteRow.fromJson),
      totals: WasteTotals.fromJson(_map(json, 'totals')),
    );
  }

  final String from;
  final String to;
  final List<WasteRow> rows;
  final WasteTotals totals;
}

/// One finished item's output in the window.
final class OutputRow {
  const OutputRow({
    required this.itemId,
    required this.itemSku,
    required this.itemName,
    required this.unitCode,
    required this.goodQty,
    required this.rejectQty,
    required this.runs,
    required this.totalCostBase,
  });

  factory OutputRow.fromJson(Map<String, Object?> json) {
    return OutputRow(
      itemId: _string(json, 'itemId'),
      itemSku: _string(json, 'itemSku'),
      itemName: _string(json, 'itemName'),
      unitCode: _string(json, 'unitCode'),
      goodQty: _string(json, 'goodQty'),
      rejectQty: _string(json, 'rejectQty'),
      runs: _int(json, 'runs'),
      totalCostBase: _string(json, 'totalCostBase'),
    );
  }

  final String itemId;
  final String itemSku;
  final String itemName;
  final String unitCode;
  final String goodQty;
  final String rejectQty;
  final int runs;
  final String totalCostBase;
}

/// The summed output of the window.
final class OutputTotals {
  const OutputTotals({required this.goodQty, required this.rejectQty});

  factory OutputTotals.fromJson(Map<String, Object?> json) =>
      OutputTotals(goodQty: _string(json, 'goodQty'), rejectQty: _string(json, 'rejectQty'));

  final String goodQty;
  final String rejectQty;
}

/// `GET /v1/production-runs/reports/output`.
final class OutputReport {
  const OutputReport({
    required this.from,
    required this.to,
    required this.rows,
    required this.totals,
  });

  factory OutputReport.fromJson(Map<String, Object?> json) {
    return OutputReport(
      from: _string(json, 'from'),
      to: _string(json, 'to'),
      rows: _rows(json, OutputRow.fromJson),
      totals: OutputTotals.fromJson(_map(json, 'totals')),
    );
  }

  final String from;
  final String to;
  final List<OutputRow> rows;
  final OutputTotals totals;
}

/// One equipment's fuel in the window.
final class FuelReportRow {
  const FuelReportRow({
    required this.equipmentId,
    required this.equipmentCode,
    required this.equipmentName,
    required this.fuelItemId,
    required this.fuelSku,
    required this.unitCode,
    required this.quantity,
    required this.totalCostBase,
    required this.logs,
  });

  factory FuelReportRow.fromJson(Map<String, Object?> json) {
    return FuelReportRow(
      equipmentId: _string(json, 'equipmentId'),
      equipmentCode: _optionalString(json, 'equipmentCode'),
      equipmentName: _optionalString(json, 'equipmentName'),
      fuelItemId: _string(json, 'fuelItemId'),
      fuelSku: _string(json, 'fuelSku'),
      unitCode: _string(json, 'unitCode'),
      quantity: _string(json, 'quantity'),
      totalCostBase: _string(json, 'totalCostBase'),
      logs: _int(json, 'logs'),
    );
  }

  final String equipmentId;
  final String? equipmentCode;
  final String? equipmentName;
  final String fuelItemId;
  final String fuelSku;
  final String unitCode;
  final String quantity;
  final String totalCostBase;
  final int logs;
}

/// The summed fuel of the window.
final class FuelTotals {
  const FuelTotals({required this.quantity, required this.totalCostBase});

  factory FuelTotals.fromJson(Map<String, Object?> json) => FuelTotals(
    quantity: _string(json, 'quantity'),
    totalCostBase: _string(json, 'totalCostBase'),
  );

  final String quantity;
  final String totalCostBase;
}

/// `GET /v1/production-runs/reports/fuel`.
final class FuelReport {
  const FuelReport({
    required this.from,
    required this.to,
    required this.rows,
    required this.totals,
  });

  factory FuelReport.fromJson(Map<String, Object?> json) {
    return FuelReport(
      from: _string(json, 'from'),
      to: _string(json, 'to'),
      rows: _rows(json, FuelReportRow.fromJson),
      totals: FuelTotals.fromJson(_map(json, 'totals')),
    );
  }

  final String from;
  final String to;
  final List<FuelReportRow> rows;
  final FuelTotals totals;
}

List<T> _rows<T>(Map<String, Object?> json, T Function(Map<String, Object?>) parse) {
  final Object? rows = json['rows'];
  if (rows is! List<Object?>) throw const FormatException('report.rows must be a list');
  return <T>[
    for (final row in rows)
      if (row is Map<String, Object?>)
        parse(row)
      else
        throw const FormatException('a report row must be an object'),
  ];
}

Map<String, Object?> _map(Map<String, Object?> json, String key) {
  final Object? value = json[key];
  if (value is Map<String, Object?>) return value;
  throw FormatException('report.$key must be an object');
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('report.$key must be a non-empty string, got $value');
}

String? _optionalString(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('report.$key must be a string or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('report.$key must be an integer, got $value');
}
