/// The production runs of S6.3: plan, start, complete, cancel, resend and
/// reverse.
library;

import 'package:bkdash_core/bkdash_core.dart';

/// The state machine of a run.
enum RunStatus {
  planned('PLANNED'),
  inProgress('IN_PROGRESS'),
  completed('COMPLETED'),
  cancelled('CANCELLED'),
  reversed('REVERSED');

  const RunStatus(this.wireName);

  final String wireName;

  static RunStatus? tryParse(Object? value) {
    for (final status in RunStatus.values) {
      if (status.wireName == value) return status;
    }
    return null;
  }

  static RunStatus parse(Object? value) {
    final RunStatus? status = tryParse(value);
    if (status == null) throw FormatException('unknown run status: $value');
    return status;
  }
}

/// Whether the stock behind a completed run moved.
enum RunInventoryStatus {
  notRequired('NOT_REQUIRED'),
  pending('PENDING'),
  applied('APPLIED'),
  failed('FAILED');

  const RunInventoryStatus(this.wireName);

  final String wireName;

  static RunInventoryStatus? tryParse(Object? value) {
    for (final status in RunInventoryStatus.values) {
      if (status.wireName == value) return status;
    }
    return null;
  }

  static RunInventoryStatus parse(Object? value) {
    final RunInventoryStatus? status = tryParse(value);
    if (status == null) throw FormatException('unknown inventory status: $value');
    return status;
  }
}

/// One finished item a run makes.
final class RunOutput {
  const RunOutput({
    required this.lineId,
    required this.lineNo,
    required this.itemId,
    required this.itemSku,
    required this.itemName,
    required this.unitCode,
    required this.bomId,
    required this.goodQty,
    required this.rejectQty,
    required this.allocationWeight,
    required this.unitCostBase,
    required this.totalCostBase,
  });

  factory RunOutput.fromJson(Map<String, Object?> json) {
    return RunOutput(
      lineId: _string(json, 'lineId'),
      lineNo: _int(json, 'lineNo'),
      itemId: _string(json, 'itemId'),
      itemSku: _string(json, 'itemSku'),
      itemName: _string(json, 'itemName'),
      unitCode: _string(json, 'unitCode'),
      bomId: _optionalString(json, 'bomId'),
      goodQty: _string(json, 'goodQty'),
      rejectQty: _string(json, 'rejectQty'),
      allocationWeight: _optionalString(json, 'allocationWeight'),
      unitCostBase: _optionalString(json, 'unitCostBase'),
      totalCostBase: _optionalString(json, 'totalCostBase'),
    );
  }

  final String lineId;
  final int lineNo;
  final String itemId;
  final String itemSku;
  final String itemName;
  final String unitCode;
  final String? bomId;
  final String goodQty;
  final String rejectQty;
  final String? allocationWeight;
  final String? unitCostBase;
  final String? totalCostBase;

  /// The quantity the run planned to make, before completion. The server fills
  /// `goodQty` from the plan, so the detail reads the same field.
  bool get hasBom => bomId != null;
}

/// One component a run consumes, planned from the recipe and counted on
/// completion.
final class RunMaterial {
  const RunMaterial({
    required this.lineId,
    required this.materialItemId,
    required this.materialSku,
    required this.materialName,
    required this.unitCode,
    required this.plannedQty,
    required this.actualQty,
    required this.unitCostBase,
    required this.totalCostBase,
  });

  factory RunMaterial.fromJson(Map<String, Object?> json) {
    return RunMaterial(
      lineId: _string(json, 'lineId'),
      materialItemId: _string(json, 'materialItemId'),
      materialSku: _string(json, 'materialSku'),
      materialName: _string(json, 'materialName'),
      unitCode: _string(json, 'unitCode'),
      plannedQty: _optionalString(json, 'plannedQty'),
      actualQty: _string(json, 'actualQty'),
      unitCostBase: _optionalString(json, 'unitCostBase'),
      totalCostBase: _optionalString(json, 'totalCostBase'),
    );
  }

  final String lineId;
  final String materialItemId;
  final String materialSku;
  final String materialName;
  final String unitCode;
  final String? plannedQty;
  final String actualQty;
  final String? unitCostBase;
  final String? totalCostBase;
}

/// One run: the list row and the detail snapshot are the same shape.
final class ProductionRun {
  const ProductionRun({
    required this.runId,
    required this.runNo,
    required this.status,
    required this.inventoryStatus,
    required this.inventoryError,
    required this.equipmentId,
    required this.shift,
    required this.plannedDate,
    required this.businessDate,
    required this.startedAt,
    required this.completedAt,
    required this.salesOrderId,
    required this.materialCostBase,
    required this.extraCostBase,
    required this.totalCostBase,
    required this.note,
    required this.version,
    required this.cancelledAt,
    required this.cancelledBy,
    required this.cancelReason,
    required this.outputs,
    required this.materials,
  });

  factory ProductionRun.fromJson(Map<String, Object?> json) {
    final Object? outputs = json['outputs'];
    final Object? materials = json['materials'];
    if (outputs is! List<Object?> || materials is! List<Object?>) {
      throw const FormatException('run.outputs and run.materials must be lists');
    }
    return ProductionRun(
      runId: _string(json, 'runId'),
      runNo: _string(json, 'runNo'),
      status: RunStatus.parse(json['status']),
      inventoryStatus: RunInventoryStatus.parse(json['inventoryStatus']),
      inventoryError: _optionalString(json, 'inventoryError'),
      equipmentId: _optionalString(json, 'equipmentId'),
      shift: _optionalString(json, 'shift'),
      plannedDate: _optionalString(json, 'plannedDate'),
      businessDate: _optionalString(json, 'businessDate'),
      startedAt: _optionalString(json, 'startedAt'),
      completedAt: _optionalString(json, 'completedAt'),
      salesOrderId: _optionalString(json, 'salesOrderId'),
      materialCostBase: _optionalString(json, 'materialCostBase'),
      extraCostBase: _string(json, 'extraCostBase'),
      totalCostBase: _optionalString(json, 'totalCostBase'),
      note: _optionalString(json, 'note'),
      version: _int(json, 'version'),
      cancelledAt: _optionalString(json, 'cancelledAt'),
      cancelledBy: _optionalString(json, 'cancelledBy'),
      cancelReason: _optionalString(json, 'cancelReason'),
      outputs: <RunOutput>[
        for (final row in outputs)
          if (row is Map<String, Object?>)
            RunOutput.fromJson(row)
          else
            throw const FormatException('a run output must be an object'),
      ],
      materials: <RunMaterial>[
        for (final row in materials)
          if (row is Map<String, Object?>)
            RunMaterial.fromJson(row)
          else
            throw const FormatException('a run material must be an object'),
      ],
    );
  }

  final String runId;
  final String runNo;
  final RunStatus status;
  final RunInventoryStatus inventoryStatus;

  /// The saga's own reason for a `FAILED` stock posting.
  final String? inventoryError;
  final String? equipmentId;
  final String? shift;
  final String? plannedDate;
  final String? businessDate;
  final String? startedAt;
  final String? completedAt;
  final String? salesOrderId;
  final String? materialCostBase;
  final String extraCostBase;
  final String? totalCostBase;
  final String? note;
  final int version;
  final String? cancelledAt;
  final String? cancelledBy;
  final String? cancelReason;
  final List<RunOutput> outputs;
  final List<RunMaterial> materials;

  bool get canEdit => status == RunStatus.planned || status == RunStatus.inProgress;
  bool get canStart => status == RunStatus.planned;
  bool get canComplete => status == RunStatus.planned || status == RunStatus.inProgress;
  bool get canCancel => canComplete;
  bool get canResend =>
      status == RunStatus.completed && inventoryStatus == RunInventoryStatus.failed;
  bool get canReverse =>
      status == RunStatus.completed && inventoryStatus == RunInventoryStatus.applied;
}

/// One page of runs.
final class RunPage {
  const RunPage({
    required this.runs,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory RunPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['runs'];
    if (rows is! List<Object?>) {
      throw const FormatException('runs must be a list');
    }
    return RunPage(
      runs: <ProductionRun>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            ProductionRun.fromJson(row)
          else
            throw const FormatException('a run row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<ProductionRun> runs;
  final int total;
  final int limit;
  final int offset;
}

/// One output of a run.
///
/// The gateway's `runOutputInputSchema` requires a recipe uuid and rejects an
/// explicit `null`, so this body can only describe an output that has one. A
/// run whose output lost its recipe is sent without an `outputs` array; see
/// [RunActuals].
final class RunOutputInput {
  const RunOutputInput({required this.bomId, required this.goodQty, this.rejectQty});

  /// The contract's quantity shape: a positive decimal, at most 3 fraction
  /// digits.
  static final RegExp quantityPattern = RegExp(r'^\d{1,15}(\.\d{1,3})?$');

  final String bomId;
  final String goodQty;
  final String? rejectQty;

  Map<String, Object?> toJson() => <String, Object?>{
    'bomId': bomId,
    'goodQty': goodQty,
    if (rejectQty != null) 'rejectQty': rejectQty,
  };
}

/// One counted component of a run.
final class RunMaterialInput {
  const RunMaterialInput({required this.materialItemId, required this.actualQty});

  final String materialItemId;
  final String actualQty;

  Map<String, Object?> toJson() => <String, Object?>{
    'materialItemId': materialItemId,
    'actualQty': actualQty,
  };
}

/// The plan of a new run.
final class RunPlan {
  const RunPlan({
    this.equipmentId,
    this.shift,
    this.plannedDate,
    this.businessDate,
    this.salesOrderId,
    this.note,
    required this.outputs,
    this.materials,
  });

  final String? equipmentId;
  final String? shift;
  final BusinessDate? plannedDate;
  final BusinessDate? businessDate;
  final String? salesOrderId;
  final String? note;
  final List<RunOutputInput> outputs;
  final List<RunMaterialInput>? materials;

  Map<String, Object?> toJson() {
    final String? trimmedShift = shift?.trim();
    final String? trimmedNote = note?.trim();
    return <String, Object?>{
      'equipmentId': ?equipmentId,
      'shift': ?(trimmedShift == null || trimmedShift.isEmpty ? null : trimmedShift),
      'plannedDate': ?plannedDate?.iso8601,
      'businessDate': ?businessDate?.iso8601,
      'salesOrderId': ?salesOrderId,
      'note': ?(trimmedNote == null || trimmedNote.isEmpty ? null : trimmedNote),
      'outputs': <Map<String, Object?>>[for (final output in outputs) output.toJson()],
      if (materials != null)
        'materials': <Map<String, Object?>>[for (final line in materials!) line.toJson()],
    };
  }
}

/// The counted actuals of an existing run, sent before completion.
///
/// [outputs] is null when the run has an output without a recipe. The update
/// replaces the outputs wholesale and the contract cannot describe a
/// recipe-less output, so the key is omitted instead of sending a partial
/// list that would drop the other outputs. The materials still travel.
final class RunActuals {
  const RunActuals({
    required this.outputs,
    required this.materials,
    required this.expectedVersion,
    this.businessDate,
  });

  final List<RunOutputInput>? outputs;
  final List<RunMaterialInput> materials;
  final int expectedVersion;
  final BusinessDate? businessDate;

  Map<String, Object?> toJson() {
    final List<RunOutputInput>? described = outputs == null || outputs!.isEmpty ? null : outputs;
    return <String, Object?>{
      'outputs': ?described?.map((output) => output.toJson()).toList(),
      'materials': <Map<String, Object?>>[for (final line in materials) line.toJson()],
      'businessDate': ?businessDate?.iso8601,
      'expectedVersion': expectedVersion,
    };
  }
}

/// The completion call after the actuals are stored.
final class RunCompletion {
  const RunCompletion({this.businessDate, this.expectedVersion});

  final BusinessDate? businessDate;
  final int? expectedVersion;

  Map<String, Object?> toJson() => <String, Object?>{
    'businessDate': ?businessDate?.iso8601,
    'expectedVersion': ?expectedVersion,
  };
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('run.$key must be a non-empty string, got $value');
}

String? _optionalString(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('run.$key must be a string or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('run.$key must be an integer, got $value');
}
