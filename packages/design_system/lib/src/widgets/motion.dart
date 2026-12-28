import 'package:flutter/widgets.dart';

import '../tokens/bkd_tokens.dart';

/// A short fade and rise played when content first appears.
///
/// The travel is small ([rise], 12 logical pixels by default) and the fade is
/// [duration] long, so a screen feels assembled rather than animated. When
/// [BkdMotion.reduced] is true the child renders directly: no ticker, no
/// opacity layer and no transform.
///
/// [delay] staggers a short list; keep `delay + duration` within the 200 ms
/// motion budget (see [BkdMotion.stagger]).
class BkdFadeSlideIn extends StatefulWidget {
  const BkdFadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = BkdMotion.normal,
    this.rise = 12,
    this.curve = Curves.easeOutCubic,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  /// How far below its resting place the child starts, in logical pixels.
  final double rise;
  final Curve curve;

  @override
  State<BkdFadeSlideIn> createState() => _BkdFadeSlideInState();
}

class _BkdFadeSlideInState extends State<BkdFadeSlideIn>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final Duration _total = widget.delay + widget.duration;
  late final AnimationController _controller = AnimationController(vsync: this, duration: _total);
  late final CurvedAnimation _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      _total.inMicroseconds == 0 ? 0 : widget.delay.inMicroseconds / _total.inMicroseconds,
      1,
      curve: widget.curve,
    ),
  );
  bool _started = false;

  // A list that scrolls the content out of view and back must not replay the
  // entrance every time, so the finished state stays alive while off-screen.
  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (BkdMotion.reduced(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (BkdMotion.reduced(context)) return widget.child;
    return AnimatedBuilder(
      animation: _progress,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final double t = _progress.value;
        return Opacity(
          opacity: t,
          // Keep the child's semantics while it fades in so assistive
          // technology never sees a state transition as missing content.
          alwaysIncludeSemantics: true,
          child: Transform.translate(offset: Offset(0, (1 - t) * widget.rise), child: child),
        );
      },
    );
  }
}

/// Expands or collapses a conditional section with a short size transition.
///
/// The child leaves the tree immediately when [visible] turns false, so hidden
/// fields cannot keep focus or stay findable; only the surrounding height
/// animates. When shown, the content also fades and rises in. With reduced
/// motion the height changes in one frame and the child renders directly.
class BkdAnimatedReveal extends StatelessWidget {
  const BkdAnimatedReveal({
    super.key,
    required this.visible,
    required this.child,
    this.alignment = Alignment.topCenter,
  });

  final bool visible;
  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final bool reduced = BkdMotion.reduced(context);
    return AnimatedSize(
      duration: reduced ? Duration.zero : BkdMotion.normal,
      curve: Curves.easeOutCubic,
      alignment: alignment,
      child: visible
          ? BkdFadeSlideIn(duration: BkdMotion.normal, rise: 8, child: child)
          : const SizedBox(width: double.infinity),
    );
  }
}

/// The page transition every material route uses.
///
/// A short fade with a slight vertical rise, capped at [BkdMotion.slow] so a
/// route never exceeds the motion budget, and the child is returned unchanged
/// when [BkdMotion.reduced] is set.
class BkdPageTransitionsBuilder extends PageTransitionsBuilder {
  const BkdPageTransitionsBuilder();

  static final Animatable<double> _fade = CurveTween(curve: Curves.easeOutCubic);
  static final Animatable<Offset> _rise = Tween<Offset>(
    begin: const Offset(0, 0.02),
    end: Offset.zero,
  ).chain(CurveTween(curve: Curves.easeOutCubic));

  @override
  Duration get transitionDuration => BkdMotion.slow;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (BkdMotion.reduced(context)) return child;
    return FadeTransition(
      opacity: _fade.animate(animation),
      child: SlideTransition(position: _rise.animate(animation), child: child),
    );
  }
}
