import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../../../app/providers.dart';

/// The deployment's support contact, as `/v1/config` publishes it.
///
/// A gateway that predates the `support` block hides both actions; the pinned
/// contract does not carry the fields yet (backend P0.4 adds them with their
/// first consumer). A configured phone opens the dialler, an address opens the
/// mail app, and a device that can do neither gets a message instead of a
/// silent tap.
class SupportContactActions extends ConsumerWidget {
  const SupportContactActions({super.key, this.alignment = WrapAlignment.center});

  /// How the actions sit in their parent; Welcome centres them, Account starts
  /// them at the card's leading edge.
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SupportContact? support = ref.watch(systemConfigProvider).value?.support;
    if (support == null || support.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    return Wrap(
      alignment: alignment,
      spacing: BkdSpacing.xs,
      children: <Widget>[
        if (support.phone != null)
          TextButton.icon(
            key: const Key('support_call'),
            onPressed: () => _open(context, ref, Uri(scheme: 'tel', path: support.phone)),
            icon: const Icon(Icons.call_outlined, size: 18),
            label: Text(l10n.support_call_factory),
          ),
        if (support.email != null)
          TextButton.icon(
            key: const Key('support_email'),
            onPressed: () => _open(context, ref, Uri(scheme: 'mailto', path: support.email)),
            icon: const Icon(Icons.mail_outline, size: 18),
            label: Text(l10n.support_email_factory),
          ),
      ],
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref, Uri url) async {
    var opened = false;
    try {
      opened = await ref.read(urlOpenerProvider)(url);
    } on Object {
      // A missing dialler or mail app is a message, not a crash.
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).support_open_failed)));
    }
  }
}
