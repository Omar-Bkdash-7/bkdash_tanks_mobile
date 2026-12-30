import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../tokens/bkd_colors.dart';
import 'shimmer.dart';

/// One item's picture: stored bytes while a pick is pending, a signed network
/// link once the server stored it, or a neutral placeholder when neither can
/// be shown.
///
/// While the picture decodes or downloads, a shimmering skeleton in the design
/// system's loading tones fills the frame (a still skeleton when the platform
/// asks to reduce motion). The signed link is private and short-lived, so a
/// failed load is a quiet placeholder instead of an error screen; the next
/// refresh carries a new link.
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
    final Widget loading = BkdShimmer(child: ColoredBox(color: BkdColors.of(context).skeletonBase));

    // A frame that is not ready yet shows the skeleton; once the first frame
    // arrives the image replaces it, and a failed decode or offline request
    // lands on the same quiet placeholder as an item without a picture.
    Widget frameBuilder(BuildContext context, Widget child, int? frame, bool synchronous) {
      if (synchronous || frame != null) return child;
      return loading;
    }

    Widget errorBuilder(BuildContext context, Object error, StackTrace? stackTrace) {
      return placeholder;
    }

    final Uint8List? localBytes = bytes;
    final String? remoteUrl = url?.trim();
    final Widget picture = localBytes != null && localBytes.isNotEmpty
        ? Image.memory(
            localBytes,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            frameBuilder: frameBuilder,
            errorBuilder: errorBuilder,
          )
        : remoteUrl != null && remoteUrl.isNotEmpty
        ? Image.network(
            remoteUrl,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            frameBuilder: frameBuilder,
            errorBuilder: errorBuilder,
          )
        : placeholder;

    return Semantics(
      image: true,
      label: semanticLabel,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox(width: resolvedWidth, height: resolvedHeight, child: picture),
      ),
    );
  }
}
