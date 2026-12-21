import 'package:go_router/go_router.dart';

import '../../features/home/presentation/home_screen.dart';
import '../routes.dart';
import 'inventory_routes.dart';
import 'more_routes.dart';
import 'production_routes.dart';
import 'sales_routes.dart';

/// The five destinations of the staff shell, in the order the navigation bar
/// shows them: Home, Sales, Inventory, Production and More.
List<StatefulShellBranch> staffShellBranches() => <StatefulShellBranch>[
  StatefulShellBranch(
    routes: <RouteBase>[
      GoRoute(path: AppRoutes.home, builder: (context, state) => const HomeScreen()),
    ],
  ),
  salesBranch(),
  inventoryBranch(),
  productionBranch(),
  moreBranch(),
];
