import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';

import '../domain/bom.dart';
import '../domain/equipment.dart';
import '../domain/fuel_log.dart';
import '../domain/production_run.dart';

/// The label of one kind of equipment.
String equipmentTypeLabel(AppLocalizations l10n, EquipmentType type) => switch (type) {
  EquipmentType.machine => l10n.equipment_typeMachine,
  EquipmentType.generator => l10n.equipment_typeGenerator,
  EquipmentType.mold => l10n.equipment_typeMold,
  EquipmentType.vehicle => l10n.equipment_typeVehicle,
  EquipmentType.other => l10n.equipment_typeOther,
};

/// The label of one equipment state.
String equipmentStatusLabel(AppLocalizations l10n, EquipmentStatus status) => switch (status) {
  EquipmentStatus.active => l10n.equipment_statusActive,
  EquipmentStatus.maintenance => l10n.equipment_statusMaintenance,
  EquipmentStatus.retired => l10n.equipment_statusRetired,
};

BkdTone equipmentStatusTone(EquipmentStatus status) => switch (status) {
  EquipmentStatus.active => BkdTone.success,
  EquipmentStatus.maintenance => BkdTone.warning,
  EquipmentStatus.retired => BkdTone.neutral,
};

/// The label of one recipe state.
String bomStatusLabel(AppLocalizations l10n, BomStatus status) => switch (status) {
  BomStatus.draft => l10n.bom_statusDraft,
  BomStatus.active => l10n.bom_statusActive,
  BomStatus.archived => l10n.bom_statusArchived,
};

BkdTone bomStatusTone(BomStatus status) => switch (status) {
  BomStatus.draft => BkdTone.neutral,
  BomStatus.active => BkdTone.success,
  BomStatus.archived => BkdTone.warning,
};

/// The label of one run state.
String runStatusLabel(AppLocalizations l10n, RunStatus status) => switch (status) {
  RunStatus.planned => l10n.run_statusPlanned,
  RunStatus.inProgress => l10n.run_statusInProgress,
  RunStatus.completed => l10n.run_statusCompleted,
  RunStatus.cancelled => l10n.run_statusCancelled,
  RunStatus.reversed => l10n.run_statusReversed,
};

BkdTone runStatusTone(RunStatus status) => switch (status) {
  RunStatus.planned => BkdTone.neutral,
  RunStatus.inProgress => BkdTone.warning,
  RunStatus.completed => BkdTone.success,
  RunStatus.cancelled => BkdTone.neutral,
  RunStatus.reversed => BkdTone.warning,
};

/// The label of the stock posting behind a completed run.
String runInventoryLabel(AppLocalizations l10n, RunInventoryStatus status) => switch (status) {
  RunInventoryStatus.notRequired => l10n.run_inventoryNotRequired,
  RunInventoryStatus.pending => l10n.run_inventoryPending,
  RunInventoryStatus.applied => l10n.run_inventoryApplied,
  RunInventoryStatus.failed => l10n.run_inventoryFailed,
};

BkdTone runInventoryTone(RunInventoryStatus status) => switch (status) {
  RunInventoryStatus.notRequired => BkdTone.neutral,
  RunInventoryStatus.pending => BkdTone.warning,
  RunInventoryStatus.applied => BkdTone.success,
  RunInventoryStatus.failed => BkdTone.danger,
};

/// The label of a fuel record's state.
String fuelStatusLabel(AppLocalizations l10n, FuelStatus status) => switch (status) {
  FuelStatus.confirmed => l10n.fuel_statusConfirmed,
  FuelStatus.voided => l10n.fuel_statusVoided,
};

BkdTone fuelStatusTone(FuelStatus status) => switch (status) {
  FuelStatus.confirmed => BkdTone.success,
  FuelStatus.voided => BkdTone.neutral,
};
