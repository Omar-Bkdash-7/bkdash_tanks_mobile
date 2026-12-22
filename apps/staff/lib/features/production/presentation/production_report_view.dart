import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// The async frame every tab shares: skeleton, forbidden, failure and empty,
/// then the tab's own list.
final class ProductionReportView<T> extends StatelessWidget {
  const ProductionReportView({
    super.key,
    required this.state,
    required this.onRetry,
    required this.builder,
  });

  final AsyncValue<T> state;
  final VoidCallback onRetry;
  final Widget Function(T report, Future<void> Function(String csv) share) builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (state) {
      AsyncData<T>(:final value) => builder(value, (csv) => _share(l10n, csv)),
      AsyncError<T>(:final error) => Padding(
        padding: const EdgeInsets.all(BkdSpacing.lg),
        child: BkdAsyncView<T>(
          state: error is ForbiddenFailure
              ? BkdAsyncForbidden<T>()
              : BkdAsyncFailure<T>(
                  error is AppFailure ? error : const UnknownFailure(),
                  onRetry: onRetry,
                ),
          builder: (context, value) => const SizedBox.shrink(),
        ),
      ),
      _ => const BkdSkeletonList(itemCount: 8),
    };
  }

  Future<void> _share(AppLocalizations l10n, String csv) async {
    try {
      await SharePlus.instance.share(ShareParams(text: csv, subject: l10n.reports_title));
    } on Object {
      // The share sheet is a platform surface; a refused share is not a data
      // problem, and the CSV is still on screen for a copy.
    }
  }
}

final class ProductionReportShareButton extends StatelessWidget {
  const ProductionReportShareButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BkdButton(
      key: const Key('reports_share'),
      label: l10n.reports_share,
      icon: Icons.ios_share_outlined,
      variant: BkdButtonVariant.secondary,
      expand: true,
      onPressed: onPressed,
    );
  }
}
