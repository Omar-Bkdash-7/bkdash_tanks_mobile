# ADR 008 — Secure storage and the cache cipher

**Status:** Accepted (P2.4)

## Context

ADR-005 allows exactly two states for personal data in the reference cache:
encrypted, or absent. `data_cache` already refuses a personal kind without a
cipher, but nothing implemented that cipher: the staff customer list (names and
phone numbers) was therefore simply not cached.

`design/04` puts the token pair in `flutter_secure_storage` and says "platform
keystore only". Both ends are async by nature: reading a Keychain item or a
Keystore entry is a future, and AES-GCM over the `cryptography` package is
async too. `design/02` says `auth` may depend on `core`, `api_client` and
`observability` — **not** on `data_cache` — so the cipher's interface could
not stay next to the store that uses it.

`design/04` also asks for `--obfuscate` and no secrets in the binary: a key
compiled into the app, or derived from a constant, is not a key.

## Decision

- **`flutter_secure_storage` 11.2.0** is the store for every secret: the one
  session record, the persisted OTP resend cooldowns, and the per-user cache
  keys. `SecureStorage` is a three-method interface in `auth`; the platform
  adapter is one class, so a test runs the same code against an in-memory
  store and no test touches a device keystore.
- **One record per concern, and each write is one value.** The session is a
  single JSON value (`bkdash.session.<environment>`) holding the claims, the
  pair and the expiry; the cooldowns are one map (`bkdash.otp.resend`). A
  crash between two writes cannot leave half a rotation on the disk.
- **AES-GCM with 256-bit keys**, `cryptography` 2.9.0. One key per user,
  stored base64url under `bkdash.cache.key.<ownerId>`; the cipher is bound to
  its owner at construction, so no call site can open another account's rows
  by passing a different id. A stored payload is `v1:` plus the base64url of
  the box's nonce, ciphertext and MAC, so the format is visible in the row and
  a later scheme can read what this one wrote.
- **Logout deletes the key** (`discardKey`): a row a purge missed stays
  unreadable, and the next account on this device cannot open it. A new cipher
  after the logout creates a new key, so the old rows fail the MAC rather than
  decrypting to something that looks like JSON.
- **The `CacheCipher` interface moves to `core` and becomes async** (it was
  declared in `data_cache`): `auth` implements it and may not import
  `data_cache`, and a keystore cannot be read from a synchronous seam. The
  interface gains `discardKey`, and `ReferenceCache.read`/`write` await it.

## Consequences

- The staff customer list can be cached now, encrypted; the customer app's
  public kinds stay in clear because they carry no personal data.
- The first write of a user creates the key: two devices of the same account
  cannot read each other's cache, which is what per-user namespacing means.
- A lost key makes every row of that user unreadable — a miss, not a crash,
  because `ReferenceCache` deletes a row it cannot read and asks the server.
- Rotation is not implemented: a key lives as long as the account's cache on
  the device, and the wipe on logout is the only removal.

## Alternatives considered

- **SQLCipher for the whole Drift file**: encrypts the public kinds too, adds
  a native dependency with its own build per platform, and would make every
  read of a reference list pay for decryption; ADR-005 asks for personal data
  only.
- **A key derived from a device identifier**: no keystore, so a rooted device
  or a backup hands over every key at once; design/04 rules out a key the app
  can compute on its own.
- **A synchronous cipher with `pointycastle`**: keeps the old seam, but forces
  the key into memory for the lifetime of the process and is a hand-rolled
  AEAD path where `cryptography` already ships one.
- **No cipher, no cache**: the ADR-005 default until now; it is correct but it
  loses the offline customer list the staff app is built around.
