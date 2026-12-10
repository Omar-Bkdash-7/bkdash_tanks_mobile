import 'package:bkdash_customer/app/dev_server.dart';

/// A development server store a test can seed and inspect without a platform
/// channel.
final class MemoryDevServerStore implements DevServerStore {
  MemoryDevServerStore([this.stored]);

  Uri? stored;

  /// How many times something read the stored value.
  int reads = 0;

  /// How many times the startup panel (or a controller) persisted a value.
  int writes = 0;

  @override
  Future<Uri?> read() async {
    reads++;
    return stored;
  }

  @override
  Future<void> write(Uri? value) async {
    stored = value;
    writes++;
  }
}
