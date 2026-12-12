import 'package:flutter/material.dart';

import '../domain/catalogue_item.dart';

/// One line the user is building on the invoice form.
final class InvoiceDraftLine {
  InvoiceDraftLine(this.item, {String quantity = '1'})
    : quantity = TextEditingController(text: quantity),
      price = TextEditingController();

  final CatalogueItem item;
  final TextEditingController quantity;

  /// Present only when the user typed a manual price.
  final TextEditingController price;

  void dispose() {
    quantity.dispose();
    price.dispose();
  }
}
