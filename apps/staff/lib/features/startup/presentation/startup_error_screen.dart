import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../../../app/dev_server.dart';
import '../../../app/providers.dart';

/// The configuration could not be read, so the app has no origin to talk to.
/// Retrying is the only useful action, and it re-runs the whole sequence.
///
/// A development build gets one more action: the compiled origin rarely works
/// on a physical phone, so the panel below the retry lets a developer point
/// this install at the backend's address on the LAN.
class StartupErrorScreen extends ConsumerWidget {
  const StartupErrorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isDev = ref.watch(appConfigProvider).environment == AppEnvironment.dev;
    return Scaffold(
      body: SafeArea(
        child: BkdErrorState(
          title: l10n.startup_failed_title,
          message: l10n.startup_failed_body,
          onRetry: () => retryBootstrap(ref),
          footer: isDev ? const DevServerPanel() : null,
        ),
      ),
    );
  }
}

/// The development-only server address field of the startup failure screen.
///
/// It edits the same stored override [bootstrapProvider] loads before its first
/// config read, applies it immediately and retries. The field is prefilled with
/// the origin the failed attempt used, so a dev changing networks starts from
/// the current value rather than an empty box.
class DevServerPanel extends ConsumerStatefulWidget {
  const DevServerPanel({super.key});

  @override
  ConsumerState<DevServerPanel> createState() => _DevServerPanelState();
}

class _DevServerPanelState extends ConsumerState<DevServerPanel> {
  late final TextEditingController _origin = TextEditingController(
    text: ref.read(effectiveAppConfigProvider).apiBaseUrl.toString(),
  );
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _origin.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final l10n = AppLocalizations.of(context);
    final parsed = DevServerOverrideController.parse(_origin.text);
    if (parsed == null) {
      setState(() => _error = l10n.startup_devServer_invalid);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    final environment = ref.read(appConfigProvider).environment;
    await ref.read(devServerOverrideProvider.notifier).set(environment, parsed);
    if (!mounted) return;
    setState(() => _saving = false);
    retryBootstrap(ref);
  }

  Future<void> _reset() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    await ref.read(devServerOverrideProvider.notifier).clear();
    if (!mounted) return;
    _origin.text = ref.read(appConfigProvider).apiBaseUrl.toString();
    setState(() => _saving = false);
    retryBootstrap(ref);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hasOverride = ref.watch(devServerOverrideProvider) != null;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.startup_devServer_title, style: theme.textTheme.titleSmall),
          const SizedBox(height: BkdSpacing.xs),
          Text(
            l10n.startup_devServer_body,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: BkdSpacing.sm),
          BkdTextField(
            key: const Key('dev_server_field'),
            controller: _origin,
            label: l10n.startup_devServer_label,
            hint: 'http://192.168.1.10:8081',
            errorText: _error,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enabled: !_saving,
            onSubmitted: (_) => _apply(),
          ),
          const SizedBox(height: BkdSpacing.sm),
          BkdButton(
            key: const Key('dev_server_apply'),
            label: l10n.startup_devServer_action,
            loading: _saving,
            onPressed: _apply,
          ),
          if (hasOverride)
            TextButton(
              key: const Key('dev_server_reset'),
              onPressed: _saving ? null : _reset,
              child: Text(l10n.startup_devServer_reset),
            ),
        ],
      ),
    );
  }
}
