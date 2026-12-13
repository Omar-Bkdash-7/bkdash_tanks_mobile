import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';

/// The deployment's public legal pages, as `/v1/config` publishes them.
///
/// A gateway that predates the `legal` block hides the row; the pinned
/// contract does not carry the fields yet (backend P0.4 defers support content
/// until a consumer exists). A configured link opens in the device browser.
class LegalLinksRow extends ConsumerWidget {
  const LegalLinksRow({super.key, required this.links, this.alignment = WrapAlignment.center});

  final LegalLinks? links;

  /// How the links sit in their parent; Welcome centres them, Account starts
  /// them at the card's leading edge.
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final LegalLinks? legal = links;
    if (legal == null || legal.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    return Wrap(
      alignment: alignment,
      children: <Widget>[
        if (legal.terms != null)
          TextButton(
            key: const Key('legal_terms'),
            onPressed: () => _open(context, ref, legal.terms!),
            child: Text(l10n.legal_terms_link),
          ),
        if (legal.privacy != null)
          TextButton(
            key: const Key('legal_privacy'),
            onPressed: () => _open(context, ref, legal.privacy!),
            child: Text(l10n.legal_privacy_link),
          ),
      ],
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref, Uri url) async {
    var opened = false;
    try {
      opened = await ref.read(urlOpenerProvider)(url);
    } on Object {
      // A missing browser or a platform refusal is a message, not a crash.
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).legal_open_failed)));
    }
  }
}
