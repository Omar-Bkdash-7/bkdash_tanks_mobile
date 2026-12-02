import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../tokens/bkd_tokens.dart';
import 'states.dart';

/// A paged list with a footer loader, an explicit load-more action and
/// pull-to-refresh.
///
/// The screen owns the paging state; this widget only renders it and asks for
/// the next page when the user nears the end. The internal latch means one
/// scroll gesture cannot fire the same request several times before the
/// screen's `loadingMore` flag reaches the next build.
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

    if (widget.items.isEmpty) {
      return widget.empty ??
          BkdEmptyState(
            actionLabel: widget.onRefresh == null ? null : l10n.common_actionRetry,
            onAction: widget.onRefresh == null
                ? null
                : () async {
                    await widget.onRefresh!();
                  },
          );
    }

    final list = ListView.separated(
      controller: widget.controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: widget.padding,
      itemCount: widget.items.length + 1,
      separatorBuilder: (context, index) => widget.separator ?? const SizedBox.shrink(),
      itemBuilder: (context, index) {
        if (index < widget.items.length) return widget.itemBuilder(context, widget.items[index]);
        return _Footer(
          hasMore: widget.hasMore,
          loadingMore: widget.loadingMore,
          onLoadMore: widget.onLoadMore,
          footerError: widget.footerError,
          onRetryLoadMore: widget.onRetryLoadMore,
        );
      },
    );

    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: widget.onRefresh == null
          ? list
          : RefreshIndicator(onRefresh: widget.onRefresh!, child: list),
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
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: BkdSpacing.md),
        child: Center(
          child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    }

    if (footerError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: BkdSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: Text(
                footerError!,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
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
