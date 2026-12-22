import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../../../app/diagnostics.dart';
import '../../notifications/application/push_permission_controller.dart';
import '../../notifications/domain/push_permission.dart';
import '../application/preferences_controller.dart';
import '../domain/app_preferences.dart';

/// Language and appearance, the two choices the user owns (C1.6).
///
/// Both default to the device: the first launch already follows the phone's
/// language and light/dark setting, so this screen only records an explicit
/// override. Numbers have no control here on purpose — every formatter uses
/// Latin digits in every language, and the note below says so.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final AppPreferences preferences = ref.watch(preferencesProvider);
    final PreferencesController controller = ref.read(preferencesProvider.notifier);
    final Bootstrap? bootstrap = ref.watch(bootstrapProvider).value;
    final SystemConfig? config = bootstrap?.systemConfig;
    final bool updateAvailable = bootstrap?.update == UpdateRequirement.soft;
    final PushPermission? permission = ref.watch(pushPermissionProvider).value?.permission;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings_title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(BkdSpacing.md),
              children: <Widget>[
                Text(l10n.settings_language, style: theme.textTheme.titleMedium),
                const SizedBox(height: BkdSpacing.xxs),
                Text(
                  l10n.settings_language_helper,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: BkdSpacing.sm),
                BkdSegmentedSwitch<AppLanguage>(
                  key: const Key('settings_language'),
                  segments: <BkdSegment<AppLanguage>>[
                    BkdSegment<AppLanguage>(value: AppLanguage.ar, label: l10n.language_name_ar),
                    BkdSegment<AppLanguage>(value: AppLanguage.en, label: l10n.language_name_en),
                  ],
                  selected: preferences.language,
                  onChanged: controller.setLanguage,
                ),
                const SizedBox(height: BkdSpacing.xl),
                Text(l10n.settings_appearance, style: theme.textTheme.titleMedium),
                const SizedBox(height: BkdSpacing.xxs),
                Text(
                  l10n.settings_appearance_helper,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: BkdSpacing.sm),
                BkdSegmentedSwitch<AppTheme>(
                  key: const Key('settings_theme'),
                  segments: <BkdSegment<AppTheme>>[
                    BkdSegment<AppTheme>(
                      value: AppTheme.system,
                      label: l10n.settings_theme_system,
                      icon: Icons.brightness_auto_outlined,
                    ),
                    BkdSegment<AppTheme>(
                      value: AppTheme.light,
                      label: l10n.settings_theme_light,
                      icon: Icons.light_mode_outlined,
                    ),
                    BkdSegment<AppTheme>(
                      value: AppTheme.dark,
                      label: l10n.settings_theme_dark,
                      icon: Icons.dark_mode_outlined,
                    ),
                  ],
                  selected: preferences.theme,
                  onChanged: controller.setTheme,
                ),
                const SizedBox(height: BkdSpacing.lg),
                Text(l10n.settings_text_size, style: theme.textTheme.titleMedium),
                const SizedBox(height: BkdSpacing.xxs),
                Text(
                  l10n.settings_text_size_helper,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: BkdSpacing.sm),
                // A live preview: the sample is ordinary text, so it already
                // follows the phone's text scale. There is no slider in the
                // app — changing it in the device settings is the one source.
                BkdCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(Icons.format_size, size: 20, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: BkdSpacing.xs),
                      Expanded(
                        child: Text(
                          l10n.settings_text_size_preview,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: BkdSpacing.lg),
                BkdCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(Icons.numbers, size: 20, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: BkdSpacing.xs),
                      Expanded(
                        child: Text(
                          l10n.settings_numbers_note,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (permission != null && permission != PushPermission.unavailable) ...<Widget>[
                  const SizedBox(height: BkdSpacing.xl),
                  Text(l10n.settings_notifications, style: theme.textTheme.titleMedium),
                  const SizedBox(height: BkdSpacing.sm),
                  BkdCard(
                    key: const Key('settings_notifications'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Icon(
                              permission == PushPermission.granted
                                  ? Icons.notifications_active_outlined
                                  : Icons.notifications_off_outlined,
                              size: 20,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: BkdSpacing.xs),
                            Expanded(
                              child: Text(switch (permission) {
                                PushPermission.granted => l10n.notifications_status_on,
                                PushPermission.denied => l10n.notifications_status_blocked,
                                PushPermission.notDetermined ||
                                PushPermission.unavailable => l10n.notifications_status_off,
                              }, style: theme.textTheme.bodyMedium),
                            ),
                          ],
                        ),
                        if (permission != PushPermission.granted) ...<Widget>[
                          const SizedBox(height: BkdSpacing.sm),
                          BkdButton(
                            key: const Key('settings_notifications_enable'),
                            label: l10n.notifications_permission_allow,
                            variant: BkdButtonVariant.secondary,
                            expand: true,
                            onPressed: () => ref.read(pushPermissionProvider.notifier).request(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: BkdSpacing.xl),
                Text(l10n.settings_about, style: theme.textTheme.titleMedium),
                const SizedBox(height: BkdSpacing.sm),
                BkdCard(
                  key: const Key('settings_about_card'),
                  child: Column(
                    children: <Widget>[
                      BkdKeyValueRow(label: l10n.diagnostics_app, value: l10n.app_title),
                      BkdKeyValueRow(
                        label: l10n.settings_version,
                        value: '$appVersion+$buildNumber',
                      ),
                      if (config != null && config.contractVersion.isNotEmpty)
                        BkdKeyValueRow(
                          label: l10n.settings_contract,
                          value: config.contractVersion,
                        ),
                      if (updateAvailable)
                        BkdKeyValueRow(
                          key: const Key('settings_update_available'),
                          label: l10n.settings_updates,
                          value: l10n.settings_update_available(
                            config?.latestAppVersion ?? '—',
                            appVersion,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
