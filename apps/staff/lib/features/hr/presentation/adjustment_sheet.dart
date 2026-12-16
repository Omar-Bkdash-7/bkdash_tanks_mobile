import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../permissions/application/permissions_controller.dart';
import '../../sales/presentation/amount_text.dart';
import '../application/adjustments_controller.dart';
import '../domain/wage_adjustment.dart';
import 'hr_labels.dart';

/// Opens the detail sheet of one wage adjustment.
Future<void> showAdjustmentSheet(
  BuildContext context, {
  required WageAdjustment adjustment,
  String? workerName,
}) {
  return showBkdBottomSheet<void>(
    context: context,
    builder: (context) => _AdjustmentSheet(adjustment: adjustment, workerName: workerName),
  );
}

final class _AdjustmentSheet extends ConsumerStatefulWidget {
  const _AdjustmentSheet({required this.adjustment, this.workerName});

  final WageAdjustment adjustment;
  final String? workerName;

  @override
  ConsumerState<_AdjustmentSheet> createState() => _AdjustmentSheetState();
}

class _AdjustmentSheetState extends ConsumerState<_AdjustmentSheet> {
  static const Set<String> _staleVoidCodes = <String>{
    'already_voided',
    'already_applied',
    'partially_recovered',
    'not_found',
  };

  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final WageAdjustment adjustment = widget.adjustment;
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.hrWrite) ?? false;
    final bool canVoid = canWrite && adjustment.status == WageAdjustmentStatus.active;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: ListView(
          key: Key('adjustment_sheet_${adjustment.adjustmentId}'),
          shrinkWrap: true,
          padding: const EdgeInsets.all(BkdSpacing.md),
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: BkdSectionHeader(title: l10n.adjustments_detail)),
                BkdStatusChip(
                  label: adjustmentStatusLabel(l10n, adjustment.status),
                  tone: adjustmentStatusTone(adjustment.status),
                ),
              ],
            ),
            const SizedBox(height: BkdSpacing.sm),
            BkdCard(
              child: Column(
                children: <Widget>[
                  BkdKeyValueRow(
                    label: l10n.adjustments_worker,
                    value: widget.workerName ?? adjustment.workerId,
                  ),
                  BkdKeyValueRow(
                    label: l10n.adjustments_kind,
                    value: adjustmentKindLabel(l10n, adjustment.kind),
                  ),
                  BkdKeyValueRow(
                    label: l10n.adjustments_amount,
                    value: formatAmountWithCurrency(ref, adjustment.amount, adjustment.currency),
                    emphasized: true,
                  ),
                  BkdKeyValueRow(label: l10n.adjustments_fxRate, value: adjustment.fxRate),
                  BkdKeyValueRow(
                    label: l10n.adjustments_businessDate,
                    value: adjustment.businessDate.iso8601,
                  ),
                  if (adjustment.method case final WagePaymentMethod method)
                    BkdKeyValueRow(
                      label: l10n.adjustments_method,
                      value: paymentMethodLabel(l10n, method),
                    ),
                  if (adjustment.accountId case final String accountId)
                    BkdKeyValueRow(label: l10n.adjustments_account, value: accountId),
                  if (adjustment.reason case final String reason)
                    BkdKeyValueRow(label: l10n.adjustments_reason, value: reason),
                  if (adjustment.voidReason case final String voidReason)
                    BkdKeyValueRow(label: l10n.adjustments_voidReason, value: voidReason),
                ],
              ),
            ),
            if (adjustment.status == WageAdjustmentStatus.applied) ...<Widget>[
              const SizedBox(height: BkdSpacing.sm),
              Text(l10n.adjustments_appliedHint),
            ],
            if (adjustment.status == WageAdjustmentStatus.voided) ...<Widget>[
              const SizedBox(height: BkdSpacing.sm),
              Text(l10n.adjustments_voidedHint),
            ],
            if (canVoid) ...<Widget>[
              const SizedBox(height: BkdSpacing.lg),
              BkdButton(
                key: const Key('adjustment_void'),
                label: l10n.adjustments_void,
                icon: Icons.undo_outlined,
                variant: BkdButtonVariant.destructive,
                expand: true,
                loading: _busy,
                onPressed: _busy ? null : _void,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _void() async {
    final l10n = AppLocalizations.of(context);
    final String? reason = await showBkdReasonDialog(
      context: context,
      title: l10n.adjustments_voidTitle,
      message: l10n.adjustments_voidBody,
      confirmLabel: l10n.adjustments_void,
    );
    if (reason == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final BkdIdempotentIntent intent = BkdIdempotentIntent();
      await intent.run((key) {
        return ref
            .read(wageAdjustmentWritesProvider)
            .voidAdjustment(widget.adjustment.adjustmentId, reason: reason, idempotencyKey: key);
      });
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.adjustments_voided);
      Navigator.of(context).pop();
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false),
      );
      final bool stale =
          failure is BusinessFailure && _staleVoidCodes.contains(failure.businessCode);
      if (stale) {
        unawaited(ref.read(adjustmentsControllerProvider.notifier).refresh());
        Navigator.of(context).pop();
      } else {
        setState(() => _busy = false);
      }
    }
  }
}
