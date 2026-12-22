import 'package:flutter/material.dart';

import '../tokens/bkd_tokens.dart';
import 'overview.dart';

/// The branded cold-start screen both apps show while the bootstrap reads the
/// configuration and restores the session.
///
/// It shows no state that could be wrong: only the wordmark, an optional
/// tagline and an indeterminate progress bar. The palette comes from the
/// active [ThemeData], so a device in dark mode gets a dark splash without a
/// second asset. Strings are passed in, which keeps this widget independent of
/// an app's localisation scope.
class BkdSplashScreen extends StatefulWidget {
  const BkdSplashScreen({super.key, required this.label, this.tagline, this.wordmark = 'Bkdash'});

  /// What is happening, e.g. "Starting up…".
  final String label;

  /// One line of product copy under the wordmark.
  final String? tagline;

  final String wordmark;

  @override
  State<BkdSplashScreen> createState() => _BkdSplashScreenState();
}

class _BkdSplashScreenState extends State<BkdSplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final Animation<double> _entrance = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              scheme.surface,
              Color.alphaBlend(scheme.primaryContainer.withValues(alpha: 0.55), scheme.surface),
              scheme.surface,
            ],
          ),
        ),
        child: Stack(
          children: <Widget>[
            // Two soft brand shapes; decoration only, so they stay out of the
            // accessibility tree and out of hit testing.
            PositionedDirectional(
              top: -80,
              end: -60,
              child: _Glow(color: scheme.primary, size: 260, alpha: 0.10),
            ),
            PositionedDirectional(
              bottom: -110,
              start: -70,
              child: _Glow(color: scheme.secondary, size: 300, alpha: 0.08),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(BkdSpacing.lg),
                  child: FadeTransition(
                    opacity: _entrance,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.94, end: 1).animate(_entrance),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          BkdBrandMark(size: 88, wordmark: widget.wordmark, showWordmark: false),
                          const SizedBox(height: BkdSpacing.md),
                          Text(
                            widget.wordmark,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                            ),
                          ),
                          if (widget.tagline case final String tagline) ...<Widget>[
                            const SizedBox(height: BkdSpacing.xs),
                            Text(
                              tagline,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                          const SizedBox(height: BkdSpacing.xl),
                          SizedBox(
                            width: 132,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(BkdRadii.sm),
                              child: LinearProgressIndicator(
                                minHeight: 4,
                                backgroundColor: scheme.surfaceContainerHighest,
                                semanticsLabel: widget.label,
                              ),
                            ),
                          ),
                          const SizedBox(height: BkdSpacing.sm),
                          Text(
                            widget.label,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One blurred disc of brand colour; purely decorative.
class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size, required this.alpha});

  final Color color;
  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: <Color>[
                color.withValues(alpha: alpha),
                color.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
