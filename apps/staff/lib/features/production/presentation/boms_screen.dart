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
import '../application/boms_controller.dart';
import '../domain/bom.dart';
import 'production_labels.dart';

/// The recipe list of S6.2: the status chips, paging and the empty and
/// forbidden states.
class BomsScreen extends ConsumerWidget {
  const BomsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final PagedState<Bom, BomsQuery> state = ref.watch(bomsControllerProvider);
    final BomsController controller = ref.read(bomsControllerProvider.notifier);
    final bool canRead = permissions?.can(Permission.productionRead) ?? false;
    final bool canWrite = permissions?.can(Permission.productionWrite) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.production_boms)),
      floatingActionButton: canWrite
          ? FloatingActionButton.extended(
              key: const Key('bom_new'),
              onPressed: () => context.push(AppRoutes.bomNew),
              icon: const Icon(Icons.playlist_add_outlined),
              label: Text(l10n.bom_new),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BkdPagedList<Bom>(
              items: state.items,
              hasMore: state.hasMore,
              loadingMore: state.loadingMore,
              loadingFirstPage: state.loadingFirstPage,
              forbidden: state.forbidden || !canRead,
              errorMessage: state.errorMessage,
              errorSupportCode: state.failure?.correlationId,
              footerError: state.footerErrorMessage,
              filters: <BkdFilterOption>[
                for (final status in BomStatus.values)
                  BkdFilterOption(id: status.wireName, label: bomStatusLabel(l10n, status)),
              ],
              selectedFilters: <String>{if (state.query.status case final status?) status.wireName},
              onFiltersChanged: (selected) {
                final String? id = selected.firstOrNull;
                controller.applyStatus(id == null ? null : BomStatus.tryParse(id));
              },
              onRefresh: controller.refresh,
              onLoadMore: controller.loadMore,
              onRetryLoadMore: controller.loadMore,
              onRetryError: controller.refresh,
              empty: BkdEmptyState(
                title: l10n.bom_empty,
                message: l10n.bom_emptyBody,
                icon: Icons.account_tree_outlined,
              ),
              itemBuilder: (context, bom) => _BomRow(bom: bom),
            ),
          ),
        ),
      ),
    );
  }
}

final class _BomRow extends StatelessWidget {
  const _BomRow({required this.bom});

  final Bom bom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          key: Key('bom_row_${bom.bomId}'),
          title: bom.name ?? bom.itemName,
          subtitle: '${bom.itemSku} · ${l10n.bom_version} ${bom.version}',
          trailing: BkdStatusChip(
            label: bomStatusLabel(l10n, bom.status),
            tone: bomStatusTone(bom.status),
          ),
          onTap: () => context.go(AppRoutes.bom(bom.bomId)),
        ),
      ),
    );
  }
}
