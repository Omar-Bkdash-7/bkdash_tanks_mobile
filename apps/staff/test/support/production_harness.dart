import 'dart:typed_data';

import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/app/providers.dart';
import 'package:bkdash_staff/features/inventory/application/inventory_providers.dart';
import 'package:bkdash_staff/features/inventory/data/items_repository.dart';
import 'package:bkdash_staff/features/inventory/domain/item.dart';
import 'package:bkdash_staff/features/inventory/domain/item_image.dart';
import 'package:bkdash_staff/features/inventory/domain/item_write.dart';
import 'package:bkdash_staff/features/production/application/boms_controller.dart';
import 'package:bkdash_staff/features/production/application/equipment_controller.dart';
import 'package:bkdash_staff/features/production/application/fuel_controller.dart';
import 'package:bkdash_staff/features/production/application/reports_controller.dart';
import 'package:bkdash_staff/features/production/application/runs_controller.dart';
import 'package:bkdash_staff/features/production/data/boms_repository.dart';
import 'package:bkdash_staff/features/production/data/equipment_repository.dart';
import 'package:bkdash_staff/features/production/data/fuel_repository.dart';
import 'package:bkdash_staff/features/production/data/production_runs_repository.dart';
import 'package:bkdash_staff/features/production/data/reports_repository.dart';
import 'package:bkdash_staff/features/production/domain/bom.dart';
import 'package:bkdash_staff/features/production/domain/equipment.dart';
import 'package:bkdash_staff/features/production/domain/fuel_log.dart';
import 'package:bkdash_staff/features/production/domain/production_report.dart';
import 'package:bkdash_staff/features/production/domain/production_run.dart';
import 'package:bkdash_staff/features/production/presentation/bom_detail_screen.dart';
import 'package:bkdash_staff/features/production/presentation/bom_form_screen.dart';
import 'package:bkdash_staff/features/production/presentation/boms_screen.dart';
import 'package:bkdash_staff/features/production/presentation/equipment_detail_screen.dart';
import 'package:bkdash_staff/features/production/presentation/equipment_form_screen.dart';
import 'package:bkdash_staff/features/production/presentation/equipment_screen.dart';
import 'package:bkdash_staff/features/production/presentation/fuel_detail_screen.dart';
import 'package:bkdash_staff/features/production/presentation/fuel_form_screen.dart';
import 'package:bkdash_staff/features/production/presentation/fuel_screen.dart';
import 'package:bkdash_staff/features/production/presentation/reports_screen.dart';
import 'package:bkdash_staff/features/production/presentation/run_detail_screen.dart';
import 'package:bkdash_staff/features/production/presentation/run_plan_screen.dart';
import 'package:bkdash_staff/features/production/presentation/runs_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'staff_harness.dart';

/// One piece of equipment in the contract's shape.
Map<String, Object?> equipmentBody({
  String id = 'eq-1',
  String code = 'KILN-1',
  String name = 'Kiln one',
  String type = 'MACHINE',
  String status = 'ACTIVE',
  String? defaultFuelItemId,
  String? notes,
}) => <String, Object?>{
  'equipmentId': id,
  'code': code,
  'name': name,
  'type': type,
  'status': status,
  'defaultFuelItemId': defaultFuelItemId,
  'notes': notes,
};

/// One component line in the contract's shape.
Map<String, Object?> bomLineBody({
  String id = 'bl-1',
  String materialItemId = 'item-1',
  String quantity = '2.500',
  String waste = '0',
}) => <String, Object?>{
  'lineId': id,
  'materialItemId': materialItemId,
  'materialSku': 'STEEL',
  'materialName': 'Steel bar',
  'unitCode': 'KG',
  'quantityPerUnit': quantity,
  'wastePercent': waste,
};

/// One recipe in the contract's shape.
Map<String, Object?> bomBody({
  String id = 'bom-1',
  String status = 'DRAFT',
  int version = 1,
  List<Map<String, Object?>>? lines,
}) => <String, Object?>{
  'bomId': id,
  'itemId': 'item-9',
  'itemSku': 'TANK-500',
  'itemName': 'Water tank 500 L',
  'version': version,
  'status': status,
  'name': 'Tank recipe',
  'notes': null,
  'activatedAt': null,
  'activatedBy': null,
  'lines': lines ?? <Map<String, Object?>>[bomLineBody()],
};

/// One run in the contract's shape.
Map<String, Object?> runBody({
  String id = 'run-1',
  String no = 'RUN-0001',
  String status = 'PLANNED',
  String inventoryStatus = 'NOT_REQUIRED',
  int version = 1,
  String equipmentId = 'eq-1',
  String? bomId = 'bom-1',
}) => <String, Object?>{
  'runId': id,
  'runNo': no,
  'status': status,
  'inventoryStatus': inventoryStatus,
  'inventoryError': null,
  'equipmentId': equipmentId,
  'shift': null,
  'plannedDate': '2026-12-14',
  'businessDate': null,
  'startedAt': null,
  'completedAt': null,
  'salesOrderId': null,
  'materialCostBase': '10.00',
  'extraCostBase': '2.00',
  'totalCostBase': '12.00',
  'note': null,
  'version': version,
  'cancelledAt': null,
  'cancelledBy': null,
  'cancelReason': null,
  'outputs': <Map<String, Object?>>[
    <String, Object?>{
      'lineId': 'ro-1',
      'lineNo': 1,
      'itemId': 'item-9',
      'itemSku': 'TANK-500',
      'itemName': 'Water tank 500 L',
      'unitCode': 'PCS',
      'bomId': bomId,
      'goodQty': '10.000',
      'rejectQty': '0.000',
      'allocationWeight': null,
      'unitCostBase': null,
      'totalCostBase': null,
    },
  ],
  'materials': <Map<String, Object?>>[
    <String, Object?>{
      'lineId': 'rm-1',
      'materialItemId': 'item-1',
      'materialSku': 'STEEL',
      'materialName': 'Steel bar',
      'unitCode': 'KG',
      'plannedQty': '25.000',
      'actualQty': '25.000',
      'unitCostBase': null,
      'totalCostBase': null,
    },
  ],
};

/// One fuel record in the contract's shape.
Map<String, Object?> fuelBody({
  String id = 'fuel-1',
  String status = 'CONFIRMED',
  String inventoryStatus = 'APPLIED',
  String? equipmentCode = 'KILN-1',
  String? voidReason,
}) => <String, Object?>{
  'usageId': id,
  'equipmentId': 'eq-1',
  'equipmentCode': equipmentCode,
  'fuelItemId': 'item-1',
  'fuelSku': 'DIESEL',
  'fuelName': 'Diesel',
  'unitCode': 'L',
  'quantity': '20.000',
  'businessDate': '2026-12-14',
  'runId': null,
  'hoursRun': '4.000',
  'status': status,
  'inventoryStatus': inventoryStatus,
  'unitCostBase': '1.00',
  'totalCostBase': '20.00',
  'note': null,
  'voidedAt': null,
  'voidedBy': null,
  'voidReason': voidReason,
};

/// A run source over a fixed list that records every transition.
final class FakeRuns implements ProductionRunsSource {
  FakeRuns({List<Map<String, Object?>>? rows, this.failure, this.startFailure})
    : rows = rows ?? <Map<String, Object?>>[runBody()];

  final List<Map<String, Object?>> rows;

  /// Thrown by every write when set (a 409, a 403, and so on).
  AppFailure? failure;
  AppFailure? startFailure;

  int calls = 0;
  String? lastStatusFilter;
  RunPlan? lastPlan;
  RunActuals? lastActuals;
  RunCompletion? lastCompletion;
  String? lastStartedId;
  String? lastCancelledId;
  String? lastCancelReason;
  String? lastResentId;
  String? lastReversedId;
  String? lastReverseReason;
  final List<String> keys = <String>[];

  ProductionRun _run(
    String id, {
    RunStatus status = RunStatus.planned,
    RunInventoryStatus inventory = RunInventoryStatus.notRequired,
    int version = 1,
  }) {
    return ProductionRun.fromJson(
      runBody(
        id: id,
        status: status.wireName,
        inventoryStatus: inventory.wireName,
        version: version,
      ),
    );
  }

  @override
  Future<RunPage> list({
    RunStatus? status,
    RunInventoryStatus? inventoryStatus,
    String? equipmentId,
    BusinessDate? from,
    BusinessDate? to,
    int limit = 20,
    int offset = 0,
  }) async {
    calls++;
    lastStatusFilter = status?.wireName;
    if (failure != null) throw failure!;
    return RunPage.fromJson(<String, Object?>{
      'runs': rows.skip(offset).take(limit).toList(),
      'total': rows.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<ProductionRun> get(String runId) async => ProductionRun.fromJson(rows.first);

  @override
  Future<ProductionRun> create(RunPlan plan, {required String idempotencyKey}) async {
    keys.add(idempotencyKey);
    lastPlan = plan;
    if (failure != null) throw failure!;
    return _run('run-new');
  }

  @override
  Future<ProductionRun> update(
    String runId,
    RunActuals actuals, {
    required String idempotencyKey,
  }) async {
    keys.add(idempotencyKey);
    lastActuals = actuals;
    if (failure != null) throw failure!;
    return _run(runId, version: actuals.expectedVersion + 1);
  }

  @override
  Future<ProductionRun> start(String runId, {required String idempotencyKey}) async {
    keys.add(idempotencyKey);
    lastStartedId = runId;
    if (startFailure != null) throw startFailure!;
    if (failure != null) throw failure!;
    return _run(runId, status: RunStatus.inProgress);
  }

  @override
  Future<ProductionRun> complete(
    String runId,
    RunCompletion completion, {
    required String idempotencyKey,
  }) async {
    keys.add(idempotencyKey);
    lastCompletion = completion;
    if (failure != null) throw failure!;
    return _run(
      runId,
      status: RunStatus.completed,
      inventory: RunInventoryStatus.pending,
      version: 3,
    );
  }

  @override
  Future<ProductionRun> cancel(
    String runId, {
    String? reason,
    required String idempotencyKey,
  }) async {
    keys.add(idempotencyKey);
    lastCancelledId = runId;
    lastCancelReason = reason;
    if (failure != null) throw failure!;
    return _run(runId, status: RunStatus.cancelled);
  }

  @override
  Future<ProductionRun> resend(String runId, {required String idempotencyKey}) async {
    keys.add(idempotencyKey);
    lastResentId = runId;
    if (failure != null) throw failure!;
    return _run(runId, status: RunStatus.completed, inventory: RunInventoryStatus.pending);
  }

  @override
  Future<ProductionRun> reverse(
    String runId, {
    String? reason,
    required String idempotencyKey,
  }) async {
    keys.add(idempotencyKey);
    lastReversedId = runId;
    lastReverseReason = reason;
    if (failure != null) throw failure!;
    return _run(runId, status: RunStatus.reversed);
  }
}

/// A fuel source over a fixed list.
final class FakeFuel implements FuelSource {
  FakeFuel({List<Map<String, Object?>>? rows}) : rows = rows ?? <Map<String, Object?>>[fuelBody()];

  final List<Map<String, Object?>> rows;
  FuelStatus? lastStatus;
  FuelWrite? lastWrite;
  String? lastVoidedId;
  String? lastVoidReason;
  final List<String> keys = <String>[];

  @override
  Future<FuelPage> list({
    String? equipmentId,
    String? runId,
    FuelStatus? status,
    RunInventoryStatus? inventoryStatus,
    BusinessDate? from,
    BusinessDate? to,
    int limit = 20,
    int offset = 0,
  }) async {
    lastStatus = status;
    return FuelPage.fromJson(<String, Object?>{
      'logs': rows.skip(offset).take(limit).toList(),
      'total': rows.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<FuelLog> get(String usageId) async => FuelLog.fromJson(rows.first);

  @override
  Future<FuelLog> create(FuelWrite write, {required String idempotencyKey}) async {
    keys.add(idempotencyKey);
    lastWrite = write;
    return FuelLog.fromJson(fuelBody(id: 'fuel-new'));
  }

  @override
  Future<FuelLog> voidUsage(
    String usageId, {
    String? reason,
    required String idempotencyKey,
  }) async {
    keys.add(idempotencyKey);
    lastVoidedId = usageId;
    lastVoidReason = reason;
    return FuelLog.fromJson(fuelBody(id: usageId, status: 'VOIDED', voidReason: reason));
  }
}

/// A report source with one row per report.
final class FakeReports implements ReportsSource {
  @override
  Future<WasteReport> waste({
    required BusinessDate from,
    required BusinessDate to,
    String? equipmentId,
    String? itemId,
  }) async => WasteReport.fromJson(<String, Object?>{
    'from': from.iso8601,
    'to': to.iso8601,
    'rows': <Map<String, Object?>>[
      <String, Object?>{
        'runId': 'run-1',
        'runNo': 'RUN-0001',
        'businessDate': '2026-12-14',
        'equipmentId': 'eq-1',
        'materialItemId': 'item-1',
        'materialSku': 'STEEL',
        'materialName': 'Steel bar',
        'unitCode': 'KG',
        'plannedQty': '25.000',
        'actualQty': '27.000',
        'wasteQty': '2.000',
        'wastePercent': '8',
      },
    ],
    'totals': <String, Object?>{'plannedQty': '25.000', 'actualQty': '27.000', 'wasteQty': '2.000'},
  });

  @override
  Future<OutputReport> output({
    required BusinessDate from,
    required BusinessDate to,
    String? equipmentId,
    String? itemId,
  }) async => OutputReport.fromJson(<String, Object?>{
    'from': from.iso8601,
    'to': to.iso8601,
    'rows': <Map<String, Object?>>[
      <String, Object?>{
        'itemId': 'item-9',
        'itemSku': 'TANK-500',
        'itemName': 'Water tank 500 L',
        'unitCode': 'PCS',
        'goodQty': '10.000',
        'rejectQty': '1.000',
        'runs': 2,
        'totalCostBase': '120.00',
      },
    ],
    'totals': <String, Object?>{'goodQty': '10.000', 'rejectQty': '1.000'},
  });

  @override
  Future<FuelReport> fuel({
    required BusinessDate from,
    required BusinessDate to,
    String? equipmentId,
    String? itemId,
  }) async => FuelReport.fromJson(<String, Object?>{
    'from': from.iso8601,
    'to': to.iso8601,
    'rows': <Map<String, Object?>>[
      <String, Object?>{
        'equipmentId': 'eq-1',
        'equipmentCode': 'KILN-1',
        'equipmentName': 'Kiln one',
        'fuelItemId': 'item-1',
        'fuelSku': 'DIESEL',
        'unitCode': 'L',
        'quantity': '20.000',
        'totalCostBase': '20.00',
        'logs': 1,
      },
    ],
    'totals': <String, Object?>{'quantity': '20.000', 'totalCostBase': '20.00'},
  });
}

/// An equipment source over a fixed list that records every request.
final class FakeEquipment implements EquipmentSource {
  FakeEquipment({List<Map<String, Object?>>? rows, this.failure})
    : rows = rows ?? <Map<String, Object?>>[equipmentBody()];

  final List<Map<String, Object?>> rows;
  AppFailure? failure;

  int calls = 0;
  String? lastSearch;
  EquipmentType? lastType;
  bool lastIncludeRetired = false;
  EquipmentWrite? lastCreate;
  EquipmentWrite? lastUpdate;
  String? lastUpdatedId;
  final List<String> keys = <String>[];

  @override
  Future<EquipmentPage> list({
    String? search,
    EquipmentType? type,
    bool includeRetired = false,
    int limit = 20,
    int offset = 0,
  }) async {
    calls++;
    lastSearch = search;
    lastType = type;
    lastIncludeRetired = includeRetired;
    if (failure != null) throw failure!;
    final String term = (search ?? '').toLowerCase();
    final List<Map<String, Object?>> matched = rows
        .where(
          (row) =>
              (term.isEmpty ||
                  (row['name']! as String).toLowerCase().contains(term) ||
                  (row['code']! as String).toLowerCase().contains(term)) &&
              (type == null || row['type'] == type.wireName) &&
              (includeRetired || row['status'] != 'RETIRED'),
        )
        .toList();
    return EquipmentPage.fromJson(<String, Object?>{
      'equipment': matched.skip(offset).take(limit).toList(),
      'total': matched.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<Equipment> get(String equipmentId) async {
    final Map<String, Object?> row = rows.firstWhere(
      (row) => row['equipmentId'] == equipmentId,
      orElse: () => rows.first,
    );
    return Equipment.fromJson(row);
  }

  @override
  Future<Equipment> create(EquipmentWrite write, {required String idempotencyKey}) async {
    lastCreate = write;
    keys.add(idempotencyKey);
    return Equipment.fromJson(<String, Object?>{
      ...equipmentBody(),
      'equipmentId': 'eq-new',
      'code': write.code,
      'name': write.name,
      'type': write.type.wireName,
    });
  }

  @override
  Future<Equipment> update(
    String equipmentId,
    EquipmentWrite write, {
    required String idempotencyKey,
  }) async {
    lastUpdate = write;
    lastUpdatedId = equipmentId;
    keys.add(idempotencyKey);
    return Equipment.fromJson(<String, Object?>{
      ...equipmentBody(id: equipmentId),
      'code': write.code,
      'name': write.name,
      'type': write.type.wireName,
      'status': write.status?.wireName ?? 'ACTIVE',
    });
  }
}

/// A recipe source over a fixed list that records every request.
final class FakeBoms implements BomsSource {
  FakeBoms({List<Map<String, Object?>>? rows, this.failure})
    : rows = rows ?? <Map<String, Object?>>[bomBody()];

  final List<Map<String, Object?>> rows;
  AppFailure? failure;

  int calls = 0;
  String? lastItemId;
  BomStatus? lastStatus;
  BomWrite? lastCreate;
  BomWrite? lastUpdate;
  String? lastUpdatedId;
  String? lastActivatedId;
  final List<String> keys = <String>[];

  @override
  Future<BomPage> list({String? itemId, BomStatus? status, int limit = 20, int offset = 0}) async {
    calls++;
    lastItemId = itemId;
    lastStatus = status;
    if (failure != null) throw failure!;
    final List<Map<String, Object?>> matched = rows
        .where(
          (row) =>
              (itemId == null || row['itemId'] == itemId) &&
              (status == null || row['status'] == status.wireName),
        )
        .toList();
    return BomPage.fromJson(<String, Object?>{
      'boms': matched.skip(offset).take(limit).toList(),
      'total': matched.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<Bom> get(String bomId) async {
    final Map<String, Object?> row = rows.firstWhere(
      (row) => row['bomId'] == bomId,
      orElse: () => rows.first,
    );
    return Bom.fromJson(row);
  }

  @override
  Future<Bom> create(BomWrite write, {required String idempotencyKey}) async {
    lastCreate = write;
    keys.add(idempotencyKey);
    return Bom.fromJson(<String, Object?>{...bomBody(), 'bomId': 'bom-new'});
  }

  @override
  Future<Bom> update(String bomId, BomWrite write, {required String idempotencyKey}) async {
    lastUpdate = write;
    lastUpdatedId = bomId;
    keys.add(idempotencyKey);
    return Bom.fromJson(<String, Object?>{...bomBody(id: bomId), 'version': 2});
  }

  @override
  Future<Bom> activate(String bomId, {required String idempotencyKey}) async {
    lastActivatedId = bomId;
    keys.add(idempotencyKey);
    return Bom.fromJson(<String, Object?>{...bomBody(id: bomId), 'status': 'ACTIVE'});
  }
}

/// The items the picker offers.
final class FakeProductionItems implements ItemsSource {
  @override
  Future<ItemPage> list({
    String? search,
    ItemType? type,
    String? categoryId,
    bool includeArchived = false,
    int limit = 20,
    int offset = 0,
  }) async {
    return ItemPage.fromJson(<String, Object?>{
      'items': <Map<String, Object?>>[
        <String, Object?>{
          'itemId': 'item-1',
          'sku': 'STEEL',
          'name': 'Steel bar',
          'type': 'RAW_MATERIAL',
          'unitCode': 'KG',
          'isActive': true,
          'version': 1,
        },
        <String, Object?>{
          'itemId': 'item-9',
          'sku': 'TANK-500',
          'name': 'Water tank 500 L',
          'type': 'FINISHED_GOOD',
          'unitCode': 'PCS',
          'isActive': true,
          'version': 1,
        },
      ],
      'total': 2,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<Item> create(ItemWrite write, {required String idempotencyKey}) =>
      throw UnimplementedError();

  @override
  Future<Item> update(
    String itemId,
    ItemWrite write, {
    required ItemIdentity baseline,
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<Item> archive(String itemId, {required String idempotencyKey}) =>
      throw UnimplementedError();

  @override
  Future<ItemImageUpload> uploadImage(
    Uint8List bytes,
    String contentType, {
    required String idempotencyKey,
  }) => throw UnimplementedError();
}

Future<GoRouter> pumpProduction(
  WidgetTester tester, {
  String location = '/production',
  EquipmentSource? equipment,
  BomsSource? boms,
  ItemsSource? items,
  ProductionRunsSource? runs,
  FuelSource? fuel,
  ReportsSource? reports,
  SystemConfig? config,
  Clock? clock,
  List<String> permissions = const <String>['production:read', 'production:write'],
  Size size = const Size(900, 2200),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final AuthModule module = staffAuthModule(session: staffSession(permissions: permissions));
  addTearDown(module.dispose);
  await module.controller.restore();
  SharedPreferences.setMockInitialValues(<String, Object>{});

  final GoRouter router = GoRouter(
    initialLocation: location,
    routes: <RouteBase>[
      GoRoute(
        path: '/production',
        builder: (context, state) => const EquipmentScreen(),
        routes: <RouteBase>[
          GoRoute(path: 'new', builder: (context, state) => const EquipmentFormScreen()),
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
            builder: (context, state) => const FuelScreen(),
            routes: <RouteBase>[
              GoRoute(path: 'new', builder: (context, state) => const FuelFormScreen()),
              GoRoute(
                path: ':usageId',
                builder: (context, state) =>
                    FuelDetailScreen(usageId: state.pathParameters['usageId']!),
              ),
            ],
          ),
          GoRoute(path: 'reports', builder: (context, state) => const ReportsScreen()),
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
                    builder: (context, state) =>
                        BomFormScreen(bomId: state.pathParameters['bomId']),
                  ),
                ],
              ),
            ],
          ),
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
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        authModuleProvider.overrideWithValue(module),
        equipmentRepositoryProvider.overrideWithValue(equipment ?? FakeEquipment()),
        bomsRepositoryProvider.overrideWithValue(boms ?? FakeBoms()),
        productionRunsRepositoryProvider.overrideWithValue(runs ?? FakeRuns()),
        fuelRepositoryProvider.overrideWithValue(fuel ?? FakeFuel()),
        reportsRepositoryProvider.overrideWithValue(reports ?? FakeReports()),
        itemsRepositoryProvider.overrideWithValue(items ?? FakeProductionItems()),
        systemConfigProvider.overrideWith((ref) async => config ?? staffTestConfig()),
        if (clock != null) clockProvider.overrideWithValue(clock),
      ],
      child: MaterialApp.router(
        theme: BkdTheme.light(brand: BkdBrand.staff),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}
