import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../permissions/application/permissions_controller.dart';
import '../../sales/presentation/amount_text.dart';
import '../application/fuel_controller.dart';
import '../domain/fuel_log.dart';
import 'production_labels.dart';

/// One fuel record (S6.4): its quantity, its stock posting and the void with a
/// reason.
class FuelDetailScreen extends ConsumerWidget {
  const FuelDetailScreen({super.key, required this.usageId});

  final String usageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<FuelLog> log = ref.watch(fuelProvider(usageId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.fuel_title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (log) {
              AsyncData<FuelLog>(:final value) => _Body(log: value),
              AsyncError<FuelLog>(:final error) => Padding(
                padding: const EdgeInsets.all(BkdSpacing.lg),
                child: BkdAsyncView<FuelLog>(
                  state: error is ForbiddenFailure
                      ? const BkdAsyncForbidden<FuelLog>()
                      : BkdAsyncFailure<FuelLog>(
                          error is AppFailure ? error : const UnknownFailure(),
                          onRetry: () => ref.invalidate(fuelProvider(usageId)),
                        ),
                  builder: (context, value) => const SizedBox.shrink(),
                ),
              ),
              _ => const BkdSkeletonList(itemCount: 5),
            },
          ),
        ),
      ),
    );
  }
}

final class _Body extends ConsumerStatefulWidget {
  const _Body({required this.log});

  final FuelLog log;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  final BkdIdempotentIntent _voidIntent = BkdIdempotentIntent();
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final FuelLog log = widget.log;
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.productionWrite) ?? false;
    final bool canSeeCosts = permissions?.can(Permission.costsRead) ?? false;

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        BkdCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(log.fuelName, style: Theme.of(context).textTheme.titleMedium),
                  ),
                  BkdStatusChip(
                    label: fuelStatusLabel(l10n, log.status),
                    tone: fuelStatusTone(log.status),
                  ),
                ],
              ),
              const SizedBox(height: BkdSpacing.sm),
              BkdKeyValueRow(
                label: l10n.run_equipment,
                value: log.equipmentCode ?? log.equipmentId,
              ),
              BkdKeyValueRow(label: l10n.fuel_quantity, value: '${log.quantity} ${log.unitCode}'),
              BkdKeyValueRow(label: l10n.fuel_date, value: log.businessDate),
              if (log.hoursRun case final String hours)
                BkdKeyValueRow(label: l10n.fuel_hours, value: hours),
              BkdKeyValueRow(
                label: l10n.run_inventory,
                value: runInventoryLabel(l10n, log.inventoryStatus),
              ),
              if (canSeeCosts) ...<Widget>[
                BkdKeyValueRow(
                  label: l10n.run_totalCost,
                  value: formatBaseAmount(ref, log.totalCostBase),
                ),
                BkdKeyValueRow(
                  label: l10n.fuel_unitCost,
                  value: formatBaseAmount(ref, log.unitCostBase),
                ),
              ],
              if (log.note case final String note)
                BkdKeyValueRow(label: l10n.fuel_note, value: note),
              if (log.voidReason case final String reason)
                BkdKeyValueRow(label: l10n.fuel_voidReason, value: reason),
            ],
          ),
        ),
        if (canWrite && !log.isVoid) ...<Widget>[
          const SizedBox(height: BkdSpacing.lg),
          BkdButton(
            key: const Key('fuel_void'),
            label: l10n.fuel_void,
            icon: Icons.block_outlined,
            variant: BkdButtonVariant.destructive,
            expand: true,
            onPressed: _busy ? null : _void,
          ),
        ],
      ],
    );
  }

  /// Voiding is idempotent on the server; the reason is required here because
  /// the stock history will show it.
  Future<void> _void() async {
    final l10n = AppLocalizations.of(context);
    final String? reason = await showBkdReasonDialog(
      context: context,
      title: l10n.fuel_void,
      message: l10n.fuel_voidBody,
      confirmLabel: l10n.fuel_void,
      hintText: l10n.fuel_reasonHint,
    );
    if (reason == null || !mounted) return;

    setState(() => _busy = true);
    try {
      await _voidIntent.run<void>((key) async {
        await ref
            .read(fuelWritesProvider)
            .voidUsage(widget.log.usageId, reason: reason, idempotencyKey: key);
      });
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.fuel_voided);
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false),
      );
    } on Object {
      if (!mounted) return;
      BkdSnackBars.error(context, l10n.error_unexpected);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
