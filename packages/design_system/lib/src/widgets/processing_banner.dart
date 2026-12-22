import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../document/saga_poll_controller.dart';
import '../tokens/bkd_colors.dart';
import '../tokens/bkd_tokens.dart';

/// A banner for a saga that is still processing; it can poll or be retried.
///
/// The plain constructor renders one fixed message. [BkdProcessingBanner.saga]
/// binds the banner to a [SagaPollController] and owns the copy of design/08:
/// processing, the 60 s cap, a failed read, a manual check and the caller's
/// optional resend action. A second submit is the screen's job — this banner
/// only reports state.
class BkdProcessingBanner extends StatelessWidget {
  const BkdProcessingBanner({super.key, required this.message, this.onRetry, this.progress})
    : controller = null,
      cappedMessage = null,
      failedMessage = null;

  const BkdProcessingBanner.saga({
    super.key,
    required this.controller,
    this.message,
    this.cappedMessage,
    this.failedMessage,
    this.onRetry,
    this.progress,
  });

  /// The fixed message of the plain banner.
  final String? message;

  /// The poller of the saga variant.
  final SagaPollController? controller;

  /// Override for the processing copy of the saga variant.
  final String? cappedMessage;

  /// Override for the capped copy of the saga variant.
  final String? failedMessage;

  /// The backend's resend/retry action when it offers one.
  final VoidCallback? onRetry;

  /// A 0..1 progress value, or null for an indeterminate spinner.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final poller = controller;
    if (poller == null) {
      return _Banner(
        message: message!,
        progress: progress,
        onRetry: onRetry,
        tone: _BannerTone.processing,
      );
    }

    return AnimatedBuilder(
      animation: poller,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final failed = poller.phase == SagaPollPhase.failed;
        final text = switch (poller.phase) {
          SagaPollPhase.failed => failedMessage ?? l10n.document_processingFailed,
          SagaPollPhase.done => message ?? l10n.document_processing,
          _ when poller.capped => cappedMessage ?? l10n.document_processingCapped,
          _ => message ?? l10n.document_processing,
        };
        final canCheck =
            poller.phase != SagaPollPhase.checking && poller.phase != SagaPollPhase.done;

        return _Banner(
          message: text,
          progress: progress,
          onRetry: onRetry,
          onCheckNow: canCheck ? poller.refreshNow : null,
          tone: failed
              ? _BannerTone.failed
              : poller.capped
              ? _BannerTone.capped
              : _BannerTone.processing,
        );
      },
    );
  }
}

enum _BannerTone { processing, capped, failed }

class _Banner extends StatelessWidget {
  const _Banner({
    required this.message,
    required this.tone,
    this.progress,
    this.onRetry,
    this.onCheckNow,
  });

  final String message;
  final _BannerTone tone;
  final double? progress;
  final VoidCallback? onRetry;
  final VoidCallback? onCheckNow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = BkdColors.of(context);
    final l10n = AppLocalizations.of(context);

    final (background, border, foreground) = switch (tone) {
      _BannerTone.processing => (
        colors.processingContainer,
        colors.processing,
        colors.onProcessingContainer,
      ),
      _BannerTone.capped => (colors.warningContainer, colors.warning, colors.onWarningContainer),
      _BannerTone.failed => (
        theme.colorScheme.errorContainer,
        theme.colorScheme.error,
        theme.colorScheme.onErrorContainer,
      ),
    };

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(BkdSpacing.sm),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BkdRadii.mdAll,
          border: Border.all(color: border.withValues(alpha: 0.45)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: tone == _BannerTone.failed
                  ? Icon(Icons.error_outline, size: 20, color: foreground)
                  : CircularProgressIndicator(
                      strokeWidth: 2,
                      value: progress,
                      color: border,
                      semanticsLabel: l10n.common_loading,
                    ),
            ),
            const SizedBox(width: BkdSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(message, style: theme.textTheme.bodyMedium?.copyWith(color: foreground)),
                  if (onRetry != null || onCheckNow != null)
                    // The actions sit under the message: at 1.3× text two buttons
                    // beside a full sentence are wider than a phone.
                    Wrap(
                      spacing: BkdSpacing.xxs,
                      children: [
                        if (onCheckNow != null)
                          TextButton(
                            onPressed: onCheckNow,
                            child: Text(l10n.document_actionCheckNow),
                          ),
                        if (onRetry != null)
                          TextButton(onPressed: onRetry, child: Text(l10n.common_actionRetry)),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
