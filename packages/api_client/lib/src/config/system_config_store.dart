/// Where the last-known `GET /v1/config` body survives a process restart.
///
/// The client owns the validation (contract shape, version and ETag); the
/// store only keeps one opaque string. The implementation encrypts the value
/// before it reaches disk, so a device backup or a rooted phone cannot edit or
/// read the deployment configuration that the bootstrap gate trusts.
abstract interface class SystemConfigStore {
  /// The stored record, or null when there is none or it cannot be read.
  Future<String?> read();

  /// Replaces the one stored record.
  Future<void> write(String value);

  /// Drops the stored record; the next load starts cold.
  Future<void> delete();
}
