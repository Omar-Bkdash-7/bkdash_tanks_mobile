import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../auth/presentation/sign_out_action.dart';
import '../../dashboard/application/dashboard_controller.dart';
import '../../dashboard/presentation/dashboard_section.dart';
import '../../navigation/domain/staff_module.dart';
import '../../navigation/presentation/module_labels.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../preferences/presentation/staff_diagnostics.dart';
import '../../privacy/application/privacy_providers.dart';
import '../application/home_queue_controller.dart';
import 'action_queue_section.dart';
import 'quick_actions_section.dart';

/// The role-aware home of the staff app (design 02, S1).
///
/// Top to bottom: the live dashboard (S1.1), the action queue, the quick
/// actions the claims allow, and the module shortcuts. Pull-to-refresh and a
/// resume re-read all three: the dashboard within its 60 s cache, the queue
/// always.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Design 02: the counts refresh on resume, because an order or a customer
  /// may have arrived while the app was in the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_refresh());
  }

  /// A resume or a pull: the claims may have changed elsewhere, so they are
  /// re-read first, then the two data sections.
  Future<void> _refresh() async {
    await ref.read(permissionsProvider.notifier).refresh();
    await Future.wait<void>(<Future<void>>[
      ref.read(dashboardProvider.notifier).refresh(),
      ref.read(homeQueueProvider.notifier).refresh(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final AppConfig config = ref.watch(effectiveAppConfigProvider);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool rooted = ref.watch(deviceRootedProvider).value ?? false;
    final List<StaffModule> modules = visibleModules(permissions)
        .where((module) => module.id != StaffModuleId.home)
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.staff_app_title),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.account_settings,
            icon: const Icon(Icons.tune),
            onPressed: () => context.push(AppRoutes.settings),
          ),
          IconButton(
            tooltip: l10n.diagnostics_action,
            icon: const Icon(Icons.bug_report_outlined),
            onPressed: () => openStaffDiagnostics(context, ref),
          ),
          IconButton(
            tooltip: l10n.staff_sign_out,
            icon: const Icon(Icons.logout),
            onPressed: () => confirmStaffSignOut(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.all(BkdSpacing.md),
                children: <Widget>[
                  BkdFadeSlideIn(
                    duration: BkdMotion.fast,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(l10n.staff_home_heading, style: theme.textTheme.headlineSmall),
                        const SizedBox(height: BkdSpacing.xs),
                        Text(
                          l10n.staff_home_subtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (rooted) ...<Widget>[
                          const SizedBox(height: BkdSpacing.md),
                          BkdCard(
                            key: const Key('root_warning'),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Icon(
                                  Icons.gpp_maybe_outlined,
                                  color: theme.colorScheme.error,
                                  size: 24,
                                ),
                                const SizedBox(width: BkdSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        l10n.device_root_warning_title,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: BkdSpacing.xxs),
                                      Text(
                                        l10n.device_root_warning_body,
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          color: theme.colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  BkdFadeSlideIn(
                    duration: BkdMotion.fast,
                    delay: BkdMotion.stagger,
                    child: const DashboardSection(),
                  ),
                  const SizedBox(height: BkdSpacing.xl),
                  BkdFadeSlideIn(
                    duration: BkdMotion.fast,
                    delay: BkdMotion.stagger * 2,
                    child: const ActionQueueSection(),
                  ),
                  const SizedBox(height: BkdSpacing.xl),
                  BkdFadeSlideIn(
                    duration: BkdMotion.fast,
                    delay: BkdMotion.stagger * 3,
                    child: const QuickActionsSection(),
                  ),
                  const SizedBox(height: BkdSpacing.xl),
                  BkdFadeSlideIn(
                    duration: BkdMotion.fast,
                    delay: BkdMotion.stagger * 4,
                    child: BkdCard(
                      child: Column(
                        children: <Widget>[
                          BkdKeyValueRow(
                            label: l10n.staff_home_environment,
                            value: config.environment.label,
                          ),
                          const SizedBox(height: BkdSpacing.xs),
                          BkdKeyValueRow(
                            label: l10n.staff_home_origin,
                            value: config.apiBaseUrl.host,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.xl),
                  BkdFadeSlideIn(
                    duration: BkdMotion.fast,
                    delay: BkdMotion.stagger * 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(l10n.staff_modules_title, style: theme.textTheme.titleMedium),
                        const SizedBox(height: BkdSpacing.xxs),
                        Text(
                          l10n.staff_home_open_module,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        if (modules.isEmpty)
                          BkdCard(
                            child: Text(
                              l10n.staff_modules_empty,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          )
                        else
                          for (final module in modules) ...<Widget>[
                            BkdCard(
                              padding: EdgeInsets.zero,
                              child: BkdListTile(
                                leading: Icon(module.icon),
                                title: staffModuleLabel(l10n, module.id),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => context.go(module.route),
                              ),
                            ),
                            const SizedBox(height: BkdSpacing.xs),
                          ],
                      ],
                    ),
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
