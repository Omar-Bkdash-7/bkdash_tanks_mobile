import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';

/// The five quick actions of design 02, each shown only with its permission.
///
/// A persona without `sales:pay` does not see "Record payment" greyed out: the
/// action is absent, because a disabled button still teaches a job the user
/// cannot do. The action opens its module route; the module screen owns the
/// form, and the server still authorises every write.
class QuickActionsSection extends ConsumerWidget {
  const QuickActionsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    if (permissions == null) return const SizedBox.shrink();

    final List<_QuickAction> actions = <_QuickAction>[
      _QuickAction(
        label: l10n.home_quick_newInvoice,
        icon: Icons.note_add_outlined,
        permission: Permission.salesWrite,
        location: '${AppRoutes.sales}?action=new-invoice',
      ),
      _QuickAction(
        label: l10n.home_quick_recordPayment,
        icon: Icons.payments_outlined,
        permission: Permission.salesPay,
        location: '${AppRoutes.sales}?action=record-payment',
      ),
      _QuickAction(
        label: l10n.home_quick_cashSale,
        icon: Icons.point_of_sale_outlined,
        permission: Permission.salesPay,
        location: '${AppRoutes.sales}?action=cash-sale',
      ),
      _QuickAction(
        label: l10n.home_quick_stockCheck,
        icon: Icons.inventory_outlined,
        permission: Permission.inventoryRead,
        location: '${AppRoutes.inventory}?action=stock-check',
      ),
      _QuickAction(
        label: l10n.home_quick_attendance,
        icon: Icons.badge_outlined,
        permission: Permission.hrWrite,
        location: '${AppRoutes.hr}?action=attendance',
      ),
    ];

    final List<_QuickAction> visible = <_QuickAction>[
      for (final action in actions)
        if (permissions.can(action.permission)) action,
    ];
    if (visible.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(l10n.home_quick_title, style: theme.textTheme.titleMedium),
        const SizedBox(height: BkdSpacing.sm),
        Wrap(
          spacing: BkdSpacing.xs,
          runSpacing: BkdSpacing.xs,
          children: <Widget>[
            for (final action in visible)
              BkdButton(
                key: Key('quick_${action.location}'),
                label: action.label,
                icon: action.icon,
                variant: BkdButtonVariant.secondary,
                onPressed: () => context.go(action.location),
              ),
          ],
        ),
      ],
    );
  }
}

final class _QuickAction {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.permission,
    required this.location,
  });

  final String label;
  final IconData icon;
  final Permission permission;
  final String location;
}
