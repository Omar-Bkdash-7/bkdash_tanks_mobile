import 'dart:async';

import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/app_lock_controller.dart';

/// The full-screen cover of design 04: nothing behind it is readable until the
/// device credential is verified.
///
/// It prompts once as soon as it appears; a cancelled prompt leaves the button
/// for a deliberate retry. Repeated refusals end the session in the
/// controller, which removes this cover by signing out.
class AppLockScreen extends ConsumerStatefulWidget {
  const AppLockScreen({super.key});

  @override
  ConsumerState<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends ConsumerState<AppLockScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_unlock()));
  }

  Future<void> _unlock() async {
    if (!mounted) return;
    final bool busy = ref.read(appLockProvider).authenticating;
    if (busy) return;
    await ref
        .read(appLockProvider.notifier)
        .unlock(AppLocalizations.of(context).staff_lock_prompt_reason);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final bool authenticating = ref.watch(appLockProvider.select((state) => state.authenticating));
    final bool attemptFailed = ref.watch(appLockProvider.select((state) => state.attemptFailed));

    return PopScope(
      canPop: false,
      child: Scaffold(
        key: const Key('app_lock_screen'),
        body: SafeArea(
          child: Align(
            alignment: Alignment.center,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(BkdSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Icon(Icons.lock_outline, size: 56, color: theme.colorScheme.primary),
                    const SizedBox(height: BkdSpacing.md),
                    Text(
                      l10n.staff_lock_title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: BkdSpacing.xs),
                    Text(
                      l10n.staff_lock_body,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (attemptFailed) ...<Widget>[
                      const SizedBox(height: BkdSpacing.md),
                      Text(
                        l10n.staff_lock_failed,
                        key: const Key('app_lock_failed'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
                      ),
                    ],
                    const SizedBox(height: BkdSpacing.lg),
                    BkdButton(
                      key: const Key('app_lock_unlock'),
                      label: l10n.staff_lock_unlock,
                      expand: true,
                      loading: authenticating,
                      onPressed: authenticating ? null : () => unawaited(_unlock()),
                    ),
                    const SizedBox(height: BkdSpacing.xs),
                    TextButton(
                      key: const Key('app_lock_sign_out'),
                      onPressed: authenticating
                          ? null
                          : () => unawaited(ref.read(appLockProvider.notifier).signOut()),
                      child: Text(l10n.staff_lock_sign_out),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
