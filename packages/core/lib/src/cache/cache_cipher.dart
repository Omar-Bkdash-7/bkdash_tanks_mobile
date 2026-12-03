/// Encrypts a reference-data payload before it reaches the disk.
///
/// ADR-005 allows exactly two states for personal data: encrypted, or absent.
/// The interface lives in `core` because the two ends sit in packages that may
/// not depend on each other: the key belongs to `auth` (the platform keystore)
/// and the rows belong to `data_cache` (Drift), and both may depend on this
/// one. It is async because a keystore is: a synchronous seam would force a
/// hand-rolled primitive to keep the key in memory.
///
/// A cipher is bound to one user at construction — the owner of the key — so no
/// call site can decrypt another account's rows by passing a different id.
abstract interface class CacheCipher {
  /// Turns the JSON text into the text that is stored.
  Future<String> encrypt(String plainText);

  /// Reverses [encrypt]. Throws when the ciphertext is not this key's.
  Future<String> decrypt(String cipherText);

  /// Deletes the key, for logout: a ciphertext a purge missed stays
  /// unreadable, and the next account on this device cannot open it.
  Future<void> discardKey();
}
