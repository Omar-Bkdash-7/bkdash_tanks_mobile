import 'package:go_router/go_router.dart';

import '../../features/production/presentation/bom_detail_screen.dart';
import '../../features/production/presentation/bom_form_screen.dart';
import '../../features/production/presentation/boms_screen.dart';
import '../../features/production/presentation/equipment_detail_screen.dart';
import '../../features/production/presentation/equipment_form_screen.dart';
import '../../features/production/presentation/equipment_screen.dart';
import '../../features/production/presentation/fuel_detail_screen.dart';
import '../../features/production/presentation/fuel_form_screen.dart';
import '../../features/production/presentation/fuel_screen.dart';
import '../../features/production/presentation/reports_screen.dart';
import '../../features/production/presentation/run_detail_screen.dart';
import '../../features/production/presentation/run_plan_screen.dart';
import '../../features/production/presentation/runs_screen.dart';
import '../routes.dart';

/// The production branch: equipment opens the tab, with recipes, runs, fuel
/// and the reports nested under it.
StatefulShellBranch productionBranch() => StatefulShellBranch(
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.production,
      builder: (context, state) => const EquipmentScreen(),
      routes: <RouteBase>[
        // The static segment comes before the `:equipmentId` route
        // that would otherwise swallow it.
        GoRoute(path: 'new', builder: (context, state) => const EquipmentFormScreen()),
        GoRoute(
          path: 'boms',
          builder: (context, state) => const BomsScreen(),
          routes: <RouteBase>[
            GoRoute(path: 'new', builder: (context, state) => const BomFormScreen()),
            GoRoute(
              path: ':bomId',
              builder: (context, state) => BomDetailScreen(bomId: state.pathParameters['bomId']!),
              routes: <RouteBase>[
                GoRoute(
                  path: 'edit',
                  builder: (context, state) => BomFormScreen(bomId: state.pathParameters['bomId']),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: 'runs',
          builder: (context, state) => const RunsScreen(),
          routes: <RouteBase>[
            GoRoute(path: 'new', builder: (context, state) => const RunPlanScreen()),
            GoRoute(
              path: ':runId',
              builder: (context, state) => RunDetailScreen(runId: state.pathParameters['runId']!),
            ),
          ],
        ),
        GoRoute(
          path: 'fuel',
          builder: (context, state) =>
              FuelScreen(equipmentId: state.uri.queryParameters['equipmentId']),
          routes: <RouteBase>[
            GoRoute(
              path: 'new',
              builder: (context, state) =>
                  FuelFormScreen(equipmentId: state.uri.queryParameters['equipmentId']),
            ),
            GoRoute(
              path: ':usageId',
              builder: (context, state) =>
                  FuelDetailScreen(usageId: state.pathParameters['usageId']!),
            ),
          ],
        ),
        GoRoute(path: 'reports', builder: (context, state) => const ReportsScreen()),
        GoRoute(
          path: ':equipmentId',
          builder: (context, state) =>
              EquipmentDetailScreen(equipmentId: state.pathParameters['equipmentId']!),
          routes: <RouteBase>[
            GoRoute(
              path: 'edit',
              builder: (context, state) =>
                  EquipmentFormScreen(equipmentId: state.pathParameters['equipmentId']),
            ),
          ],
        ),
      ],
    ),
  ],
);
