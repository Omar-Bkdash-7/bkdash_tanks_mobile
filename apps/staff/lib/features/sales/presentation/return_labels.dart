import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';

import '../domain/sales_return.dart';

/// The localised return status.
String returnStatusLabel(AppLocalizations l10n, ReturnStatus status) => switch (status) {
  ReturnStatus.draft => l10n.returns_statusDraft,
  ReturnStatus.confirmed => l10n.returns_statusConfirmed,
  ReturnStatus.cancelled => l10n.returns_statusCancelled,
};

/// The chip tone of a return status.
BkdTone returnStatusTone(ReturnStatus status) => switch (status) {
  ReturnStatus.draft => BkdTone.neutral,
  ReturnStatus.confirmed => BkdTone.success,
  ReturnStatus.cancelled => BkdTone.danger,
};

/// The localised stock state of a return; `FAILED` reads as the retryable
/// danger state of design/03.
String returnInventoryLabel(AppLocalizations l10n, ReturnInventoryStatus status) =>
    switch (status) {
      ReturnInventoryStatus.notRequired => l10n.returns_inventoryNotRequired,
      ReturnInventoryStatus.pending => l10n.returns_inventoryPending,
      ReturnInventoryStatus.applied => l10n.returns_inventoryApplied,
      ReturnInventoryStatus.failed => l10n.returns_inventoryFailed,
    };

/// The chip tone of the stock state.
BkdTone returnInventoryTone(ReturnInventoryStatus status) => switch (status) {
  ReturnInventoryStatus.notRequired => BkdTone.neutral,
  ReturnInventoryStatus.pending => BkdTone.processing,
  ReturnInventoryStatus.applied => BkdTone.success,
  ReturnInventoryStatus.failed => BkdTone.danger,
};

/// The localised line condition.
String returnConditionLabel(AppLocalizations l10n, ReturnCondition condition) =>
    switch (condition) {
      ReturnCondition.restock => l10n.returns_conditionRestock,
      ReturnCondition.scrap => l10n.returns_conditionScrap,
    };
