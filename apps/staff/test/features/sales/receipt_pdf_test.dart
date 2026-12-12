import 'dart:convert';
import 'dart:typed_data';

import 'package:bkdash_staff/features/sales/application/receipt_pdf.dart';
import 'package:flutter_test/flutter_test.dart';

/// A 4×4 RGBA buffer: white with one red pixel, so the flattening path runs.
Uint8List _rgba() {
  final Uint8List bytes = Uint8List(4 * 4 * 4);
  for (var index = 0; index < 16; index++) {
    bytes[index * 4] = 255;
    bytes[index * 4 + 1] = 255;
    bytes[index * 4 + 2] = 255;
    bytes[index * 4 + 3] = 255;
  }
  bytes[0] = 255;
  bytes[1] = 0;
  bytes[2] = 0;
  return bytes;
}

void main() {
  group('buildReceiptPdf', () {
    test('writes a one-page PDF with the image dimensions', () {
      final Uint8List pdf = buildReceiptPdf(rgba: _rgba(), width: 4, height: 4);
      final String text = latin1.decode(pdf);

      expect(text, startsWith('%PDF-1.4'));
      expect(text, contains('/Type /Catalog'));
      expect(text, contains('/Width 4 /Height 4'));
      expect(text, contains('/ColorSpace /DeviceRGB'));
      expect(text, contains('/Filter /FlateDecode'));
      expect(text.trimRight(), endsWith('%%EOF'));
    });

    test('a receipt page stays a sensible size', () {
      // A 595×842 page at 2.5× is 1488×2105 pixels; the compressed RGB stream
      // of a mostly white receipt must stay far below a photo's size.
      final Uint8List rgba = Uint8List(1488 * 2105 * 4);
      for (var index = 0; index < rgba.length; index += 4) {
        rgba[index] = 255;
        rgba[index + 1] = 255;
        rgba[index + 2] = 255;
        rgba[index + 3] = 255;
      }

      final Uint8List pdf = buildReceiptPdf(rgba: rgba, width: 1488, height: 2105);

      expect(pdf.lengthInBytes, lessThan(200 * 1024));
    });

    test('a buffer that does not match the size is refused', () {
      expect(() => buildReceiptPdf(rgba: Uint8List(8), width: 4, height: 4), throwsArgumentError);
    });

    test('a zero size is refused', () {
      expect(() => buildReceiptPdf(rgba: Uint8List(0), width: 0, height: 0), throwsArgumentError);
    });
  });
}
