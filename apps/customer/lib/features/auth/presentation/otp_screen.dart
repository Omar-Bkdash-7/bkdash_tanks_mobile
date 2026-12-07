import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';

/// Where a successful registration (and, from C1.3, the login form) lands.
///
/// C1.3 builds the code entry, request, resend cooldown and verification on
/// this route; C1.2 only carries the email and the deep link's target here so
/// the registration flow has a real destination rather than inventing one.
class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final GoRouterState state = GoRouterState.of(context);
    final String? email = state.uri.queryParameters['email'];
    final String? from = AppRoutes.intendedTarget(state.uri.queryParameters['from']);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.auth_otp_title)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(BkdSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Icon(
                    Icons.mark_email_unread_outlined,
                    size: 44,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: BkdSpacing.md),
                  if (email != null) ...<Widget>[
                    Text(
                      l10n.auth_otp_for_email(email),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: BkdSpacing.xs),
                  ],
                  Text(
                    l10n.auth_otp_soon,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  BkdButton(
                    label: l10n.welcome_sign_in,
                    expand: true,
                    onPressed: () => context.go(AppRoutes.loginFor(email ?? '', from: from)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
