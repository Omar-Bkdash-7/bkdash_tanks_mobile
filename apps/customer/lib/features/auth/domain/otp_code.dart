/// What the code field accepts, from the contract.
///
/// `authOtpVerifyMessageSchema` allows 4–10 digits: the auth service compares
/// the code at its own configured length, so the message stays length-agnostic.
abstract final class OtpCodeRules {
  static const int minLength = 4;
  static const int maxLength = 10;

  static final RegExp _shape = RegExp(r'^\d{4,10}$');

  /// Whether [code] is the shape the contract will accept: 4–10 ASCII digits.
  ///
  /// The field's formatter normalises Arabic/Persian digits and drops
  /// separators before this runs; requiring digits here keeps a code that
  /// bypassed the field from ever reaching the wire.
  static bool isSubmittable(String code) => _shape.hasMatch(code);
}
