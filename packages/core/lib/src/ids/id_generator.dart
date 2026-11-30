import 'dart:math';

/// Where client-side identifiers come from.
///
/// Repositories take an [IdGenerator] instead of calling a static helper, so a
/// test asserts the exact id it wrote, and a future server-assigned id changes
/// one implementation rather than every call site.
abstract interface class IdGenerator {
  /// A fresh RFC 4122 version-4 UUID in canonical 8-4-4-4-12 form.
  String newId();
}

/// Random version-4 UUIDs from a cryptographically strong source.
final class UuidV4Generator implements IdGenerator {
  UuidV4Generator([Random? random]) : _random = random ?? Random.secure();

  final Random _random;

  @override
  String newId() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256), growable: false);
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // version 4
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // RFC 4122 variant
    final hex = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}

/// Returns the ids it was given, in order — for tests and fixtures.
final class FixedIdGenerator implements IdGenerator {
  FixedIdGenerator(Iterable<String> ids) : _ids = List<String>.unmodifiable(ids);

  final List<String> _ids;
  int _next = 0;

  @override
  String newId() {
    if (_next >= _ids.length) {
      throw StateError('FixedIdGenerator ran out of ids after $_next');
    }
    return _ids[_next++];
  }
}

/// Idempotency keys and correlation ids: 128 random bits as 32 hex characters.
///
/// They are not UUIDs on purpose — nothing interprets them, they only have to
/// be unique and unguessable.
abstract interface class KeyGenerator {
  String newKey();
}

/// Random keys from a cryptographically strong source.
final class RandomKeyGenerator implements KeyGenerator {
  RandomKeyGenerator([Random? random]) : _random = random ?? Random.secure();

  final Random _random;

  @override
  String newKey() {
    final buffer = StringBuffer();
    for (var i = 0; i < 16; i++) {
      buffer.write(_random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}
