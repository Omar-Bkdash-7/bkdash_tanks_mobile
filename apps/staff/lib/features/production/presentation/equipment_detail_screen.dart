import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/equipment_controller.dart';
import '../domain/equipment.dart';
import 'production_labels.dart';

/// One piece of equipment (S6.1): its master data and the edit action.
class EquipmentDetailScreen extends ConsumerWidget {
  const EquipmentDetailScreen({super.key, required this.equipmentId});

  final String equipmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<Equipment> equipment = ref.watch(equipmentProvider(equipmentId));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.equipment_title),
        actions: <Widget>[
          if (equipment case AsyncData<Equipment>(:final value))
            IconButton(
              key: const Key('equipment_edit'),
              tooltip: l10n.equipment_edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: (ref.watch(permissionsProvider)?.can(Permission.productionWrite) ?? false)
                  ? () => context.push(AppRoutes.equipmentEdit(value.equipmentId))
                  : null,
            ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (equipment) {
              AsyncData<Equipment>(:final value) => _Body(equipment: value),
              AsyncError<Equipment>(:final error) => Padding(
                padding: const EdgeInsets.all(BkdSpacing.lg),
                child: BkdAsyncView<Equipment>(
                  state: error is ForbiddenFailure
                      ? const BkdAsyncForbidden<Equipment>()
                      : BkdAsyncFailure<Equipment>(
                          error is AppFailure ? error : const UnknownFailure(),
                          onRetry: () => ref.invalidate(equipmentProvider(equipmentId)),
                        ),
                  builder: (context, value) => const SizedBox.shrink(),
                ),
              ),
              _ => const BkdSkeletonList(itemCount: 6),
            },
          ),
        ),
      ),
    );
  }
}

final class _Body extends StatelessWidget {
  const _Body({required this.equipment});

  final Equipment equipment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                    child: Text(equipment.name, style: Theme.of(context).textTheme.titleMedium),
                  ),
                  BkdStatusChip(
                    label: equipmentStatusLabel(l10n, equipment.status),
                    tone: equipmentStatusTone(equipment.status),
                  ),
                ],
              ),
              const SizedBox(height: BkdSpacing.sm),
              BkdKeyValueRow(label: l10n.equipment_code, value: equipment.code),
              BkdKeyValueRow(
                label: l10n.equipment_type,
                value: equipmentTypeLabel(l10n, equipment.type),
              ),
              BkdKeyValueRow(
                label: l10n.equipment_status,
                value: equipmentStatusLabel(l10n, equipment.status),
              ),
              if (equipment.defaultFuelItemId != null)
                BkdKeyValueRow(label: l10n.equipment_defaultFuel, value: l10n.equipment_fuelSet),
              if (equipment.notes case final String notes)
                BkdKeyValueRow(label: l10n.equipment_notes, value: notes),
            ],
          ),
        ),
      ],
    );
  }
}
