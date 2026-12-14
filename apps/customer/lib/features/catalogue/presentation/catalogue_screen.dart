import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatting.dart';
import '../../../app/routes.dart';
import '../../cart/presentation/cart_button.dart';
import '../application/catalogue_controller.dart';
import '../application/catalogue_providers.dart';
import '../domain/catalog_item.dart';
import 'catalogue_item_tile.dart';

/// The catalogue branch: the customer's own price list, searchable and priced.
///
/// The screen owns only the search field's controller and the route to a row;
/// paging, cancellation and the cache live in [CatalogueController], so the
/// same state survives a tab switch and a currency change cannot race a stale
/// answer.
class CatalogueScreen extends ConsumerStatefulWidget {
  const CatalogueScreen({super.key});

  @override
  ConsumerState<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends ConsumerState<CatalogueScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final CatalogueState state = ref.watch(catalogueControllerProvider);
    final List<String> currencies = ref.watch(catalogueCurrencyOptionsProvider);
    final DateFormatter dates = ref.watch(dateFormatterProvider);
    final String? priceListCode = state.priceListCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.nav_catalogue), actions: const <Widget>[CartButton()]),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(BkdSpacing.md, BkdSpacing.xs, BkdSpacing.md, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (currencies.length > 1)
                  BkdCurrencySwitch(
                    currencies: currencies,
                    selected: state.currency,
                    onChanged: (currency) =>
                        ref.read(catalogueCurrencyProvider.notifier).select(currency),
                  ),
                if (priceListCode != null || state.updatedAt != null) ...[
                  const SizedBox(height: BkdSpacing.xs),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: BkdSpacing.sm,
                    runSpacing: BkdSpacing.xxs,
                    children: <Widget>[
                      if (priceListCode != null)
                        Text(
                          l10n.catalogue_priceList(priceListCode),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                      if (state.updatedAt != null)
                        Text(
                          l10n.catalogue_updatedAt(dates.hourMinute(state.updatedAt!.toLocal())),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (state.revalidateFailure != null && state.items.isNotEmpty)
            _RefreshFailedNotice(
              onRetry: () => unawaited(ref.read(catalogueControllerProvider.notifier).refresh()),
            ),
          Expanded(
            child: BkdPagedList<CatalogItem>(
              items: state.items,
              itemBuilder: (context, item) => CatalogueItemTile(
                // A stable, locale-independent anchor for the C5.4 journey.
                key: Key('catalogue_item_${item.id}'),
                item: item,
                onTap: () => context.push(AppRoutes.catalogueItemFor(item.sku), extra: item),
              ),
              separator: const SizedBox(height: BkdSpacing.xs),
              hasMore: state.hasMore,
              loadingMore: state.loadingMore,
              onLoadMore: () =>
                  unawaited(ref.read(catalogueControllerProvider.notifier).loadMore()),
              onRetryLoadMore: () =>
                  unawaited(ref.read(catalogueControllerProvider.notifier).loadMore()),
              onRefresh: () => ref.read(catalogueControllerProvider.notifier).refresh(),
              searchController: _search,
              searchHint: l10n.catalogue_searchHint,
              onSearchChanged: (value) => ref.read(catalogueSearchProvider.notifier).set(value),
              loadingFirstPage: state.loadingFirstPage,
              empty: _CatalogueEmpty(
                searching: state.isSearching,
                query: state.search,
                onRefresh: () => ref.read(catalogueControllerProvider.notifier).refresh(),
              ),
              errorMessage:
                  state.firstPageFailure == null || state.firstPageFailure is ForbiddenFailure
                  ? null
                  : _failureMessage(context, state.firstPageFailure!),
              errorSupportCode: state.firstPageFailure?.correlationId,
              onRetryError: () =>
                  unawaited(ref.read(catalogueControllerProvider.notifier).refresh()),
              forbidden: state.firstPageFailure is ForbiddenFailure,
              forbiddenMessage: state.firstPageFailure is ForbiddenFailure
                  ? l10n.priceLists_catalogueForbidden
                  : null,
              footerError: state.footerFailure == null
                  ? null
                  : _failureMessage(context, state.footerFailure!),
            ),
          ),
        ],
      ),
    );
  }

  String _failureMessage(BuildContext context, AppFailure failure) {
    return ErrorMessageResolver(AppLocalizations.of(context))
        .forFailure(failure, includeSupportCode: false);
  }
}

class _CatalogueEmpty extends StatelessWidget {
  const _CatalogueEmpty({required this.searching, required this.query, required this.onRefresh});

  final bool searching;
  final String query;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BkdEmptyState(
      icon: searching ? Icons.search_off : Icons.storefront_outlined,
      title: searching ? l10n.catalogue_noResultsTitle : l10n.catalogue_emptyTitle,
      message: searching ? l10n.catalogue_noResultsBody(query) : l10n.catalogue_emptyBody,
      actionLabel: searching ? null : l10n.common_actionRetry,
      onAction: searching
          ? null
          : () {
              unawaited(onRefresh());
            },
    );
  }
}

/// A failed revalidation is one line, not an error screen: the rows below are
/// still the last prices the server sent, and the stamp above says how old.
class _RefreshFailedNotice extends StatelessWidget {
  const _RefreshFailedNotice({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(BkdSpacing.md, BkdSpacing.xs, BkdSpacing.md, 0),
      child: Row(
        children: <Widget>[
          Icon(Icons.cloud_off, size: 16, color: theme.colorScheme.error),
          const SizedBox(width: BkdSpacing.xxs),
          Expanded(
            child: Text(
              l10n.catalogue_refreshFailed,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(l10n.common_actionRetry)),
        ],
      ),
    );
  }
}
