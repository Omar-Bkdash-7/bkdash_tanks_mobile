import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';

import '../domain/item.dart';
import '../domain/stock.dart';
import '../domain/stock_adjustment.dart';

/// The localised item kind.
String itemTypeLabel(AppLocalizations l10n, ItemType type) => switch (type) {
  ItemType.rawMaterial => l10n.inventory_typeRawMaterial,
  ItemType.consumable => l10n.inventory_typeConsumable,
  ItemType.finishedGood => l10n.inventory_typeFinishedGood,
  ItemType.tradedGood => l10n.inventory_typeTradedGood,
};

/// The localised movement kind.
String movementTypeLabel(AppLocalizations l10n, MovementType type) => switch (type) {
  MovementType.opening => l10n.inventory_movementOpening,
  MovementType.purchase => l10n.inventory_movementPurchase,
  MovementType.productionConsume => l10n.inventory_movementProductionConsume,
  MovementType.productionOutput => l10n.inventory_movementProductionOutput,
  MovementType.fuelConsumption => l10n.inventory_movementFuel,
  MovementType.sale => l10n.inventory_movementSale,
  MovementType.saleReturn => l10n.inventory_movementSaleReturn,
  MovementType.adjustment => l10n.inventory_movementAdjustment,
};

/// The document an adjustment kind names.
String adjustmentTypeLabel(AppLocalizations l10n, AdjustmentType type) => switch (type) {
  AdjustmentType.opening => l10n.inventory_adjustmentTypeOpening,
  AdjustmentType.stocktake => l10n.inventory_adjustmentTypeStocktake,
  AdjustmentType.manual => l10n.inventory_adjustmentTypeManual,
};

/// The localised adjustment status.
String adjustmentStatusLabel(AppLocalizations l10n, AdjustmentStatus status) => switch (status) {
  AdjustmentStatus.draft => l10n.inventory_adjustmentStatusDraft,
  AdjustmentStatus.confirmed => l10n.inventory_adjustmentStatusConfirmed,
  AdjustmentStatus.cancelled => l10n.inventory_adjustmentStatusCancelled,
};

/// The chip tone of an adjustment status.
BkdTone adjustmentStatusTone(AdjustmentStatus status) => switch (status) {
  AdjustmentStatus.draft => BkdTone.neutral,
  AdjustmentStatus.confirmed => BkdTone.success,
  AdjustmentStatus.cancelled => BkdTone.danger,
};

/// The shared document status a chip understands.
BkdDocumentStatus adjustmentDocumentStatus(AdjustmentStatus status) => switch (status) {
  AdjustmentStatus.draft => BkdDocumentStatus.draft,
  AdjustmentStatus.confirmed => BkdDocumentStatus.completed,
  AdjustmentStatus.cancelled => BkdDocumentStatus.cancelled,
};
