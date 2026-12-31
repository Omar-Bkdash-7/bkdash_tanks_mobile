import 'dart:math' as math;

import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../tokens/bkd_colors.dart';
import '../tokens/bkd_tokens.dart';

/// A soft, looping orbit used while a screen waits for data.
///
/// The painter is small and theme-driven: it reads the active [ColorScheme]
/// and [BkdColors], so light and dark mode stay consistent. The animation runs
/// only when the platform allows motion; with reduced motion the orbit rests
/// as a calm static illustration.
class BkdLoadingIndicator extends StatefulWidget {
  const BkdLoadingIndicator({super.key, this.size = 72});

  /// Width and height of the square illustration.
  final double size;

  @override
  State<BkdLoadingIndicator> createState() => _BkdLoadingIndicatorState();
}

class _BkdLoadingIndicatorState extends State<BkdLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = BkdMotion.reduced(context);
    if (_reduced) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final BkdColors colors = BkdColors.of(context);
    final Animation<double> progress = _reduced
        ? const AlwaysStoppedAnimation<double>(0.18)
        : _controller;

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: widget.size,
        child: RepaintBoundary(
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              CustomPaint(
                size: Size.square(widget.size),
                painter: _LoadingOrbitPainter(
                  progress: progress,
                  primary: scheme.primary,
                  accent: colors.processing,
                  halo: scheme.primaryContainer,
                ),
              ),
              Icon(Icons.cloud_sync_outlined, size: widget.size * 0.36, color: scheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingOrbitPainter extends CustomPainter {
  _LoadingOrbitPainter({
    required this.progress,
    required this.primary,
    required this.accent,
    required this.halo,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color primary;
  final Color accent;
  final Color halo;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = progress.value;
    final Offset center = size.center(Offset.zero);
    final double radius = size.shortestSide / 2;

    canvas.drawCircle(
      center,
      radius * 0.92,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[halo.withValues(alpha: 0.42), halo.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    final Paint track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = primary.withValues(alpha: 0.14);
    canvas.drawCircle(center, radius * 0.72, track);
    canvas.drawCircle(center, radius * 0.52, track);

    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: <Color>[
          primary.withValues(alpha: 0),
          primary,
          accent,
          primary.withValues(alpha: 0),
        ],
        stops: const <double>[0.0, 0.35, 0.62, 1.0],
        transform: GradientRotation(t * math.pi * 2),
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.72));

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.72),
      t * math.pi * 2,
      math.pi * 1.15,
      false,
      arc,
    );

    final double angle = t * math.pi * 2;
    final Offset dotA = center + Offset(math.cos(angle), math.sin(angle)) * radius * 0.52;
    final Offset dotB =
        center + Offset(math.cos(angle + math.pi), math.sin(angle + math.pi)) * radius * 0.52;
    canvas.drawCircle(dotA, radius * 0.085, Paint()..color = primary);
    canvas.drawCircle(dotB, radius * 0.065, Paint()..color = accent.withValues(alpha: 0.85));
  }

  @override
  bool shouldRepaint(_LoadingOrbitPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.primary != primary ||
      oldDelegate.accent != accent ||
      oldDelegate.halo != halo;
}

/// The centred waiting state for a full screen or a large content area.
class BkdLoadingState extends StatelessWidget {
  const BkdLoadingState({super.key, this.title, this.message, this.artworkSize = 104, this.label});

  /// Main waiting line; defaults to the localised loading label.
  final String? title;

  /// Optional supporting line under the title.
  final String? message;

  final double artworkSize;

  /// Accessibility label; defaults to the visible title.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final String visibleTitle = title ?? l10n.common_loading;
    final String semanticsLabel = label ?? visibleTitle;

    return Semantics(
      container: true,
      liveRegion: true,
      label: message == null ? semanticsLabel : '$semanticsLabel. $message',
      excludeSemantics: true,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(BkdSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              BkdLoadingIndicator(size: artworkSize),
              const SizedBox(height: BkdSpacing.md),
              Text(visibleTitle, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
              if (message != null) ...<Widget>[
                const SizedBox(height: BkdSpacing.xs),
                Text(
                  message!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A compact waiting banner shown above skeletons or inside a small section.
///
/// It gives the loading state a clear moving signal without taking over the
/// whole layout; skeleton rows still reserve the final card heights.
class BkdLoadingBanner extends StatelessWidget {
  const BkdLoadingBanner({super.key, this.label, this.message, this.padding = EdgeInsets.zero});

  final String? label;
  final String? message;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String visibleLabel = label ?? l10n.common_loading;

    return Padding(
      padding: padding,
      child: Semantics(
        container: true,
        liveRegion: true,
        label: message == null ? visibleLabel : '$visibleLabel. $message',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.sm, vertical: BkdSpacing.xs),
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.42),
            borderRadius: BkdRadii.mdAll,
            border: Border.all(color: scheme.primary.withValues(alpha: 0.16)),
          ),
          child: Row(
            children: <Widget>[
              BkdLoadingIndicator(size: 38),
              const SizedBox(width: BkdSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      visibleLabel,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (message != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        message!,
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A distinct failure illustration with a short entrance animation.
///
/// Unlike the loading orbit, this animation runs once and then rests, so the
/// failure keeps the user's attention without fighting reduced-motion or test
/// settling. The error tone and the warning badge make the failed state
/// unmistakable beside the neutral empty and forbidden states.
class BkdFailureArtwork extends StatefulWidget {
  const BkdFailureArtwork({super.key, required this.icon, this.size = 64});

  final IconData icon;
  final double size;

  @override
  State<BkdFailureArtwork> createState() => _BkdFailureArtworkState();
}

class _BkdFailureArtworkState extends State<BkdFailureArtwork> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
  );
  late final CurvedAnimation _scaleCurve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutBack,
  );
  late final CurvedAnimation _opacityCurve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );
  late final Animation<double> _scale = Tween<double>(begin: 0.82, end: 1).animate(_scaleCurve);
  late final Animation<double> _opacity = _opacityCurve;
  bool _started = false;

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
    _scaleCurve.dispose();
    _opacityCurve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Widget art = SizedBox.square(
      dimension: widget.size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: <Widget>[
          Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.errorContainer.withValues(alpha: 0.78),
              border: Border.all(color: scheme.error.withValues(alpha: 0.34), width: 1.5),
            ),
            child: Icon(widget.icon, size: widget.size * 0.46, color: scheme.error),
          ),
          PositionedDirectional(
            end: -1,
            bottom: -1,
            child: Container(
              width: widget.size * 0.34,
              height: widget.size * 0.34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.surface,
                border: Border.all(color: scheme.error, width: 2),
              ),
              child: Icon(
                Icons.priority_high_rounded,
                size: widget.size * 0.19,
                color: scheme.error,
              ),
            ),
          ),
        ],
      ),
    );

    if (BkdMotion.reduced(context)) return art;

    return AnimatedBuilder(
      animation: _controller,
      child: art,
      builder: (BuildContext context, Widget? child) {
        final double t = _controller.value;
        final double shake = math.sin(t * math.pi * 5) * (1 - t) * 0.045;
        return Opacity(
          opacity: _opacity.value,
          child: Transform.rotate(
            angle: shake,
            child: Transform.scale(scale: _scale.value, child: child),
          ),
        );
      },
    );
  }
}
