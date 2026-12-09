import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/customers_controller.dart';
import '../domain/customer.dart';
import 'customer_labels.dart';

/// The customers list of design/03 (S2.1): one search field, the status and
/// type chips, paging, and the empty and forbidden states.
///
/// The screen owns only the search text field; the filters and the pages live
/// in [CustomersController], so a chip and a new search cannot race each other.
class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  late final TextEditingController _search = TextEditingController(
    text: ref.read(customersControllerProvider).query.search,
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
    final CustomersState state = ref.watch(customersControllerProvider);
    final CustomersController controller = ref.read(customersControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.customers_title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BkdPagedList<Customer>(
              items: state.items,
              hasMore: state.hasMore,
              loadingMore: state.loadingMore,
              loadingFirstPage: state.loadingFirstPage,
              forbidden:
                  state.forbidden || permissions == null || !permissions.can(Permission.salesRead),
              errorMessage: state.errorMessage,
              searchController: _search,
              searchHint: l10n.customers_searchHint,
              onSearchChanged: controller.search,
              filters: _filters(l10n),
              selectedFilters: _selected(state.query),
              onFiltersChanged: controller.applyFilters,
              onRefresh: controller.refresh,
              onLoadMore: controller.loadMore,
              onRetryError: controller.refresh,
              empty: BkdEmptyState(
                title: l10n.customers_empty,
                message: l10n.customers_emptyBody,
                icon: Icons.people_outline,
              ),
              itemBuilder: (context, customer) => _CustomerRow(customer: customer),
            ),
          ),
        ),
      ),
    );
  }

  List<BkdFilterOption> _filters(AppLocalizations l10n) => <BkdFilterOption>[
    BkdFilterOption(id: 'status:ACTIVE', label: l10n.customers_statusActive),
    BkdFilterOption(id: 'status:PENDING_APPROVAL', label: l10n.customers_statusPending),
    BkdFilterOption(id: 'status:BLOCKED', label: l10n.customers_statusBlocked),
    BkdFilterOption(id: 'type:WHOLESALE', label: l10n.customers_typeWholesale),
    BkdFilterOption(id: 'type:RETAIL', label: l10n.customers_typeRetail),
    BkdFilterOption(id: 'type:WALK_IN', label: l10n.customers_typeWalkIn),
    BkdFilterOption(id: 'merged', label: l10n.customers_statusMerged),
  ];

  Set<String> _selected(CustomersQuery query) => <String>{
    if (query.status != null) 'status:${query.status!.wireName}',
    if (query.type != null) 'type:${query.type!.wireName}',
    if (query.includeMerged) 'merged',
  };
}

final class _CustomerRow extends StatelessWidget {
  const _CustomerRow({required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          leading: CircleAvatar(
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            child: Text(
              customer.name.characters.first.toUpperCase(),
              style: theme.textTheme.titleSmall,
            ),
          ),
          title: customer.name,
          subtitle: '${customer.subtitle} · ${customerTypeLabel(l10n, customer.type)}',
          trailing: BkdStatusChip(
            label: customerStatusLabel(l10n, customer.status),
            tone: customerStatusTone(customer.status),
          ),
          onTap: () => context.go(AppRoutes.customer(customer.customerId)),
        ),
      ),
    );
  }
}
