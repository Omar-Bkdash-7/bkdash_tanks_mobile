import 'dart:convert';
import 'dart:io' show ZLibEncoder;
import 'dart:typed_data';

/// Turns a Flutter-rendered receipt into a one-page PDF (S3.5).
///
/// The text is drawn by Flutter before this step, so every Arabic ligature and
/// numeral is already shaped by the text engine; the PDF only embeds the
/// resulting pixels. That is why this file has no text layout or font code and
/// cannot disagree with what the screen shows.
///
/// The pixels arrive as RGBA from `Image.toByteData`; they are flattened over
/// white, packed as 8-bit RGB and compressed with FlateDecode, the one image
/// filter every PDF reader supports without an external library.
Uint8List buildReceiptPdf({
  required Uint8List rgba,
  required int width,
  required int height,
  double pageWidth = 595, // A4 at 72 dpi
  double pageHeight = 842,
  double margin = 24,
}) {
  if (width <= 0 || height <= 0) {
    throw ArgumentError('a receipt image needs a positive size');
  }
  if (rgba.lengthInBytes != width * height * 4) {
    throw ArgumentError('the image buffer is not ${width}x$height RGBA');
  }

  final Uint8List rgb = _flattenOverWhite(rgba, width, height);
  final List<int> compressed = ZLibEncoder().convert(rgb);

  // Fit the page while keeping the aspect ratio; a tall receipt gets a second
  // page's worth of width instead of shrinking to a stamp.
  final double availableWidth = pageWidth - margin * 2;
  final double availableHeight = pageHeight - margin * 2;
  final double scale = _min(availableWidth / width, availableHeight / height);
  final double drawWidth = width * scale;
  final double drawHeight = height * scale;
  final double x = (pageWidth - drawWidth) / 2;
  final double y = pageHeight - margin - drawHeight;

  final String content =
      'q\n'
      '${_number(drawWidth)} 0 0 ${_number(drawHeight)} ${_number(x)} ${_number(y)} cm\n'
      '/Im0 Do\n'
      'Q\n';

  final BytesBuilder out = BytesBuilder(copy: false);
  final List<int> offsets = <int>[];

  void write(String value) => out.add(utf8.encode(value));

  void beginObject(int number) {
    offsets.add(out.length);
    write('$number 0 obj\n');
  }

  write('%PDF-1.4\n');
  // A binary comment tells tools that this file is not plain text.
  out.add(<int>[0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]);

  beginObject(1);
  write('<< /Type /Catalog /Pages 2 0 R >>\nendobj\n');

  beginObject(2);
  write('<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n');

  beginObject(3);
  write(
    '<< /Type /Page /Parent 2 0 R '
    '/MediaBox [0 0 ${_number(pageWidth)} ${_number(pageHeight)}] '
    '/Resources << /XObject << /Im0 4 0 R >> >> '
    '/Contents 5 0 R >>\nendobj\n',
  );

  beginObject(4);
  write(
    '<< /Type /XObject /Subtype /Image '
    '/Width $width /Height $height '
    '/ColorSpace /DeviceRGB /BitsPerComponent 8 '
    '/Filter /FlateDecode /Length ${compressed.length} >>\nstream\n',
  );
  out.add(compressed);
  write('\nendstream\nendobj\n');

  final List<int> contentBytes = utf8.encode(content);
  beginObject(5);
  write('<< /Length ${contentBytes.length} >>\nstream\n$content');
  write('endstream\nendobj\n');

  final int xrefOffset = out.length;
  write('xref\n0 6\n0000000000 65535 f \n');
  for (final int offset in offsets) {
    write('${offset.toString().padLeft(10, '0')} 00000 n \n');
  }
  write(
    'trailer\n<< /Size 6 /Root 1 0 R >>\n'
    'startxref\n$xrefOffset\n%%EOF\n',
  );

  return out.takeBytes();
}

/// Composites RGBA over white and drops the alpha channel.
Uint8List _flattenOverWhite(Uint8List rgba, int width, int height) {
  final Uint8List rgb = Uint8List(width * height * 3);
  var source = 0;
  var target = 0;
  for (var pixel = 0; pixel < width * height; pixel++) {
    final int alpha = rgba[source + 3];
    if (alpha == 255) {
      rgb[target] = rgba[source];
      rgb[target + 1] = rgba[source + 1];
      rgb[target + 2] = rgba[source + 2];
    } else {
      // Light text on a light card is rare, but a transparent background under
      // a coloured head is common; flattening keeps the page printable.
      final int remainder = 255 - alpha;
      rgb[target] = (rgba[source] * alpha + 255 * remainder) ~/ 255;
      rgb[target + 1] = (rgba[source + 1] * alpha + 255 * remainder) ~/ 255;
      rgb[target + 2] = (rgba[source + 2] * alpha + 255 * remainder) ~/ 255;
    }
    source += 4;
    target += 3;
  }
  return rgb;
}

double _min(double left, double right) => left < right ? left : right;

/// PDF numbers are plain decimals; three places is finer than a pixel at the
/// page sizes this app prints.
String _number(double value) => value.toStringAsFixed(3);
