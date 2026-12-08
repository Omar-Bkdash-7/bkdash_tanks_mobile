/// Why an email cannot be sent to the auth endpoints.
enum EmailProblem { required, invalid, tooLong }

/// The contract's email rule, shared by the login and registration forms.
///
/// It mirrors `z.email().max(254)` from the pinned contract
/// (`libs/contracts/src/rpc.ts`, Zod 4's practical expression). A looser client
/// rule would send a value the server answers with a 400 the user cannot act
/// on; a stricter one would block an address the contract accepts.
abstract final class EmailRules {
  /// `z.email().max(254)`.
  static const int maxLength = 254;

  /// Zod 4's practical email pattern, copied from `zod/v4/core/regexes.js`.
  static final RegExp _email = RegExp(
    r"^(?:[A-Za-z0-9_'+\-]+\.)*[A-Za-z0-9_'+\-]*[A-Za-z0-9_+-]@"
    r'(?:[A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}$',
  );

  /// The problem with [raw] as an email, or null when the contract accepts it.
  static EmailProblem? problem(String? raw) {
    final String value = raw?.trim() ?? '';
    if (value.isEmpty) return EmailProblem.required;
    if (value.length > maxLength) return EmailProblem.tooLong;
    return _email.hasMatch(value) ? null : EmailProblem.invalid;
  }
}
