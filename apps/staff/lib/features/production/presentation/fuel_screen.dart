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
import '../application/fuel_controller.dart';
import '../domain/fuel_log.dart';
import 'production_labels.dart';

/// The fuel list of S6.4, optionally scoped to one piece of equipment.
class FuelScreen extends ConsumerStatefulWidget {
  const FuelScreen({super.key, this.equipmentId});

  final String? equipmentId;

  @override
  ConsumerState<FuelScreen> createState() => _FuelScreenState();
}

class _FuelScreenState extends ConsumerState<FuelScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(
      () => ref.read(fuelControllerProvider.notifier).scopeToEquipment(widget.equipmentId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final PagedState<FuelLog, FuelQuery> state = ref.watch(fuelControllerProvider);
    final FuelController controller = ref.read(fuelControllerProvider.notifier);
    final bool canRead = permissions?.can(Permission.productionRead) ?? false;
    final bool canWrite = permissions?.can(Permission.productionWrite) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.fuel_title)),
      floatingActionButton: canWrite
          ? FloatingActionButton.extended(
              key: const Key('fuel_new'),
              onPressed: () => context.push(AppRoutes.fuelNew),
              icon: const Icon(Icons.local_gas_station_outlined),
              label: Text(l10n.fuel_new),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BkdPagedList<FuelLog>(
              items: state.items,
              hasMore: state.hasMore,
              loadingMore: state.loadingMore,
              loadingFirstPage: state.loadingFirstPage,
              forbidden: state.forbidden || !canRead,
              errorMessage: state.errorMessage,
              errorSupportCode: state.failure?.correlationId,
              footerError: state.footerErrorMessage,
              filters: _filters(l10n),
              selectedFilters: <String>{
                if (state.query.status != null) 'status:${state.query.status!.wireName}',
              },
              onFiltersChanged: controller.applyFilters,
              onRefresh: controller.refresh,
              onLoadMore: controller.loadMore,
              onRetryLoadMore: controller.loadMore,
              onRetryError: controller.refresh,
              empty: BkdEmptyState(
                title: l10n.fuel_empty,
                message: l10n.fuel_emptyBody,
                icon: Icons.local_gas_station_outlined,
              ),
              itemBuilder: (context, log) => _FuelRow(log: log),
            ),
          ),
        ),
      ),
    );
  }

  List<BkdFilterOption> _filters(AppLocalizations l10n) => <BkdFilterOption>[
    for (final status in FuelStatus.values)
      BkdFilterOption(id: 'status:${status.wireName}', label: fuelStatusLabel(l10n, status)),
  ];
}

final class _FuelRow extends StatelessWidget {
  const _FuelRow({required this.log});

  final FuelLog log;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          key: Key('fuel_row_${log.usageId}'),
          title: '${log.fuelName} · ${log.equipmentCode ?? log.equipmentId}',
          subtitle: '${log.quantity} ${log.unitCode} · ${log.businessDate}',
          trailing: BkdStatusChip(
            label: fuelStatusLabel(l10n, log.status),
            tone: fuelStatusTone(log.status),
          ),
          onTap: () => context.go(AppRoutes.fuelLog(log.usageId)),
        ),
      ),
    );
  }
}
