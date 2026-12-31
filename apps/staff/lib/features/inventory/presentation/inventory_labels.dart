import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';

import '../domain/item.dart';
import '../domain/item_write.dart';
import '../domain/stock.dart';
import '../domain/stock_adjustment.dart';

/// The localised item kind.
String itemTypeLabel(AppLocalizations l10n, ItemType type) => switch (type) {
  ItemType.rawMaterial => l10n.inventory_typeRawMaterial,
  ItemType.consumable => l10n.inventory_typeConsumable,
  ItemType.finishedGood => l10n.inventory_typeFinishedGood,
  ItemType.tradedGood => l10n.inventory_typeTradedGood,
};

/// The localised measurement unit kind.
String unitKindLabel(AppLocalizations l10n, UnitKind kind) => switch (kind) {
  UnitKind.weight => l10n.inventory_unitKindWeight,
  UnitKind.volume => l10n.inventory_unitKindVolume,
  UnitKind.count => l10n.inventory_unitKindCount,
  UnitKind.length => l10n.inventory_unitKindLength,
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

/// The wire values offered for the tank color.
const List<String> tankColors = <String>['Red', 'White', 'Black', 'Gray'];

/// The localised tank color.
String tankColorLabel(AppLocalizations l10n, String color) => switch (color) {
  'Red' => l10n.inventory_colorRed,
  'White' => l10n.inventory_colorWhite,
  'Black' => l10n.inventory_colorBlack,
  'Gray' => l10n.inventory_colorGray,
  _ => color,
};

/// The localised tank shape.
String tankShapeLabel(AppLocalizations l10n, TankShape shape) => switch (shape) {
  TankShape.verticalCylinder => l10n.inventory_shapeVerticalCylinder,
  TankShape.horizontalCylinder => l10n.inventory_shapeHorizontalCylinder,
  TankShape.rectangular => l10n.inventory_shapeRectangular,
  TankShape.conical => l10n.inventory_shapeConical,
  TankShape.other => l10n.inventory_shapeOther,
};

/// 200 liters is one barrel; a size prints its barrel count as a short decimal.
String barrelCountLabel(int liters) {
  final String fixed = (liters / 200).toStringAsFixed(2);
  if (!fixed.contains('.')) return fixed;
  return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
}

/// `500 liters (2.5 barrels)` — the size with its barrel count.
String tankSizeLabel(AppLocalizations l10n, int liters) {
  final String barrels = barrelCountLabel(liters);
  return liters == 200
      ? l10n.inventory_tankSizeOne(liters, barrels)
      : l10n.inventory_tankSize(liters, barrels);
}

/// The sizes of one category as a single readable line.
String categorySizesLabel(AppLocalizations l10n, List<int> sizes) =>
    sizes.map((size) => tankSizeLabel(l10n, size)).join(' · ');

/// The tank shape a category names, or null when the name is custom.
TankShape? tankShapeForCategory(ItemCategory category) {
  final String name = (category.nameEn ?? category.name).toLowerCase();
  if (name.contains('cylind')) return TankShape.horizontalCylinder;
  if (name.contains('vertical')) return TankShape.verticalCylinder;
  if (name.contains('horizontal')) return TankShape.rectangular;
  if (category.name.contains('أسطواني')) {
    return category.name.contains('أفقي')
        ? TankShape.horizontalCylinder
        : category.name.contains('عمودي')
        ? TankShape.verticalCylinder
        : null;
  }
  if (category.name.contains('أفقي')) return TankShape.rectangular;
  if (category.name.contains('عمودي')) return TankShape.verticalCylinder;
  return null;
}
