import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../tokens/bkd_tokens.dart';
import 'motion.dart';
import 'search_bar.dart';
import 'states.dart';

/// One toggleable filter chip of a [BkdPagedList].
@immutable
final class BkdFilterOption {
  const BkdFilterOption({required this.id, required this.label});

  final String id;
  final String label;
}

/// A paged list with a footer loader, an explicit load-more action and
/// pull-to-refresh.
///
/// The screen owns the paging state; this widget only renders it and asks for
/// the next page when the user nears the end. The internal latch means one
/// scroll gesture cannot fire the same request several times before the
/// screen's `loadingMore` flag reaches the next build.
///
/// The list rules of design/08 live here: a search field that waits 350 ms,
/// filter chips, skeleton rows for the first page, and the error/forbidden
/// states. The caller still owns the query, the selected filters and the
/// request; the widget only turns taps into callbacks.
class BkdPagedList<T> extends StatefulWidget {
  const BkdPagedList({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.hasMore = false,
    this.loadingMore = false,
    this.onLoadMore,
    this.onRefresh,
    this.empty,
    this.footerError,
    this.onRetryLoadMore,
    this.padding = const EdgeInsets.symmetric(horizontal: BkdSpacing.md),
    this.separator,
    this.controller,
    this.searchController,
    this.searchHint,
    this.onSearchChanged,
    this.filters = const <BkdFilterOption>[],
    this.selectedFilters = const <String>{},
    this.onFiltersChanged,
    this.loadingFirstPage = false,
    this.skeletonRows = 6,
    this.errorMessage,
    this.errorSupportCode,
    this.onRetryError,
    this.forbidden = false,
    this.forbiddenMessage,
  });

  final List<T> items;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final bool hasMore;
  final bool loadingMore;
  final VoidCallback? onLoadMore;
  final Future<void> Function()? onRefresh;
  final Widget? empty;
  final String? footerError;
  final VoidCallback? onRetryLoadMore;
  final EdgeInsetsGeometry padding;
  final Widget? separator;
  final ScrollController? controller;

  /// When present, a search field is rendered above the list.
  final TextEditingController? searchController;
  final String? searchHint;
  final ValueChanged<String>? onSearchChanged;

  /// The available filter chips and the selected ids.
  final List<BkdFilterOption> filters;
  final Set<String> selectedFilters;
  final ValueChanged<Set<String>>? onFiltersChanged;

  /// First page in flight: render [BkdSkeletonList] instead of the empty state.
  final bool loadingFirstPage;
  final int skeletonRows;

  /// A failed first page, rendered with the shared error state.
  final String? errorMessage;
  final String? errorSupportCode;
  final VoidCallback? onRetryError;

  /// A 403 on the list, rendered with the shared forbidden state.
  final bool forbidden;
  final String? forbiddenMessage;

  @override
  State<BkdPagedList<T>> createState() => _BkdPagedListState<T>();
}

class _BkdPagedListState<T> extends State<BkdPagedList<T>> {
  bool _requested = false;

  @override
  void didUpdateWidget(BkdPagedList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new page (or the end of the list) re-arms the latch; a failed page does
    // not, so the footer's explicit retry stays the only way back.
    if (widget.items.length != oldWidget.items.length || !widget.hasMore) {
      _requested = false;
    }
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.extentAfter >= 200) {
      _requested = false;
      return false;
    }

    if (widget.hasMore && !widget.loadingMore && widget.onLoadMore != null && !_requested) {
      _requested = true;
      widget.onLoadMore!();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bool hasToolbar =
        widget.onSearchChanged != null ||
        (widget.filters.isNotEmpty && widget.onFiltersChanged != null);

    final Widget body;
    final String phase;
    if (widget.loadingFirstPage) {
      phase = 'loading';
      body = BkdLoadingList(itemCount: widget.skeletonRows, padding: widget.padding);
    } else if (widget.forbidden) {
      phase = 'forbidden';
      body = SingleChildScrollView(
        padding: widget.padding,
        child: BkdForbiddenState(message: widget.forbiddenMessage),
      );
    } else if (widget.errorMessage != null) {
      phase = 'error';
      body = SingleChildScrollView(
        padding: widget.padding,
        child: BkdErrorState(
          message: widget.errorMessage,
          supportCode: widget.errorSupportCode,
          onRetry: widget.onRetryError,
        ),
      );
    } else if (widget.items.isEmpty) {
      phase = 'empty';
      final Widget empty =
          widget.empty ??
          BkdEmptyState(
            actionLabel: widget.onRefresh == null ? null : l10n.common_actionRetry,
            onAction: widget.onRefresh == null
                ? null
                : () async {
                    await widget.onRefresh!();
                  },
          );
      final bool hasFooter = widget.hasMore || widget.loadingMore || widget.footerError != null;
      if (!hasFooter) {
        body = empty;
      } else {
        // A filtered page can be empty while later pages still hold matching
        // rows (or the page that failed). Keep the footer reachable so the
        // empty state cannot strand the person with no way to load more.
        final Widget list = ListView(
          controller: widget.controller,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: widget.padding,
          children: <Widget>[
            empty,
            _Footer(
              hasMore: widget.hasMore,
              loadingMore: widget.loadingMore,
              onLoadMore: widget.onLoadMore,
              footerError: widget.footerError,
              onRetryLoadMore: widget.onRetryLoadMore,
            ),
          ],
        );
        body = NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: widget.onRefresh == null
              ? list
              : RefreshIndicator(onRefresh: widget.onRefresh!, child: list),
        );
      }
    } else {
      phase = 'list';
      final list = ListView.separated(
        controller: widget.controller,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: widget.padding,
        itemCount: widget.items.length + 1,
        separatorBuilder: (context, index) => widget.separator ?? const SizedBox.shrink(),
        itemBuilder: (context, index) {
          if (index < widget.items.length) {
            return widget.itemBuilder(context, widget.items[index]);
          }
          return _Footer(
            hasMore: widget.hasMore,
            loadingMore: widget.loadingMore,
            onLoadMore: widget.onLoadMore,
            footerError: widget.footerError,
            onRetryLoadMore: widget.onRetryLoadMore,
          );
        },
      );

      body = NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: widget.onRefresh == null
            ? list
            : RefreshIndicator(onRefresh: widget.onRefresh!, child: list),
      );
    }

    if (!hasToolbar) return body;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BkdSpacing.md,
            BkdSpacing.xs,
            BkdSpacing.md,
            BkdSpacing.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.onSearchChanged != null)
                BkdSearchBar(
                  controller: widget.searchController,
                  hintText: widget.searchHint,
                  // design/08's list debounce, kept here so a list cannot pick
                  // a different one.
                  debounce: const Duration(milliseconds: 350),
                  onChanged: widget.onSearchChanged,
                ),
              if (widget.filters.isNotEmpty && widget.onFiltersChanged != null) ...[
                const SizedBox(height: BkdSpacing.xs),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final filter in widget.filters)
                        Padding(
                          padding: const EdgeInsets.only(right: BkdSpacing.xxs),
                          child: FilterChip(
                            label: Text(filter.label),
                            selected: widget.selectedFilters.contains(filter.id),
                            onSelected: (selected) {
                              final next = <String>{...widget.selectedFilters};
                              if (selected) {
                                next.add(filter.id);
                              } else {
                                next.remove(filter.id);
                              }
                              widget.onFiltersChanged!(next);
                            },
                          ),
                        ),
                      if (widget.selectedFilters.isNotEmpty)
                        TextButton(
                          onPressed: () => widget.onFiltersChanged!(<String>{}),
                          child: Text(l10n.document_clearFilters),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: BkdFadeSlideIn(
            key: ValueKey<String>(phase),
            duration: BkdMotion.normal,
            rise: 6,
            child: body,
          ),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.hasMore,
    required this.loadingMore,
    required this.onLoadMore,
    required this.footerError,
    required this.onRetryLoadMore,
  });

  final bool hasMore;
  final bool loadingMore;
  final VoidCallback? onLoadMore;
  final String? footerError;
  final VoidCallback? onRetryLoadMore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    if (loadingMore) {
      return Semantics(
        container: true,
        liveRegion: true,
        label: l10n.common_loading,
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: BkdSpacing.md),
          child: Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2, semanticsLabel: l10n.common_loading),
            ),
          ),
        ),
      );
    }

    if (footerError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: BkdSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  footerError!,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                ),
              ),
            ),
            TextButton(
              onPressed: onRetryLoadMore ?? onLoadMore,
              child: Text(l10n.common_actionRetry),
            ),
          ],
        ),
      );
    }

    if (hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: BkdSpacing.sm),
        child: Center(
          child: TextButton(onPressed: onLoadMore, child: Text(l10n.common_loadMore)),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: BkdSpacing.md),
      child: Center(
        child: Text(
          l10n.common_noMore,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}
