import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The shared vector illustrations of the customer and staff apps.
///
/// They are flat, brand-coloured scenes with no baked-in text: every label is
/// a localised Flutter string, so the same asset serves Arabic RTL and English
/// LTR. The files live in `assets/illustrations/` and are declared in this
/// package's `pubspec.yaml`.
enum BkdIllustration {
  onboardingCatalogue('onboarding_catalogue'),
  onboardingOrders('onboarding_orders'),
  onboardingStatement('onboarding_statement'),
  staffDashboard('staff_dashboard'),
  staffSales('staff_sales'),
  staffInventory('staff_inventory'),
  authLogin('auth_login'),
  authRegister('auth_register'),
  authOtp('auth_otp');

  const BkdIllustration(this.assetName);

  final String assetName;

  String get assetPath => 'assets/illustrations/$assetName.svg';
}

/// One illustration at a requested height, scaled without cropping.
///
/// [semanticLabel] describes the scene for a screen reader; omit it when the
/// surrounding title already says the same thing. The SVG itself is always
/// excluded from semantics so the label is announced once, not per path.
class BkdIllustrationView extends StatelessWidget {
  const BkdIllustrationView({
    super.key,
    required this.illustration,
    this.height = 200,
    this.semanticLabel,
  }) : assert(height > 0, 'the illustration needs a positive height');

  final BkdIllustration illustration;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final image = SvgPicture.asset(
      illustration.assetPath,
      package: 'bkdash_design_system',
      height: height,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
    );
    if (semanticLabel == null) return image;
    return Semantics(image: true, label: semanticLabel, child: image);
  }
}
