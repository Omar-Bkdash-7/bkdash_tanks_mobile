/// What the code field accepts, from the contract.
///
/// `authOtpVerifyMessageSchema` allows 4–10 digits: the auth service compares
/// the code at its own configured length, so the message stays length-agnostic.
abstract final class OtpCodeRules {
  static const int minLength = 4;
  static const int maxLength = 10;

  /// Whether [code] has a length the contract will accept.
  static bool isSubmittable(String code) => code.length >= minLength && code.length <= maxLength;
}
