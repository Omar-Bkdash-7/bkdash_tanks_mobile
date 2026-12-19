import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/privacy_providers.dart';
import '../domain/screen_privacy.dart';

/// Marks its subtree as sensitive: on Android the window gets `FLAG_SECURE`,
/// which blocks screenshots, screen recordings and the app-switcher preview.
///
/// Payroll, payments and statements wrap their scaffold in this widget. The
/// platform flag is reference-counted by [screenPrivacyControllerProvider], so
/// a screen pushed on top of another one only releases it when the last
/// sensitive surface is gone.
class SensitiveScreen extends ConsumerStatefulWidget {
  const SensitiveScreen({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SensitiveScreen> createState() => _SensitiveScreenState();
}

class _SensitiveScreenState extends ConsumerState<SensitiveScreen> {
  late final ScreenPrivacyController _privacy;

  @override
  void initState() {
    super.initState();
    // `ref` is unsafe once the state is disposing; the controller reference is
    // saved here so the release still reaches the same counter.
    _privacy = ref.read(screenPrivacyControllerProvider);
    unawaited(_privacy.acquire());
  }

  @override
  void dispose() {
    unawaited(_privacy.release());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
