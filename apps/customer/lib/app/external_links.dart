import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

/// Opens [url] outside the app; when the device has no app for it, shows
/// [failureMessage] instead of failing silently.
Future<void> openExternalUrl(
  BuildContext context,
  WidgetRef ref,
  Uri url,
  String failureMessage,
) async {
  var opened = false;
  try {
    opened = await ref.read(urlOpenerProvider)(url);
  } on Object {
    opened = false;
  }
  if (!opened && context.mounted) {
    BkdSnackBars.error(context, failureMessage);
  }
}
