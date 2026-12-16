/// The fuel records of S6.4.
library;

import 'package:bkdash_core/bkdash_core.dart';

import 'production_run.dart';

/// A fuel record is confirmed, or voided with a reason.
enum FuelStatus {
  confirmed('CONFIRMED'),
  voided('VOIDED');

  const FuelStatus(this.wireName);

  final String wireName;

  static FuelStatus parse(Object? value) {
    for (final status in FuelStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown fuel status: $value');
  }
}

/// One fuel record: its equipment, item, quantity and the stock posting.
final class FuelLog {
  const FuelLog({
    required this.usageId,
    required this.equipmentId,
    required this.equipmentCode,
    required this.fuelItemId,
    required this.fuelSku,
    required this.fuelName,
    required this.unitCode,
    required this.quantity,
    required this.businessDate,
    required this.runId,
    required this.hoursRun,
    required this.status,
    required this.inventoryStatus,
    required this.unitCostBase,
    required this.totalCostBase,
    required this.note,
    required this.voidedAt,
    required this.voidedBy,
    required this.voidReason,
  });

  factory FuelLog.fromJson(Map<String, Object?> json) {
    return FuelLog(
      usageId: _string(json, 'usageId'),
      equipmentId: _string(json, 'equipmentId'),
      equipmentCode: _optionalString(json, 'equipmentCode'),
      fuelItemId: _string(json, 'fuelItemId'),
      fuelSku: _string(json, 'fuelSku'),
      fuelName: _string(json, 'fuelName'),
      unitCode: _string(json, 'unitCode'),
      quantity: _string(json, 'quantity'),
      businessDate: _string(json, 'businessDate'),
      runId: _optionalString(json, 'runId'),
      hoursRun: _optionalString(json, 'hoursRun'),
      status: FuelStatus.parse(json['status']),
      inventoryStatus: RunInventoryStatus.parse(json['inventoryStatus']),
      unitCostBase: _optionalString(json, 'unitCostBase'),
      totalCostBase: _optionalString(json, 'totalCostBase'),
      note: _optionalString(json, 'note'),
      voidedAt: _optionalString(json, 'voidedAt'),
      voidedBy: _optionalString(json, 'voidedBy'),
      voidReason: _optionalString(json, 'voidReason'),
    );
  }

  final String usageId;
  final String equipmentId;

  /// The equipment code is nullable in the contract (a deleted/renamed
  /// reference can drop it), so the UI falls back to the id.
  final String? equipmentCode;
  final String fuelItemId;
  final String fuelSku;
  final String fuelName;
  final String unitCode;
  final String quantity;
  final String businessDate;
  final String? runId;
  final String? hoursRun;
  final FuelStatus status;
  final RunInventoryStatus inventoryStatus;
  final String? unitCostBase;
  final String? totalCostBase;
  final String? note;
  final String? voidedAt;
  final String? voidedBy;
  final String? voidReason;

  bool get isVoid => status == FuelStatus.voided;
}

/// One page of fuel records.
final class FuelPage {
  const FuelPage({
    required this.logs,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory FuelPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['logs'];
    if (rows is! List<Object?>) {
      throw const FormatException('fuel rows must be a list');
    }
    return FuelPage(
      logs: <FuelLog>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            FuelLog.fromJson(row)
          else
            throw const FormatException('a fuel row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<FuelLog> logs;
  final int total;
  final int limit;
  final int offset;
}

/// The body of `POST /v1/fuel-usage`.
final class FuelWrite {
  const FuelWrite({
    required this.equipmentId,
    required this.fuelItemId,
    required this.quantity,
    required this.businessDate,
    this.runId,
    this.hoursRun,
    this.note,
  });

  final String equipmentId;
  final String fuelItemId;
  final String quantity;
  final BusinessDate businessDate;
  final String? runId;
  final String? hoursRun;
  final String? note;

  /// The contract's quantity shape: a non-negative decimal, at most 3 places.
  /// Zero is server-legal; the form refuses it because a zero log is noise.
  static final RegExp quantityPattern = RegExp(r'^\d{1,15}(\.\d{1,3})?$');

  /// `hoursRun` is dec(6,2): at most 4 integer digits and 2 fraction digits.
  static final RegExp hoursPattern = RegExp(r'^\d{1,4}(\.\d{1,2})?$');

  static const int noteMaxLength = 4000;

  Map<String, Object?> toJson() {
    final String? trimmedRunId = runId?.trim();
    final String? trimmedHours = hoursRun?.trim();
    final String? trimmedNote = note?.trim();
    return <String, Object?>{
      'equipmentId': equipmentId.trim(),
      'fuelItemId': fuelItemId.trim(),
      'quantity': quantity.trim(),
      'businessDate': businessDate.iso8601,
      'runId': ?(trimmedRunId == null || trimmedRunId.isEmpty ? null : trimmedRunId),
      'hoursRun': ?(trimmedHours == null || trimmedHours.isEmpty ? null : trimmedHours),
      'note': ?(trimmedNote == null || trimmedNote.isEmpty ? null : trimmedNote),
    };
  }
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('fuel.$key must be a non-empty string, got $value');
}

String? _optionalString(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('fuel.$key must be a string or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('fuel.$key must be an integer, got $value');
}
