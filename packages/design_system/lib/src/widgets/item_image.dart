import 'dart:typed_data';

import 'package:flutter/material.dart';

/// One item's picture: stored bytes while a pick is pending, a signed network
/// link once the server stored it, or a neutral placeholder when neither can
/// be shown.
///
/// The signed link is private and short-lived, so a failed load is a quiet
/// fallback instead of an error screen; the next refresh carries a new link.
class BkdItemImage extends StatelessWidget {
  const BkdItemImage({
    super.key,
    this.url,
    this.bytes,
    this.size = 48,
    this.width,
    this.height,
    this.borderRadius = 12,
    this.fallbackIcon = Icons.image_outlined,
    this.semanticLabel,
  });

  final String? url;
  final Uint8List? bytes;

  /// Used for both width and height when [width] or [height] is null.
  final double size;
  final double? width;
  final double? height;
  final double borderRadius;
  final IconData fallbackIcon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final double resolvedWidth = width ?? size;
    final double resolvedHeight = height ?? size;
    final double iconSize = resolvedWidth < resolvedHeight
        ? resolvedWidth * 0.45
        : resolvedHeight * 0.45;
    final Widget placeholder = ColoredBox(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(fallbackIcon, size: iconSize, color: theme.colorScheme.onSurfaceVariant),
      ),
    );

    final Uint8List? localBytes = bytes;
    final String? remoteUrl = url?.trim();
    final Widget picture = localBytes != null && localBytes.isNotEmpty
        ? Image.memory(
            localBytes,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (context, error, stackTrace) => placeholder,
          )
        : remoteUrl != null && remoteUrl.isNotEmpty
        ? Image.network(
            remoteUrl,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (context, error, stackTrace) => placeholder,
            loadingBuilder: (context, child, progress) => progress == null ? child : placeholder,
          )
        : placeholder;

    return Semantics(
      image: true,
      label: semanticLabel,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox(
          width: resolvedWidth,
          height: resolvedHeight,
          child: Stack(fit: StackFit.expand, children: <Widget>[placeholder, picture]),
        ),
      ),
    );
  }
}
