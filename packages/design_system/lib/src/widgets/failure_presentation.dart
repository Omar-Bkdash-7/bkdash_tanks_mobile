import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import 'snackbar.dart';
import 'states.dart';

/// Where one failure is shown (design/06: inline for field errors, banner for
/// business refusals, full screen for load failures).
enum FailurePresentation {
  /// Under the field that failed, as its `errorText`.
  inline,

  /// A snackbar the user can dismiss or retry, never a dead end.
  banner,

  /// The whole content area, with a retry and the support code.
  fullScreen,
}

/// The one policy the app routes every failure through.
///
/// A screen asks this instead of deciding from the status code, so the same
/// failure looks the same everywhere, and the `switch` is exhaustive: a new
/// [AppFailure] subtype cannot land without a decision here (a compile error,
/// not a silent inline banner).
abstract final class FailurePolicy {
  static FailurePresentation of(AppFailure failure) => switch (failure) {
    ValidationFailure() => FailurePresentation.inline,
    ForbiddenFailure() ||
    BusinessFailure() ||
    RateLimitedFailure() ||
    ConflictFailure() => FailurePresentation.banner,
    NetworkFailure() ||
    TimeoutFailure() ||
    UnauthorizedFailure() ||
    NotFoundFailure() ||
    ServerFailure() ||
    UnknownFailure() => FailurePresentation.fullScreen,
  };

  /// The failed fields of [failure], or null when it is not a `422`.
  static FieldErrors? fieldErrors(AppFailure failure) => switch (failure) {
    ValidationFailure(:final fieldErrors) => FieldErrors.from(fieldErrors),
    _ => null,
  };
}

/// A full-screen failure: the message, the support code and a retry.
///
/// It replaces the content area, because a load failure leaves nothing to show
/// and a banner over an empty screen reads as a bug (design/06).
class BkdFailureView extends StatelessWidget {
  const BkdFailureView({super.key, required this.failure, this.onRetry});

  final AppFailure failure;

  /// Retries the load; null hides the button when retrying cannot help.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    // The screen shows the support code once, under the message; the
    // sentence must not repeat it.
    final message = ErrorMessageResolver(strings).forFailure(failure, includeSupportCode: false);

    return BkdErrorState(
      // The generic title already says this one; a second copy under it would
      // read as two errors.
      message: message == strings.error_unexpected ? null : message,
      supportCode: failure.correlationId,
      onRetry: onRetry,
    );
  }
}

/// Shows one failure by [FailurePolicy]: the banner itself, or nothing for
/// the presentations a screen owns (inline and full screen).
abstract final class BkdFailureBanner {
  static void show(BuildContext context, AppFailure failure, {VoidCallback? onRetry}) {
    final strings = AppLocalizations.of(context);
    final message = ErrorMessageResolver(strings).forFailure(failure);
    BkdSnackBars.error(context, message, onRetry: onRetry);
  }
}
