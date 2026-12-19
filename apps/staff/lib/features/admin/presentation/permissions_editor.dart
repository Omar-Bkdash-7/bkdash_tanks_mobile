import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../domain/permission_catalogue.dart';
import 'admin_labels.dart';

/// The 26-permission editor of S9.1, grouped by module with job-role presets.
///
/// A preset only replaces the selection; every permission stays adjustable
/// afterwards, and the saved list is whatever the checkboxes hold.
class AdminPermissionsEditor extends StatelessWidget {
  const AdminPermissionsEditor({
    super.key,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
  });

  final Set<Permission> selected;
  final ValueChanged<Set<Permission>> onChanged;
  final bool enabled;

  bool _presetSelected(PermissionPreset preset) =>
      selected.length == preset.permissions.length && selected.containsAll(preset.permissions);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.admin_permissionsHint,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: BkdSpacing.xs),
        Wrap(
          spacing: BkdSpacing.xxs,
          runSpacing: BkdSpacing.xxs,
          children: <Widget>[
            for (final preset in permissionPresets)
              ChoiceChip(
                key: Key('admin_preset_${preset.id}'),
                label: Text(adminPresetLabel(l10n, preset)),
                selected: _presetSelected(preset),
                onSelected: enabled ? (_) => onChanged(<Permission>{...preset.permissions}) : null,
              ),
          ],
        ),
        const SizedBox(height: BkdSpacing.sm),
        Text(
          l10n.admin_selectedCount(selected.length),
          key: const Key('admin_permissions_count'),
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: BkdSpacing.xs),
        for (final module in permissionModuleOrder) ...<Widget>[
          Padding(
            padding: const EdgeInsets.only(top: BkdSpacing.sm, bottom: BkdSpacing.xxs),
            child: Text(
              adminPermissionModuleLabel(l10n, module),
              style: theme.textTheme.titleSmall,
            ),
          ),
          for (final permission in permissionsOfModule(module))
            CheckboxListTile(
              key: Key('admin_permission_${permission.wireName}'),
              contentPadding: EdgeInsets.zero,
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(adminPermissionLabel(l10n, permission)),
              value: selected.contains(permission),
              onChanged: enabled
                  ? (checked) {
                      final Set<Permission> next = <Permission>{...selected};
                      if (checked ?? false) {
                        next.add(permission);
                      } else {
                        next.remove(permission);
                      }
                      onChanged(next);
                    }
                  : null,
            ),
        ],
      ],
    );
  }
}
