import 'dart:io';
import 'dart:ui' as ui;

import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/receipt_pdf.dart';
import 'sales_document.dart';

/// Hands the finished PDF to the device.
///
/// The app has no share plugin (design/03, S3.5 leaves the native text-PDF
/// route open), so this follows the statement's CSV share: the file is saved in
/// the cache and its path goes to the clipboard. Replacing this one provider
/// with a platform share sheet does not touch the screens.
final receiptShareProvider = Provider<Future<void> Function(File file)>(
  (ref) =>
      (file) => Clipboard.setData(ClipboardData(text: file.path)),
);

/// A receipt or statement on a white page, with the PDF share of S3.5.
///
/// The page is rendered by Flutter inside a [RepaintBoundary]; the share
/// captures those exact pixels, so the Arabic shaping, the numerals and the
/// layout of the PDF are the ones on the screen, not a second text engine's
/// guess.
class ReceiptScreen extends ConsumerStatefulWidget {
  const ReceiptScreen({super.key, required this.content, required this.fileName});

  final SalesDocumentContent content;

  /// The file name without the `.pdf` suffix.
  final String fileName;

  @override
  ConsumerState<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends ConsumerState<ReceiptScreen> {
  final GlobalKey _boundary = GlobalKey();
  bool _sharing = false;

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _sharing = true);
    try {
      // One frame, so a just-opened screen has painted before the capture.
      await WidgetsBinding.instance.endOfFrame;
      final RenderRepaintBoundary? boundary =
          _boundary.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) throw StateError('the receipt is not painted');
      final ui.Image image = await boundary.toImage(pixelRatio: 2.5);
      final int width = image.width;
      final int height = image.height;
      final ByteData? bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      if (bytes == null) throw StateError('the receipt image has no pixels');

      final Uint8List pdf = buildReceiptPdf(
        rgba: bytes.buffer.asUint8List(),
        width: width,
        height: height,
      );

      final Directory directory = await Directory.systemTemp.createTemp('bkdash_receipt');
      final File file = File('${directory.path}/${widget.fileName}.pdf');
      await file.writeAsBytes(pdf, flush: true);
      await ref.read(receiptShareProvider)(file);
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.receipt_saved);
    } on Object {
      if (!mounted) return;
      BkdSnackBars.error(context, l10n.receipt_failed);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.content.title)),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(BkdSpacing.md),
              child: BkdButton(
                key: const Key('receipt_share_pdf'),
                label: l10n.receipt_share,
                icon: Icons.ios_share_outlined,
                loading: _sharing,
                expand: true,
                onPressed: _share,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(BkdSpacing.md),
                child: RepaintBoundary(
                  key: _boundary,
                  child: _PrintedDocument(content: widget.content),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The printed page: an explicit light theme, so a dark app still prints a
/// white document with black text.
final class _PrintedDocument extends StatelessWidget {
  const _PrintedDocument({required this.content});

  final SalesDocumentContent content;

  static const Color _ink = Color(0xFF111111);
  static const Color _muted = Color(0xFF5F6368);
  static const Color _line = Color(0xFFDADCE0);

  @override
  Widget build(BuildContext context) {
    final TextStyle body = TextStyle(fontSize: 13, color: _ink, height: 1.5);
    final TextStyle small = TextStyle(fontSize: 11, color: _muted, height: 1.5);

    return Material(
      color: Colors.white,
      child: Container(
        width: 595 / 2,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              content.title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _ink),
            ),
            const SizedBox(height: 4),
            Text(
              content.heading,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _ink),
            ),
            if (content.subtitle != null)
              Text(content.subtitle!, textAlign: TextAlign.center, style: small),
            const SizedBox(height: 16),
            Container(height: 1, color: _line),
            const SizedBox(height: 12),
            for (final row in content.rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(flex: 2, child: Text(row.label, style: small)),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: Text(
                        row.value,
                        textAlign: TextAlign.end,
                        style: row.emphasized ? body.copyWith(fontWeight: FontWeight.w700) : body,
                      ),
                    ),
                  ],
                ),
              ),
            if (content.lines.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              if (content.linesTitle != null) ...<Widget>[
                Text(
                  content.linesTitle!,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _ink),
                ),
                const SizedBox(height: 6),
              ],
              for (final line in content.lines)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(line.title, style: body),
                            if (line.detail != null) Text(line.detail!, style: small),
                          ],
                        ),
                      ),
                      if (line.amount != null)
                        Text(line.amount!, textAlign: TextAlign.end, style: body),
                    ],
                  ),
                ),
            ],
            if (content.totals.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Container(height: 1, color: _line),
              const SizedBox(height: 8),
              for (final row in content.totals)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: <Widget>[
                      Expanded(flex: 2, child: Text(row.label, style: small)),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: Text(
                          row.value,
                          textAlign: TextAlign.end,
                          style: row.emphasized ? body.copyWith(fontWeight: FontWeight.w700) : body,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 18),
            Text(content.footer, textAlign: TextAlign.center, style: small),
          ],
        ),
      ),
    );
  }
}
