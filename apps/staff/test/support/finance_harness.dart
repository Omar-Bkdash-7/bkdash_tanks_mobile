import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/app/providers.dart';
import 'package:bkdash_staff/features/finance/application/accounts_controller.dart';
import 'package:bkdash_staff/features/finance/data/accounts_repository.dart';
import 'package:bkdash_staff/features/finance/domain/account.dart';
import 'package:bkdash_staff/features/finance/presentation/account_form_screen.dart';
import 'package:bkdash_staff/features/finance/presentation/accounts_screen.dart';
import 'package:bkdash_staff/features/privacy/application/privacy_providers.dart';
import 'package:bkdash_staff/features/privacy/data/screen_privacy.dart';
import 'package:bkdash_staff/features/privacy/presentation/sensitive_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'staff_harness.dart';

/// One finance account in the contract's shape.
Map<String, Object?> financeAccountBody({
  String id = 'acc-1',
  String code = 'CASH-SYP',
  String name = 'Main cashbox',
  String type = 'CASH',
  String currency = 'SYP',
  String openingBalance = '1000000.00',
  String openingDate = '2026-01-01',
  bool isDefault = true,
  bool isActive = true,
  String balance = '1500000.00',
  String createdAt = '2026-01-01T09:00:00.000Z',
  String updatedAt = '2026-01-01T09:00:00.000Z',
}) => <String, Object?>{
  'accountId': id,
  'code': code,
  'name': name,
  'type': type,
  'currency': currency,
  'openingBalance': openingBalance,
  'openingDate': openingDate,
  'isDefault': isDefault,
  'isActive': isActive,
  'balance': balance,
  'createdAt': createdAt,
  'updatedAt': updatedAt,
};

/// A finance accounts source over mutable rows that records every request.
final class FakeFinanceAccounts implements AccountsSource {
  FakeFinanceAccounts({List<Map<String, Object?>>? rows, this.listFailure, this.createFailure})
    : rows =
          rows ??
          <Map<String, Object?>>[
            financeAccountBody(),
            financeAccountBody(
              id: 'acc-2',
              code: 'BANK-USD',
              name: 'Bank in USD',
              type: 'BANK',
              currency: 'USD',
              openingBalance: '100.00',
              isDefault: false,
              balance: '250.00',
            ),
          ];

  final List<Map<String, Object?>> rows;
  AppFailure? listFailure;
  AppFailure? createFailure;

  int listCalls = 0;
  String? lastCurrency;
  FinanceAccountType? lastType;
  bool? lastIsActive;
  int lastLimit = 20;
  int lastOffset = 0;
  FinanceAccountCreateWrite? lastCreate;
  final List<String> keys = <String>[];

  @override
  Future<FinanceAccountPage> list({
    String? currency,
    FinanceAccountType? type,
    bool? isActive,
    int limit = 20,
    int offset = 0,
  }) async {
    listCalls++;
    lastCurrency = currency;
    lastType = type;
    lastIsActive = isActive;
    lastLimit = limit;
    lastOffset = offset;
    final AppFailure? thrown = listFailure;
    if (thrown != null) throw thrown;
    final List<Map<String, Object?>> matched = rows
        .where(
          (row) =>
              (currency == null || row['currency'] == currency) &&
              (type == null || row['type'] == type.wireName) &&
              (isActive == null || row['isActive'] == isActive),
        )
        .toList();
    return FinanceAccountPage.fromJson(<String, Object?>{
      'accounts': matched.skip(offset).take(limit).toList(),
      'total': matched.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<FinanceAccount> create(
    FinanceAccountCreateWrite write, {
    required String idempotencyKey,
  }) async {
    lastCreate = write;
    keys.add(idempotencyKey);
    final AppFailure? thrown = createFailure;
    if (thrown != null) throw thrown;
    final Map<String, Object?> row = financeAccountBody(
      id: 'acc-new',
      code: write.code,
      name: write.name,
      type: write.type.wireName,
      currency: write.currency,
      openingBalance: write.openingBalance,
      openingDate: write.openingDate.iso8601,
      isDefault: write.isDefault,
      balance: write.openingBalance,
    );
    rows.add(row);
    return FinanceAccount.fromJson(row);
  }
}

final class _NoopScreenPrivacy implements ScreenPrivacy {
  @override
  Future<void> setSecure(bool secure) async {}
}

/// Mounts the finance routes over a real session, theme, localizations and
/// router, so permissions and pulls behave as in the app.
Future<GoRouter> pumpFinance(
  WidgetTester tester, {
  String location = '/more/finance',
  FakeFinanceAccounts? accounts,
  SystemConfig? config,
  List<String> permissions = const <String>['finance:read', 'finance:write'],
  Size size = const Size(900, 1800),
  DateTime? now,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final AuthModule module = staffAuthModule(session: staffSession(permissions: permissions));
  addTearDown(module.dispose);
  await module.controller.restore();

  final GoRouter router = GoRouter(
    initialLocation: location,
    routes: <RouteBase>[
      GoRoute(
        path: '/more/finance',
        builder: (context, state) => const SensitiveScreen(child: AccountsScreen()),
        routes: <RouteBase>[
          GoRoute(
            path: 'new',
            builder: (context, state) => const SensitiveScreen(child: AccountFormScreen()),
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
        accountsRepositoryProvider.overrideWithValue(accounts ?? FakeFinanceAccounts()),
        systemConfigProvider.overrideWith((ref) async => config ?? staffTestConfig()),
        clockProvider.overrideWithValue(FixedClock(now ?? DateTime.utc(2026, 5, 10, 9))),
        screenPrivacyProvider.overrideWithValue(_NoopScreenPrivacy()),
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
