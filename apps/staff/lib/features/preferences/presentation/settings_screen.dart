import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/preferences_controller.dart';
import '../domain/app_lock_preferences.dart';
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

    return Scaffold(
      appBar: AppBar(title: Text(l10n.staff_more_settings)),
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
                const SizedBox(height: BkdSpacing.xl),
                Text(l10n.settings_app_lock, style: theme.textTheme.titleMedium),
                const SizedBox(height: BkdSpacing.xxs),
                Text(
                  l10n.settings_app_lock_helper,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: BkdSpacing.xs),
                SwitchListTile.adaptive(
                  key: const Key('settings_app_lock_enabled'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.settings_app_lock_enabled),
                  subtitle: Text(l10n.settings_app_lock_enabled_helper),
                  value: preferences.appLock.enabled,
                  onChanged: (bool enabled) =>
                      controller.setAppLock(preferences.appLock.copyWith(enabled: enabled)),
                ),
                if (preferences.appLock.enabled) ...<Widget>[
                  const SizedBox(height: BkdSpacing.sm),
                  _LockDelayField(
                    key: const Key('settings_app_lock_background'),
                    label: l10n.settings_app_lock_background,
                    helper: l10n.settings_app_lock_background_helper,
                    value: preferences.appLock.background,
                    l10n: l10n,
                    onChanged: (AppLockDelay delay) =>
                        controller.setAppLock(preferences.appLock.copyWith(background: delay)),
                  ),
                  const SizedBox(height: BkdSpacing.md),
                  _LockDelayField(
                    key: const Key('settings_app_lock_inactivity'),
                    label: l10n.settings_app_lock_inactivity,
                    helper: l10n.settings_app_lock_inactivity_helper,
                    value: preferences.appLock.inactivity,
                    l10n: l10n,
                    onChanged: (AppLockDelay delay) =>
                        controller.setAppLock(preferences.appLock.copyWith(inactivity: delay)),
                  ),
                  const SizedBox(height: BkdSpacing.sm),
                  Text(
                    l10n.settings_app_lock_device_note,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One timeout choice of the app-lock section.
///
/// `DropdownButton` is fully controlled by the stored preference, so a record
/// that changes from elsewhere updates the field too.
class _LockDelayField extends StatelessWidget {
  const _LockDelayField({
    super.key,
    required this.label,
    required this.helper,
    required this.value,
    required this.l10n,
    required this.onChanged,
  });

  final String label;
  final String helper;
  final AppLockDelay value;
  final AppLocalizations l10n;
  final ValueChanged<AppLockDelay> onChanged;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label, helperText: helper),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<AppLockDelay>(
          value: value,
          isExpanded: true,
          items: <DropdownMenuItem<AppLockDelay>>[
            for (final AppLockDelay delay in AppLockDelay.values)
              DropdownMenuItem<AppLockDelay>(
                value: delay,
                child: Text(
                  delay == AppLockDelay.immediately
                      ? l10n.settings_app_lock_immediately
                      : l10n.settings_app_lock_minutes(delay.minutes),
                ),
              ),
          ],
          onChanged: (AppLockDelay? delay) {
            if (delay != null) onChanged(delay);
          },
        ),
      ),
    );
  }
}
