import 'package:flutter/material.dart';

/// The semantic tone of a status, badge or message.
///
/// A tone is not a colour: the caller says what the state means, and the theme
/// resolves it for light or dark. That keeps "pending" warning-coloured in both
/// themes without every screen repeating a `switch` on brightness.
enum BkdTone { neutral, info, success, warning, danger, processing }

/// One resolved tone: text/icon colour, background and border.
@immutable
final class BkdToneColors {
  const BkdToneColors({required this.foreground, required this.background, required this.border});

  final Color foreground;
  final Color background;
  final Color border;
}

/// The business colours Material's [ColorScheme] does not have: success,
/// warning, info, money direction, skeleton and the neutral tone.
///
/// Standard roles (surface, primary, error, outline…) stay in [ColorScheme];
/// this extension is only for roles that mean something in this product.
@immutable
class BkdColors extends ThemeExtension<BkdColors> {
  const BkdColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.moneyPositive,
    required this.moneyNegative,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.processing,
    required this.processingContainer,
    required this.onProcessingContainer,
    required this.neutral,
    required this.neutralContainer,
    required this.onNeutralContainer,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;

  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;

  final Color info;
  final Color onInfo;
  final Color infoContainer;
  final Color onInfoContainer;

  /// Positive and negative amount colours; always paired with a sign or label.
  final Color moneyPositive;
  final Color moneyNegative;

  final Color skeletonBase;
  final Color skeletonHighlight;

  final Color processing;
  final Color processingContainer;
  final Color onProcessingContainer;

  final Color neutral;
  final Color neutralContainer;
  final Color onNeutralContainer;

  static const BkdColors light = BkdColors(
    success: Color(0xFF1B6E3C),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFB7F2C6),
    onSuccessContainer: Color(0xFF00210B),
    warning: Color(0xFF8A5300),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFFDDB0),
    onWarningContainer: Color(0xFF2B1700),
    info: Color(0xFF1B5E8C),
    onInfo: Color(0xFFFFFFFF),
    infoContainer: Color(0xFFCBE6FF),
    onInfoContainer: Color(0xFF001D33),
    moneyPositive: Color(0xFF1B6E3C),
    moneyNegative: Color(0xFFB3261E),
    skeletonBase: Color(0xFFE4E7E4),
    skeletonHighlight: Color(0xFFF2F5F2),
    processing: Color(0xFF1B5E8C),
    processingContainer: Color(0xFFCBE6FF),
    onProcessingContainer: Color(0xFF001D33),
    neutral: Color(0xFF444845),
    neutralContainer: Color(0xFFE7EAE7),
    onNeutralContainer: Color(0xFF1A1C1B),
  );

  static const BkdColors dark = BkdColors(
    success: Color(0xFF7EDB9A),
    onSuccess: Color(0xFF00391A),
    successContainer: Color(0xFF00522A),
    onSuccessContainer: Color(0xFF9BF8B4),
    warning: Color(0xFFFFB95C),
    onWarning: Color(0xFF482900),
    warningContainer: Color(0xFF663D00),
    onWarningContainer: Color(0xFFFFDDB0),
    info: Color(0xFF9CCBFF),
    onInfo: Color(0xFF003257),
    infoContainer: Color(0xFF00497A),
    onInfoContainer: Color(0xFFCBE6FF),
    moneyPositive: Color(0xFF7EDB9A),
    moneyNegative: Color(0xFFFFB4AB),
    skeletonBase: Color(0xFF2A2E2C),
    skeletonHighlight: Color(0xFF353A37),
    processing: Color(0xFF9CCBFF),
    processingContainer: Color(0xFF00497A),
    onProcessingContainer: Color(0xFFCBE6FF),
    neutral: Color(0xFFC3C7C3),
    neutralContainer: Color(0xFF2A2E2C),
    onNeutralContainer: Color(0xFFE2E3E1),
  );

  /// Resolves [tone] for this theme; danger borrows Material's error roles.
  BkdToneColors tone(BkdTone tone, ColorScheme scheme) => switch (tone) {
    BkdTone.neutral => BkdToneColors(
      foreground: neutral,
      background: neutralContainer,
      border: neutral,
    ),
    BkdTone.info => BkdToneColors(foreground: info, background: infoContainer, border: info),
    BkdTone.success => BkdToneColors(
      foreground: success,
      background: successContainer,
      border: success,
    ),
    BkdTone.warning => BkdToneColors(
      foreground: warning,
      background: warningContainer,
      border: warning,
    ),
    BkdTone.danger => BkdToneColors(
      foreground: scheme.error,
      background: scheme.errorContainer,
      border: scheme.error,
    ),
    BkdTone.processing => BkdToneColors(
      foreground: processing,
      background: processingContainer,
      border: processing,
    ),
  };

  static BkdColors of(BuildContext context) {
    final colors = Theme.of(context).extension<BkdColors>();
    assert(colors != null, 'BkdColors is missing; build the theme with BkdTheme.light/dark.');
    return colors!;
  }

  @override
  BkdColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
    Color? onInfoContainer,
    Color? moneyPositive,
    Color? moneyNegative,
    Color? skeletonBase,
    Color? skeletonHighlight,
    Color? processing,
    Color? processingContainer,
    Color? onProcessingContainer,
    Color? neutral,
    Color? neutralContainer,
    Color? onNeutralContainer,
  }) {
    return BkdColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
      moneyPositive: moneyPositive ?? this.moneyPositive,
      moneyNegative: moneyNegative ?? this.moneyNegative,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
      processing: processing ?? this.processing,
      processingContainer: processingContainer ?? this.processingContainer,
      onProcessingContainer: onProcessingContainer ?? this.onProcessingContainer,
      neutral: neutral ?? this.neutral,
      neutralContainer: neutralContainer ?? this.neutralContainer,
      onNeutralContainer: onNeutralContainer ?? this.onNeutralContainer,
    );
  }

  @override
  BkdColors lerp(ThemeExtension<BkdColors>? other, double t) {
    if (other is! BkdColors) return this;
    return BkdColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer: Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer: Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t)!,
      moneyPositive: Color.lerp(moneyPositive, other.moneyPositive, t)!,
      moneyNegative: Color.lerp(moneyNegative, other.moneyNegative, t)!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
      skeletonHighlight: Color.lerp(skeletonHighlight, other.skeletonHighlight, t)!,
      processing: Color.lerp(processing, other.processing, t)!,
      processingContainer: Color.lerp(processingContainer, other.processingContainer, t)!,
      onProcessingContainer: Color.lerp(onProcessingContainer, other.onProcessingContainer, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      neutralContainer: Color.lerp(neutralContainer, other.neutralContainer, t)!,
      onNeutralContainer: Color.lerp(onNeutralContainer, other.onNeutralContainer, t)!,
    );
  }
}
