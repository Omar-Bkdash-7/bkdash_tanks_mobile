import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';

/// The staff app's one reaction to a 403 (design/02, rule 1).
///
/// A screen that catches a [ForbiddenFailure] calls this instead of drawing its
/// own denial: the claims are re-read from `/auth/me` first, then the user lands
/// on the not-allowed explanation. The server's answer still decides whether
/// the action itself was allowed; this only makes the menu and the explanation
/// agree with it.
Future<void> handleForbidden(BuildContext context, WidgetRef ref, {String? from}) async {
  await ref.read(permissionsProvider.notifier).refresh();
  if (!context.mounted) return;

  final String target = AppRoutes.intendedTarget(from) ?? AppRoutes.home;
  context.go(AppRoutes.withFrom(AppRoutes.notAllowed, target));
}

/// Presents a feature failure: a 403 goes through [handleForbidden], every
/// other failure keeps the shared retry banner.
void showStaffFailure(
  BuildContext context,
  WidgetRef ref,
  AppFailure failure, {
  String? from,
  VoidCallback? onRetry,
}) {
  if (failure is ForbiddenFailure) {
    unawaited(handleForbidden(context, ref, from: from));
    return;
  }
  BkdFailureBanner.show(context, failure, onRetry: onRetry);
}
