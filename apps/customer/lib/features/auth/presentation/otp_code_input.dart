import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/services.dart';

import '../domain/otp_code.dart';

/// Accepts a code typed on any Arabic keyboard and emits the ASCII digits the
/// contract expects.
///
/// `FilteringTextInputFormatter.digitsOnly` only keeps `0-9`, so a code typed
/// with the Eastern Arabic (`٠-٩`) or Persian (`۰-۹`) row would silently lose
/// every digit. Everything that is not a digit — spaces, dashes, letters — is
/// dropped, which also makes a pasted "123 456" usable.
final class OtpCodeInputFormatter extends TextInputFormatter {
  static const String _arabicIndic = '٠١٢٣٤٥٦٧٨٩';
  static const String _persian = '۰۱۲۳۴۵۶۷۸۹';

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final StringBuffer digits = StringBuffer();
    for (final int rune in newValue.text.runes) {
      if (rune >= 0x30 && rune <= 0x39) {
        digits.writeCharCode(rune);
      } else {
        final String character = String.fromCharCode(rune);
        final int arabic = _arabicIndic.indexOf(character);
        final int persian = _persian.indexOf(character);
        if (arabic != -1) {
          digits.write(arabic);
        } else if (persian != -1) {
          digits.write(persian);
        }
      }
    }

    final String text = digits.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// The localised problem with a typed code, or null when it can be sent.
String? otpCodeProblem(AppLocalizations l10n, String code) {
  if (code.isEmpty) return l10n.auth_otp_code_required;
  if (!OtpCodeRules.isSubmittable(code)) return l10n.auth_otp_code_invalid;
  return null;
}
