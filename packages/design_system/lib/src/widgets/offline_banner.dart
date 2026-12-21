import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../tokens/bkd_colors.dart';
import '../tokens/bkd_tokens.dart';

/// Carries the connectivity hint down the tree so online-only actions can
/// disable themselves and explain why.
///
/// Connectivity is only a hint (design/07); the real offline signal is a
/// failed request, which screens render as `BkdOfflineState`.
class BkdOfflineScope extends InheritedWidget {
  const BkdOfflineScope({super.key, required this.offline, required super.child});

  final bool offline;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BkdOfflineScope>()?.offline ?? false;

  @override
  bool updateShouldNotify(BkdOfflineScope oldWidget) => offline != oldWidget.offline;
}

/// The shell-level notice that the app is offline and showing saved data.
class BkdOfflineBanner extends StatelessWidget {
  const BkdOfflineBanner({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BkdColors.of(context);
    final String text = message ?? l10n.offline_banner;

    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        key: const Key('offline_banner'),
        width: double.infinity,
        color: colors.warningContainer,
        padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.md, vertical: BkdSpacing.xs),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.wifi_off, size: 16, color: colors.onWarningContainer),
            const SizedBox(width: BkdSpacing.xxs),
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: colors.onWarningContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Explains why an online-only action is disabled while offline.
class BkdOfflineHint extends StatelessWidget {
  const BkdOfflineHint({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BkdColors.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(Icons.wifi_off, size: 14, color: colors.warning),
        const SizedBox(width: BkdSpacing.xxs),
        Flexible(
          child: Text(
            message ?? l10n.offline_actionDisabled,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
