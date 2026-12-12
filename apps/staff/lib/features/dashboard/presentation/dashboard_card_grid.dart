import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';

/// The dashboard's card layout: two columns from 560 px, one below.
///
/// The cards and their placeholders share this grid, so the home does not jump
/// when the figures replace the skeletons.
class DashboardCardGrid extends StatelessWidget {
  const DashboardCardGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final double cardWidth = width >= 560 ? (width - BkdSpacing.sm) / 2 : width;
        return Wrap(
          spacing: BkdSpacing.sm,
          runSpacing: BkdSpacing.sm,
          children: <Widget>[
            for (final Widget child in children) SizedBox(width: cardWidth, child: child),
          ],
        );
      },
    );
  }
}
