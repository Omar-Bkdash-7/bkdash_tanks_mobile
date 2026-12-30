import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../tokens/bkd_colors.dart';
import '../tokens/bkd_tokens.dart';
import 'async_feedback.dart';
import 'buttons.dart';
import 'motion.dart';
import 'shimmer.dart';

/// A calm empty state with an optional next action.
class BkdEmptyState extends StatelessWidget {
  const BkdEmptyState({
    super.key,
    this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  final String? title;
  final String? message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return _StateLayout(
      icon: icon,
      title: title ?? AppLocalizations.of(context).common_empty,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }
}

/// A load failure with a retry and the support code the server sent.
class BkdErrorState extends StatelessWidget {
  const BkdErrorState({
    super.key,
    this.title,
    this.message,
    this.supportCode,
    this.onRetry,
    this.footer,
    this.icon = Icons.cloud_off_outlined,
  });

  final String? title;
  final String? message;
  final String? supportCode;
  final VoidCallback? onRetry;

  /// Extra content below the retry action, for a screen that can offer more
  /// than retrying (the dev startup screen's server address, for example).
  final Widget? footer;

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _StateLayout(
      icon: icon,
      failure: true,
      title: title ?? l10n.error_unexpected,
      message: message,
      supportCode: supportCode == null ? null : l10n.error_supportCode(supportCode!),
      actionLabel: onRetry == null ? null : l10n.common_actionRetry,
      onAction: onRetry,
      footer: footer,
    );
  }
}

/// A load failure mapped by the product rules: no connection takes the offline
/// layout, so the person gets offline guidance instead of a generic server
/// error.
class BkdFailureState extends StatelessWidget {
  const BkdFailureState({
    super.key,
    required this.failure,
    this.title,
    this.message,
    this.supportCode,
    this.onRetry,
    this.footer,
  });

  final AppFailure failure;
  final String? title;
  final String? message;
  final String? supportCode;
  final VoidCallback? onRetry;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    if (failure is NetworkFailure) return BkdOfflineState(onRetry: onRetry);
    return BkdErrorState(
      title: title,
      message: message ?? failure.message,
      supportCode: supportCode ?? failure.correlationId,
      onRetry: onRetry,
      footer: footer,
    );
  }
}

/// No connection; retrying is the only action that can help.
class BkdOfflineState extends StatelessWidget {
  const BkdOfflineState({super.key, this.message, this.onRetry});

  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BkdErrorState(
      icon: Icons.wifi_off,
      title: l10n.common_offline,
      message: message ?? l10n.error_network,
      onRetry: onRetry,
    );
  }
}

/// Authenticated but not allowed; the only next step is asking an administrator.
class BkdForbiddenState extends StatelessWidget {
  const BkdForbiddenState({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _StateLayout(
      icon: Icons.lock_outline,
      title: l10n.common_forbidden,
      message: message ?? l10n.common_askAdmin,
    );
  }
}

/// A placeholder block that keeps the final layout from jumping.
///
/// While motion is allowed the block shimmers with a highlight that sweeps in
/// the reading direction; with reduced motion it rests on [BkdColors.skeletonBase].
class BkdSkeleton extends StatelessWidget {
  const BkdSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius,
    this.shimmer = true,
  });

  final double? width;
  final double height;
  final BorderRadius? borderRadius;

  /// Whether the block runs its own [BkdShimmer] sweep. [BkdSkeletonList] turns
  /// this off because it shimmers the whole column once.
  final bool shimmer;

  @override
  Widget build(BuildContext context) {
    final Widget block = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: BkdColors.of(context).skeletonBase,
        borderRadius: borderRadius ?? BkdRadii.smAll,
      ),
    );
    return shimmer ? BkdShimmer(child: block) : block;
  }
}

/// A column of skeleton rows for a first load.
class BkdSkeletonList extends StatelessWidget {
  const BkdSkeletonList({
    super.key,
    this.itemCount = 6,
    this.itemHeight = 56,
    this.padding = const EdgeInsets.all(BkdSpacing.md),
  });

  final int itemCount;
  final double itemHeight;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    // A skeleton is a placeholder, not content: on a short body (the sales
    // list under its search bar, or a landscape phone) it must clip quietly
    // instead of overflowing the first-page layout. Screen readers get one
    // labelled busy node instead of a stack of unlabelled placeholder boxes.
    return Semantics(
      container: true,
      liveRegion: true,
      label: AppLocalizations.of(context).common_loading,
      excludeSemantics: true,
      // One sweep for the whole column, not one ticker and mask per row: the
      // highlight crosses every placeholder as one surface.
      child: BkdShimmer(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: padding,
          child: Column(
            children: [
              for (var index = 0; index < itemCount; index++) ...[
                BkdSkeleton(height: itemHeight, borderRadius: BkdRadii.mdAll, shimmer: false),
                if (index != itemCount - 1) const SizedBox(height: BkdSpacing.sm),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The first-page waiting body: a moving loading banner over shimmer rows.
///
/// It keeps the final list layout stable while giving the user an explicit
/// animated waiting state instead of silent placeholders.
class BkdLoadingList extends StatelessWidget {
  const BkdLoadingList({
    super.key,
    this.itemCount = 6,
    this.itemHeight = 56,
    this.padding = const EdgeInsets.all(BkdSpacing.md),
    this.message,
  });

  final int itemCount;
  final double itemHeight;
  final EdgeInsetsGeometry padding;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      liveRegion: true,
      label: message == null ? l10n.common_loading : '${l10n.common_loading}. $message',
      excludeSemantics: true,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            BkdLoadingBanner(label: l10n.common_loading, message: message),
            const SizedBox(height: BkdSpacing.sm),
            BkdSkeletonList(itemCount: itemCount, itemHeight: itemHeight, padding: EdgeInsets.zero),
          ],
        ),
      ),
    );
  }
}

/// The state every async screen renders through.
sealed class BkdAsyncState<T> {
  const BkdAsyncState();
}

final class BkdAsyncData<T> extends BkdAsyncState<T> {
  const BkdAsyncData(this.value, {this.stale = false});

  final T value;

  /// The value is from cache and a refresh is in flight; keep it visible.
  final bool stale;
}

final class BkdAsyncLoading<T> extends BkdAsyncState<T> {
  const BkdAsyncLoading({this.skeleton});

  /// A screen-specific skeleton; the default is [BkdSkeletonList].
  final Widget? skeleton;
}

final class BkdAsyncEmpty<T> extends BkdAsyncState<T> {
  const BkdAsyncEmpty({this.title, this.message, this.actionLabel, this.onAction});

  final String? title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
}

final class BkdAsyncFailure<T> extends BkdAsyncState<T> {
  const BkdAsyncFailure(this.failure, {this.onRetry});

  final AppFailure failure;
  final VoidCallback? onRetry;
}

final class BkdAsyncOffline<T> extends BkdAsyncState<T> {
  const BkdAsyncOffline({this.onRetry});

  final VoidCallback? onRetry;
}

final class BkdAsyncForbidden<T> extends BkdAsyncState<T> {
  const BkdAsyncForbidden({this.message});

  final String? message;
}

/// Renders the five async states with one layout and one error vocabulary.
class BkdAsyncView<T> extends StatelessWidget {
  const BkdAsyncView({
    super.key,
    required this.state,
    required this.builder,
    this.skeleton,
    this.padding = const EdgeInsets.all(BkdSpacing.md),
  });

  final BkdAsyncState<T> state;
  final Widget Function(BuildContext context, T value) builder;
  final Widget? skeleton;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Widget child = switch (state) {
      BkdAsyncData<T>(:final value, :final stale) => Stack(
        children: [
          builder(context, value),
          if (stale)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(minHeight: 2, semanticsLabel: l10n.common_loading),
            ),
        ],
      ),
      BkdAsyncLoading<T>(:final skeleton) => Padding(
        padding: padding,
        child: skeleton ?? this.skeleton ?? const BkdLoadingList(padding: EdgeInsets.zero),
      ),
      BkdAsyncEmpty<T>(:final title, :final message, :final actionLabel, :final onAction) =>
        Padding(
          padding: padding,
          child: BkdEmptyState(
            title: title,
            message: message,
            actionLabel: actionLabel,
            onAction: onAction,
          ),
        ),
      BkdAsyncFailure<T>(:final failure, :final onRetry) => Padding(
        padding: padding,
        child: BkdFailureState(failure: failure, onRetry: onRetry),
      ),
      BkdAsyncOffline<T>(:final onRetry) => Padding(
        padding: padding,
        child: BkdOfflineState(onRetry: onRetry),
      ),
      BkdAsyncForbidden<T>(:final message) => Padding(
        padding: padding,
        child: BkdForbiddenState(message: message),
      ),
    };
    // A new state kind fades in; updates within the same kind (a refreshed
    // value or the stale flag) keep the subtree and do not replay the entrance.
    return BkdFadeSlideIn(
      key: ValueKey<Type>(state.runtimeType),
      duration: BkdMotion.normal,
      rise: 8,
      child: child,
    );
  }
}

class _StateLayout extends StatelessWidget {
  const _StateLayout({
    required this.icon,
    required this.title,
    required this.message,
    this.supportCode,
    this.actionLabel,
    this.onAction,
    this.footer,
    this.failure = false,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? supportCode;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? footer;
  final bool failure;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(BkdSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The halo keeps the empty page calm: the icon sits on a tinted
            // circle instead of floating in the middle of nothing. A failed
            // load uses the animated error illustration so it reads as a
            // distinct state, not an empty page.
            if (failure)
              BkdFailureArtwork(icon: icon, size: 64)
            else
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 30, color: scheme.onSurfaceVariant),
              ),
            const SizedBox(height: BkdSpacing.md),
            Text(title, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: BkdSpacing.xs),
              Text(
                message!,
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
            if (supportCode != null) ...[
              const SizedBox(height: BkdSpacing.xs),
              Text(
                supportCode!,
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: BkdSpacing.md),
              BkdButton(
                label: actionLabel!,
                onPressed: onAction,
                variant: BkdButtonVariant.secondary,
              ),
            ],
            if (footer != null) ...[const SizedBox(height: BkdSpacing.sm), footer!],
          ],
        ),
      ),
    );
  }
}
