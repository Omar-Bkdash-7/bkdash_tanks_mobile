import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/price_lists_controller.dart';
import '../domain/price_list.dart';
import 'price_list_form_sheet.dart';

/// The price lists of design/03 (S2.3): search, the inactive switch and paging.
class PriceListsScreen extends ConsumerStatefulWidget {
  const PriceListsScreen({super.key});

  @override
  ConsumerState<PriceListsScreen> createState() => _PriceListsScreenState();
}

class _PriceListsScreenState extends ConsumerState<PriceListsScreen> {
  late final TextEditingController _search = TextEditingController(
    text: ref.read(priceListsControllerProvider).query.search,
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
    final PriceListsState state = ref.watch(priceListsControllerProvider);
    final PriceListsController controller = ref.read(priceListsControllerProvider.notifier);
    final bool canWrite = permissions?.can(Permission.salesWrite) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.priceLists_title)),
      floatingActionButton: canWrite
          ? FloatingActionButton.extended(
              key: const Key('price_list_new'),
              onPressed: () async {
                final String? id = await showPriceListFormSheet(context, ref);
                if (id != null && context.mounted) {
                  unawaited(context.push(AppRoutes.priceList(id)));
                }
              },
              icon: const Icon(Icons.playlist_add),
              label: Text(l10n.priceLists_new),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BkdPagedList<PriceList>(
              items: state.items,
              hasMore: state.hasMore,
              loadingMore: state.loadingMore,
              loadingFirstPage: state.loadingFirstPage,
              forbidden:
                  state.forbidden || permissions == null || !permissions.can(Permission.salesRead),
              errorMessage: state.errorMessage,
              errorSupportCode: state.failure?.correlationId,
              footerError: state.footerErrorMessage,
              searchController: _search,
              searchHint: l10n.priceLists_searchHint,
              onSearchChanged: controller.search,
              filters: <BkdFilterOption>[
                BkdFilterOption(id: 'inactive', label: l10n.priceLists_inactive),
              ],
              selectedFilters: <String>{if (state.query.includeInactive) 'inactive'},
              onFiltersChanged: (ids) => controller.setIncludeInactive(ids.contains('inactive')),
              onRefresh: controller.refresh,
              onLoadMore: controller.loadMore,
              onRetryLoadMore: controller.loadMore,
              onRetryError: controller.refresh,
              empty: BkdEmptyState(
                title: l10n.priceLists_empty,
                message: l10n.priceLists_emptyBody,
                icon: Icons.price_change_outlined,
              ),
              itemBuilder: (context, list) => _PriceListRow(list: list),
            ),
          ),
        ),
      ),
    );
  }
}

final class _PriceListRow extends StatelessWidget {
  const _PriceListRow({required this.list});

  final PriceList list;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          title: list.name,
          subtitle: list.code,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (list.isDefault) BkdStatusChip(label: l10n.priceLists_default, tone: BkdTone.info),
              const SizedBox(width: BkdSpacing.xxs),
              BkdStatusChip(
                label: list.isActive ? l10n.priceLists_active : l10n.priceLists_inactive,
                tone: list.isActive ? BkdTone.success : BkdTone.neutral,
              ),
            ],
          ),
          onTap: () => context.go(AppRoutes.priceList(list.priceListId)),
        ),
      ),
    );
  }
}
