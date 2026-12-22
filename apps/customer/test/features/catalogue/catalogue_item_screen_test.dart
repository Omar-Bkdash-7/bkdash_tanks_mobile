import 'package:bkdash_customer/app/formatting.dart';
import 'package:bkdash_customer/features/cart/application/cart_controller.dart';
import 'package:bkdash_customer/features/cart/domain/cart_line.dart';
import 'package:bkdash_customer/features/catalogue/domain/catalog_item.dart';
import 'package:bkdash_customer/features/catalogue/presentation/catalogue_item_screen.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/memory_cart_store.dart';
import 'catalogue_fixture.dart';

void main() {
  Future<ProviderContainer> pumpItem(WidgetTester tester, {CatalogItem? item}) async {
    // Tall enough that the whole detail is built at once: the estimate and the
    // primary action are part of what these tests assert, not off-screen.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final CatalogItem subject = item ?? catalogItem();
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          moneyScaleProvider.overrideWithValue(testMoneyScale()),
          cartOwnerProvider.overrideWithValue('user-1'),
          cartStoreProvider.overrideWithValue(MemoryCartStore()),
          // The production formatter wraps numbers in bidi isolates, which are
          // right on screen but would make every exact-string expectation here
          // compare invisible characters too.
          moneyFormatterProvider.overrideWithValue(const MoneyFormatter(isolateNumbers: false)),
        ],
        child: MaterialApp(
          theme: BkdTheme.light(brand: BkdBrand.customer),
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: CatalogueItemScreen(sku: subject.sku, initial: subject),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(CatalogueItemScreen)));
  }

  testWidgets('shows the tiers, the matching unit price and an estimate', (tester) async {
    await pumpItem(tester);

    expect(find.text('Cement 50 kg'), findsWidgets);
    expect(find.text('SKU: CEM-50'), findsOneWidget);
    expect(find.text('Quantity pricing'), findsOneWidget);
    expect(find.text('From 10'), findsOneWidget);
    expect(find.text('From 100'), findsOneWidget);
    expect(find.text('90.00 SYP'), findsOneWidget);
    expect(find.text('80.50 SYP'), findsOneWidget);
    expect(find.text('Estimated total'), findsOneWidget);
    // Unit price, the first tier row, and the estimate.
    expect(find.text('100.00 SYP'), findsNWidgets(3));
    expect(
      find.text('The factory confirms the final price when the order is placed.'),
      findsOneWidget,
    );
  });

  testWidgets('shows the picture when the item has a signed link', (tester) async {
    await pumpItem(
      tester,
      item: catalogItem(
        imageKey: 'items/item-1.png',
        imageUrl: 'https://media.example/items/item-1.png',
      ),
    );

    expect(find.byKey(const Key('catalogue_item_detail_image')), findsOneWidget);
  });

  testWidgets('a quantity in the next tier changes the unit price and total', (tester) async {
    await pumpItem(tester);

    await tester.enterText(find.byKey(const Key('catalogue_quantity_field')), '10');
    await tester.pumpAndSettle();

    expect(find.text('90.00 SYP'), findsNWidgets(2));
    expect(find.text('900.00 SYP'), findsOneWidget);
  });

  testWidgets('accepts a comma separator as input and normalises it', (tester) async {
    await pumpItem(tester);

    await tester.enterText(find.byKey(const Key('catalogue_quantity_field')), '10,5');
    await tester.pumpAndSettle();

    expect(find.text('945.00 SYP'), findsOneWidget);
  });

  testWidgets('a fourth decimal is an error and disables adding', (tester) async {
    await pumpItem(tester);

    await tester.enterText(find.byKey(const Key('catalogue_quantity_field')), '1.2345');
    await tester.pumpAndSettle();

    expect(find.text('Enter a quantity with up to 3 decimal places.'), findsOneWidget);
    final FilledButton button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Add to cart'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('the stepper moves by one and refuses to go below the minimum', (tester) async {
    await pumpItem(tester);

    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pumpAndSettle();
    expect(find.text('200.00 SYP'), findsOneWidget);

    await tester.tap(find.byTooltip('Decrease quantity'));
    await tester.pumpAndSettle();
    // Unit price, the first tier row, and the estimate.
    expect(find.text('100.00 SYP'), findsNWidgets(3));
  });

  testWidgets('add-to-cart stores the chosen quantity and reports the line', (tester) async {
    final ProviderContainer container = await pumpItem(tester);

    await tester.enterText(find.byKey(const Key('catalogue_quantity_field')), '12');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to cart'));
    await tester.pumpAndSettle();

    expect(find.text('Added to cart'), findsOneWidget);
    final CartLine line = container.read(cartControllerProvider).lines.single;
    expect(line.quantity.toApiString(), '12');
    expect(line.unitPrice.toApiString(), '90.000000');
  });
}
