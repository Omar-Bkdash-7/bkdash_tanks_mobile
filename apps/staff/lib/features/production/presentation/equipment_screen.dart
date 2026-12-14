import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../inventory/application/paged_list.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/equipment_controller.dart';
import '../domain/equipment.dart';
import 'production_labels.dart';

/// The equipment list of S6.1: one search field, the type and retired chips,
/// paging and the empty and forbidden states.
class EquipmentScreen extends ConsumerStatefulWidget {
  const EquipmentScreen({super.key});

  @override
  ConsumerState<EquipmentScreen> createState() => _EquipmentScreenState();
}

class _EquipmentScreenState extends ConsumerState<EquipmentScreen> {
  late final TextEditingController _search = TextEditingController(
    text: ref.read(equipmentControllerProvider).query.search,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final PagedState<Equipment, EquipmentQuery> state = ref.watch(equipmentControllerProvider);
    final EquipmentController controller = ref.read(equipmentControllerProvider.notifier);
    final bool canRead = permissions?.can(Permission.productionRead) ?? false;
    final bool canWrite = permissions?.can(Permission.productionWrite) ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.equipment_title),
        actions: <Widget>[
          if (canRead) ...<Widget>[
            IconButton(
              key: const Key('production_runs_button'),
              tooltip: l10n.production_runs,
              icon: const Icon(Icons.precision_manufacturing_outlined),
              onPressed: () => context.push(AppRoutes.runs),
            ),
            IconButton(
              key: const Key('production_boms_button'),
              tooltip: l10n.production_boms,
              icon: const Icon(Icons.account_tree_outlined),
              onPressed: () => context.push(AppRoutes.boms),
            ),
            IconButton(
              key: const Key('production_fuel_button'),
              tooltip: l10n.production_fuel,
              icon: const Icon(Icons.local_gas_station_outlined),
              onPressed: () => context.push(AppRoutes.fuel),
            ),
          ],
        ],
      ),
      floatingActionButton: canWrite
          ? FloatingActionButton.extended(
              key: const Key('equipment_new'),
              onPressed: () => context.push(AppRoutes.equipmentNew),
              icon: const Icon(Icons.precision_manufacturing_outlined),
              label: Text(l10n.equipment_new),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BkdPagedList<Equipment>(
              items: state.items,
              hasMore: state.hasMore,
              loadingMore: state.loadingMore,
              loadingFirstPage: state.loadingFirstPage,
              forbidden: state.forbidden || !canRead,
              errorMessage: state.errorMessage,
              errorSupportCode: state.failure?.correlationId,
              footerError: state.footerErrorMessage,
              searchController: _search,
              searchHint: l10n.equipment_searchHint,
              onSearchChanged: controller.search,
              filters: _filters(l10n),
              selectedFilters: _selected(state.query),
              onFiltersChanged: controller.applyFilters,
              onRefresh: controller.refresh,
              onLoadMore: controller.loadMore,
              onRetryLoadMore: controller.loadMore,
              onRetryError: controller.refresh,
              empty: BkdEmptyState(
                title: l10n.equipment_empty,
                message: l10n.equipment_emptyBody,
                icon: Icons.precision_manufacturing_outlined,
              ),
              itemBuilder: (context, equipment) => _EquipmentRow(equipment: equipment),
            ),
          ),
        ),
      ),
    );
  }

  List<BkdFilterOption> _filters(AppLocalizations l10n) => <BkdFilterOption>[
    for (final type in EquipmentType.values)
      BkdFilterOption(id: 'type:${type.wireName}', label: equipmentTypeLabel(l10n, type)),
    BkdFilterOption(id: 'retired', label: l10n.equipment_showRetired),
  ];

  Set<String> _selected(EquipmentQuery query) => <String>{
    if (query.type != null) 'type:${query.type!.wireName}',
    if (query.includeRetired) 'retired',
  };
}

final class _EquipmentRow extends StatelessWidget {
  const _EquipmentRow({required this.equipment});

  final Equipment equipment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          key: Key('equipment_row_${equipment.equipmentId}'),
          title: equipment.name,
          subtitle: '${equipment.code} · ${equipmentTypeLabel(l10n, equipment.type)}',
          trailing: BkdStatusChip(
            label: equipmentStatusLabel(l10n, equipment.status),
            tone: equipmentStatusTone(equipment.status),
          ),
          onTap: () => context.go(AppRoutes.equipment(equipment.equipmentId)),
        ),
      ),
    );
  }
}
