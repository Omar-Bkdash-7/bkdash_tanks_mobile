import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/features/sales/domain/customer.dart';
import 'package:bkdash_staff/features/sales/presentation/sales_customer_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const Customer _acme = Customer(
  customerId: 'c-1',
  code: 'C-001',
  type: CustomerType.wholesale,
  status: CustomerStatus.active,
  name: 'Acme Trading',
);

Future<void> _pumpPicker(
  WidgetTester tester, {
  required TextEditingController search,
  required List<Customer> results,
  bool searching = false,
  String? error,
  String? selectedLabel,
  VoidCallback? onSearch,
  ValueChanged<Customer>? onSelect,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: BkdTheme.light(brand: BkdBrand.staff),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: SalesCustomerPicker(
          search: search,
          searchKey: const Key('test_customer_search'),
          resultKeyPrefix: 'test_customer',
          label: 'Customer',
          hint: 'Search by name or phone',
          selectedLabel: selectedLabel,
          results: results,
          searching: searching,
          error: error,
          onSearch: onSearch ?? () {},
          onSelect: onSelect ?? (_) {},
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  late TextEditingController search;

  setUp(() => search = TextEditingController());
  tearDown(() => search.dispose());

  testWidgets('searches on submit and on the search button', (tester) async {
    int searches = 0;
    await _pumpPicker(
      tester,
      search: search,
      results: const <Customer>[],
      onSearch: () => searches++,
    );

    await tester.enterText(find.byKey(const Key('test_customer_search')), 'acme');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    expect(searches, 1);

    await tester.tap(find.byIcon(Icons.search));
    await tester.pump();
    expect(searches, 2);
  });

  testWidgets('shows the selected customer, the hits and their keys', (tester) async {
    Customer? selected;
    await _pumpPicker(
      tester,
      search: search,
      selectedLabel: 'Acme Trading · C-001',
      results: const <Customer>[_acme],
      onSelect: (customer) => selected = customer,
    );

    expect(find.text('Acme Trading · C-001'), findsOneWidget);
    expect(find.text('Acme Trading'), findsOneWidget);
    expect(find.text('C-001 · WHOLESALE'), findsOneWidget);
    expect(find.byKey(const Key('test_customer_c-1')), findsOneWidget);

    await tester.tap(find.byKey(const Key('test_customer_c-1')));
    await tester.pump();
    expect(selected?.customerId, 'c-1');
  });

  testWidgets('shows progress and an error without hiding the hits', (tester) async {
    await _pumpPicker(
      tester,
      search: search,
      results: const <Customer>[_acme],
      searching: true,
      error: 'No customer matched',
    );

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('No customer matched'), findsOneWidget);
    expect(find.byKey(const Key('test_customer_c-1')), findsOneWidget);
  });
}
