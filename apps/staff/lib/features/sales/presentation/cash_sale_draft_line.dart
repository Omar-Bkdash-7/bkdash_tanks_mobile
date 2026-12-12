import 'package:flutter/material.dart';

import '../domain/catalogue_item.dart';

/// One counter line while the sale is being built.
final class CashSaleDraftLine {
  CashSaleDraftLine(this.item, {String quantity = '1'})
    : quantity = TextEditingController(text: quantity);

  final CatalogueItem item;
  final TextEditingController quantity;

  void dispose() => quantity.dispose();
}
