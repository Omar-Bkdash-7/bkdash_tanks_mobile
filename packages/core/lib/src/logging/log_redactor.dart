/// Scrubs the values that must never reach a log sink, a crash report or a
/// screenshot of the console.
///
/// Two rules, in this order:
/// * a **sensitive key** (`token`, `otp`, `password`, …) loses its whole value,
///   whatever the type — a numeric OTP is as sensitive as a string one;
/// * **patterns** in free text (bearer tokens, JWTs, e-mails, phone numbers) are
///   masked in place, because they arrive inside messages the app did not
///   format itself.
///
/// Amounts are deliberately left alone: they are needed to debug money bugs and
/// are not personal data. OTP codes in free text are not guessed at — a bare
/// six-digit number could be a quantity or a price, so a code must be logged
/// under a sensitive key to be removed.
final class LogRedactor {
  const LogRedactor();

  /// What a removed value is replaced with. Visible on purpose: a log line that
  /// says `«redacted»` is evidence the redactor ran.
  static const String mask = '«redacted»';

  /// Normalised (lowercase, no separators) key names whose value is dropped.
  static const Set<String> sensitiveKeys = {
    'password',
    'passcode',
    'pin',
    'secret',
    'token',
    'accesstoken',
    'refreshtoken',
    'idtoken',
    'sessiontoken',
    'authorization',
    'authheader',
    'cookie',
    'setcookie',
    'apikey',
    'privatekey',
    'signature',
    'otp',
    'otpcode',
    'verificationcode',
    'authcode',
    'authorizationcode',
    'cardnumber',
    'cvv',
  };

  static final RegExp _bearer = RegExp(r'bearer\s+[A-Za-z0-9._~+/=-]{8,}', caseSensitive: false);
  static final RegExp _jwt = RegExp(
    r'\beyJ[A-Za-z0-9_-]{6,}\.[A-Za-z0-9_-]{6,}\.[A-Za-z0-9_-]{6,}\b',
  );
  static final RegExp _email = RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+');
  static final RegExp _internationalPhone = RegExp(r'\+\d[\d \-]{6,}\d');
  static final RegExp _localPhone = RegExp(r'\b0\d{8,10}\b');

  /// Whether [key] names a value that must never be logged.
  bool isSensitiveKey(String key) {
    final normalised = key.toLowerCase().replaceAll(RegExp(r'[_\-\s]'), '');
    return sensitiveKeys.contains(normalised);
  }

  /// Masks patterns inside [text]; leaves everything else as it was.
  String redact(String text) {
    if (text.isEmpty) return text;
    return text
        .replaceAllMapped(_bearer, (_) => 'Bearer $mask')
        .replaceAllMapped(_jwt, (_) => mask)
        .replaceAllMapped(_email, _maskEmail)
        .replaceAllMapped(_internationalPhone, _maskPhone)
        .replaceAllMapped(_localPhone, _maskPhone);
  }

  /// Redacts one field value, recursively for maps and lists.
  Object? redactValue(Object? value) {
    return switch (value) {
      null => null,
      String() => redact(value),
      Map() => redactFields(value.cast<String, Object?>()),
      List() => [for (final item in value) redactValue(item)],
      // Numbers and flags carry no personal data and are useful as they are;
      // every other object is stringified before it reaches a sink (an error's
      // message is the usual place a token hides).
      num() || bool() => value,
      _ => redact(value.toString()),
    };
  }

  /// Redacts a whole field map: sensitive keys lose their value, the rest keep
  /// their shape with patterns masked.
  Map<String, Object?>? redactFields(Map<String, Object?>? fields) {
    if (fields == null) return null;
    return {
      for (final entry in fields.entries)
        entry.key: isSensitiveKey(entry.key) ? mask : redactValue(entry.value),
    };
  }

  /// Keeps the domain (it identifies the deployment, not the person) and hides
  /// the local part except its first character.
  static String _maskEmail(Match match) {
    final address = match.group(0)!;
    final at = address.lastIndexOf('@');
    final local = address.substring(0, at);
    final domain = address.substring(at + 1);
    final initial = local.isEmpty ? '' : local[0];
    return '$initial***@$domain';
  }

  /// Keeps the last three digits: enough to match a support ticket, not enough
  /// to call the number.
  static String _maskPhone(Match match) {
    final digits = match.group(0)!.replaceAll(RegExp(r'[^0-9]'), '');
    final tail = digits.length <= 3 ? digits : digits.substring(digits.length - 3);
    return '•••$tail';
  }
}
