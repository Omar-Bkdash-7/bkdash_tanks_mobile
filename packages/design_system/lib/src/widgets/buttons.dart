import 'dart:async';

import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../document/idempotent_intent.dart';
import '../tokens/bkd_tokens.dart';
import 'offline_banner.dart';

/// The three button intents; the colour is the theme's job.
enum BkdButtonVariant { primary, secondary, destructive }

/// A button with the product's three intents and a loading state that cannot
/// be tapped twice.
class BkdButton extends StatelessWidget {
  const BkdButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = BkdButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.animateIcon = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final BkdButtonVariant variant;
  final IconData? icon;

  /// While true the action is disabled and a spinner replaces the icon.
  final bool loading;

  /// Stretch to the width of the parent (the usual primary action on a phone).
  final bool expand;

  /// Pops the icon in with a short scale when it changes; used for the success
  /// check of [BkdIdempotentButton]. Reduced motion renders the icon plainly.
  final bool animateIcon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final effectiveOnPressed = loading ? null : onPressed;
    final child = _ButtonContent(
      label: label,
      icon: icon,
      loading: loading,
      animateIcon: animateIcon,
    );

    final button = switch (variant) {
      BkdButtonVariant.primary => FilledButton(onPressed: effectiveOnPressed, child: child),
      BkdButtonVariant.secondary => OutlinedButton(onPressed: effectiveOnPressed, child: child),
      BkdButtonVariant.destructive => FilledButton(
        onPressed: effectiveOnPressed,
        style: FilledButton.styleFrom(
          backgroundColor: scheme.error,
          foregroundColor: scheme.onError,
          disabledBackgroundColor: scheme.error.withValues(alpha: 0.38),
          disabledForegroundColor: scheme.onError.withValues(alpha: 0.6),
        ),
        child: child,
      ),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// A button for a write that must not be submitted twice.
///
/// It ignores taps while the future is running, shows a spinner, then a check
/// for [resetAfter] so the user sees that the action landed. If the future
/// throws, the button returns to its normal state and [onError] receives the
/// error; the screen decides whether to show a snackbar or a banner.
///
/// [onSubmit] is the idempotency-aware form: the callback receives the key of
/// the current [BkdIdempotentIntent], which is created once per user intent and
/// reused after a failure. [onAttempt] fires before every attempt, so a screen
/// can persist the key in the pending-submission tray before the request can
/// time out. The plain [onPressed] form stays for writes the contract does not
/// key.
class BkdIdempotentButton extends StatefulWidget {
  const BkdIdempotentButton({
    super.key,
    required this.label,
    this.onPressed,
    this.onSubmit,
    this.intent,
    this.onAttempt,
    this.variant = BkdButtonVariant.primary,
    this.icon,
    this.completedLabel,
    this.completedIcon = Icons.check,
    this.resetAfter = const Duration(seconds: 2),
    this.onError,
    this.expand = false,
  }) : assert(onPressed == null || onSubmit == null, 'use onPressed or onSubmit, not both');

  final String label;
  final Future<void> Function()? onPressed;

  /// The keyed form of the action; mutually exclusive with [onPressed].
  final Future<void> Function(String idempotencyKey)? onSubmit;

  /// The intent whose key is reused across retries. A private one is created
  /// when the caller does not need the key itself.
  final BkdIdempotentIntent? intent;

  /// Called with the key immediately before each attempt; awaited, so the
  /// screen can persist the pending submission before the request can time out.
  final Future<void> Function(String key)? onAttempt;

  final BkdButtonVariant variant;
  final IconData? icon;
  final String? completedLabel;
  final IconData completedIcon;
  final Duration resetAfter;
  final ValueChanged<Object>? onError;
  final bool expand;

  @override
  State<BkdIdempotentButton> createState() => _BkdIdempotentButtonState();
}

class _BkdIdempotentButtonState extends State<BkdIdempotentButton> {
  late final BkdIdempotentIntent _intent = widget.intent ?? BkdIdempotentIntent();
  bool _inFlight = false;
  bool _completed = false;
  Timer? _reset;

  Future<void> _handle() async {
    final callback = widget.onPressed;
    final submit = widget.onSubmit;
    if ((callback == null && submit == null) || _inFlight || _completed) return;

    setState(() => _inFlight = true);
    try {
      if (submit != null) {
        await _intent.run((key) async {
          if (widget.onAttempt != null) await widget.onAttempt!(key);
          await submit(key);
        });
      } else {
        await callback!();
      }
      if (!mounted) return;
      setState(() {
        _inFlight = false;
        _completed = true;
      });
      _reset?.cancel();
      _reset = Timer(widget.resetAfter, () {
        if (mounted) setState(() => _completed = false);
      });
    } catch (error) {
      if (mounted) setState(() => _inFlight = false);
      widget.onError?.call(error);
    }
  }

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool offline = BkdOfflineScope.of(context);
    final bool hasAction = widget.onPressed != null || widget.onSubmit != null;
    final BkdButton button = BkdButton(
      label: _completed ? (widget.completedLabel ?? widget.label) : widget.label,
      icon: _completed ? widget.completedIcon : widget.icon,
      loading: _inFlight,
      onPressed: hasAction && !offline ? _handle : null,
      variant: widget.variant,
      expand: widget.expand,
      animateIcon: _completed,
    );
    if (!offline) return button;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: widget.expand ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
      children: <Widget>[
        button,
        const SizedBox(height: BkdSpacing.xxs),
        const BkdOfflineHint(),
      ],
    );
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    this.icon,
    required this.loading,
    this.animateIcon = false,
  });

  final String label;
  final IconData? icon;
  final bool loading;
  final bool animateIcon;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              semanticsLabel: AppLocalizations.of(context).common_loading,
            ),
          ),
          const SizedBox(width: BkdSpacing.xs),
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        ],
      );
    }

    if (icon == null) return Text(label, overflow: TextOverflow.ellipsis);

    Widget iconWidget = Icon(icon, size: 18);
    if (animateIcon && !BkdMotion.reduced(context)) {
      iconWidget = TweenAnimationBuilder<double>(
        key: ValueKey<IconData>(icon!),
        tween: Tween<double>(begin: 0.6, end: 1),
        duration: BkdMotion.fast,
        curve: Curves.easeOutBack,
        builder: (BuildContext context, double scale, Widget? child) =>
            Transform.scale(scale: scale, child: child),
        child: iconWidget,
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        iconWidget,
        const SizedBox(width: BkdSpacing.xs),
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}
