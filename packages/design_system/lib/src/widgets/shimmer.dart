import 'package:flutter/material.dart';

import '../tokens/bkd_colors.dart';
import '../tokens/bkd_tokens.dart';

/// Sweeps a highlight band across [child] while its content is loading.
///
/// This is a loading treatment, not decoration for live content: the mask
/// recolours everything [child] paints, so wrap solid placeholders (such as
/// `BkdSkeleton`) or a group of them rather than real data. The effect adds no
/// semantics of its own; the caller keeps one labelled busy node around the
/// placeholder set. When the platform asks to reduce motion the child paints
/// once as-is and no ticker runs.
class BkdShimmer extends StatefulWidget {
  const BkdShimmer({
    super.key,
    required this.child,
    this.duration = BkdMotion.shimmer,
    this.baseColor,
    this.highlightColor,
    this.enabled = true,
  });

  final Widget child;

  /// How long one highlight sweep takes across the child.
  final Duration duration;

  /// The trough colour of the sweep; defaults to [BkdColors.skeletonBase].
  /// A solid placeholder child should be painted with this colour so reduced
  /// motion rests on the same tone.
  final Color? baseColor;

  /// The peak of the highlight band; defaults to [BkdColors.skeletonHighlight].
  final Color? highlightColor;

  /// Set false to paint [child] without a sweep, e.g. when an ancestor already
  /// shimmers the group.
  final bool enabled;

  @override
  State<BkdShimmer> createState() => _BkdShimmerState();
}

class _BkdShimmerState extends State<BkdShimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = BkdMotion.reduced(context);
    _sync();
  }

  @override
  void didUpdateWidget(BkdShimmer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration != oldWidget.duration) {
      _controller.duration = widget.duration;
      if (_controller.isAnimating) _controller.repeat();
    }
    if (widget.enabled != oldWidget.enabled) _sync();
  }

  void _sync() {
    if (widget.enabled && !_reduced) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || _reduced) return widget.child;

    final BkdColors colors = BkdColors.of(context);
    final Color base = widget.baseColor ?? colors.skeletonBase;
    final Color highlight = widget.highlightColor ?? colors.skeletonHighlight;
    // ShaderMask's callback has no BuildContext, so read the reading direction
    // now and hand it to the gradient explicitly.
    final TextDirection direction = Directionality.maybeOf(context) ?? TextDirection.ltr;

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (BuildContext context, Widget? child) {
          // -1 starts the band just off the leading edge and +1 carries it
          // past the trailing edge, with a short rest between sweeps.
          final double slide = _controller.value * 2 - 1;
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (Rect bounds) => LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: <Color>[base, highlight, base],
              stops: const <double>[0.35, 0.5, 0.65],
              transform: _SlidingGradientTransform(slide),
            ).createShader(bounds, textDirection: direction),
            child: child,
          );
        },
      ),
    );
  }
}

/// Slides the gradient across its box so the highlight follows the reading
/// direction, right to left in Arabic.
class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform(this.slidePercent);

  /// -1 places the band before the leading edge; +1 past the trailing edge.
  final double slidePercent;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final double direction = textDirection == TextDirection.rtl ? -1 : 1;
    return Matrix4.translationValues(bounds.width * slidePercent * direction, 0, 0);
  }
}
