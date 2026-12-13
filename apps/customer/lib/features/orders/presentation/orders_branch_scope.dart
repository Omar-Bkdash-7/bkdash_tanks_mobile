import 'package:flutter/widgets.dart';

/// Whether the Orders branch is the one the customer is looking at.
///
/// The shell already knows the current branch; a plain inherited value shares
/// it without a provider the orders screen would have to watch. The value is
/// read in the listener that records seen statuses, not for layout, so a
/// change does not need to rebuild the branch.
class OrdersBranchScope extends InheritedWidget {
  const OrdersBranchScope({super.key, required this.visible, required super.child});

  /// True while the Orders tab is the selected bottom-bar destination.
  final bool visible;

  /// The current value, without registering a dependency.
  static bool visibleOf(BuildContext context) {
    return context.getInheritedWidgetOfExactType<OrdersBranchScope>()?.visible ?? false;
  }

  @override
  bool updateShouldNotify(OrdersBranchScope oldWidget) => visible != oldWidget.visible;
}
