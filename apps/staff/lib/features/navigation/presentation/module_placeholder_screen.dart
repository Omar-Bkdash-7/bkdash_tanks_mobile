import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../domain/staff_module.dart';
import 'module_labels.dart';

/// The guarded landing of a module whose feature screens arrive in S1–S8.
///
/// It is deliberately not a dead link: the route exists, the permission guard
/// has already run and the title is the module's own localised name.
class ModulePlaceholderScreen extends StatelessWidget {
  const ModulePlaceholderScreen({super.key, required this.module});

  final StaffModuleId module;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final StaffModule entry = staffModules.firstWhere((candidate) => candidate.id == module);
    final String label = staffModuleLabel(l10n, module);

    return Scaffold(
      appBar: AppBar(title: Text(label)),
      body: SafeArea(
        child: BkdEmptyState(icon: entry.icon, message: l10n.staff_module_placeholder_body(label)),
      ),
    );
  }
}
