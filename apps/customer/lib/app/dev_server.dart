import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the development-only API origin override lives.
///
/// A dev build compiles one origin (`config/dev.json` or
/// `config/dev-device.json`), but a phone can reach neither the host's
/// `localhost` nor the emulator's `10.0.2.2`. This record lets a developer
/// point the installed app at the machine's LAN address once; it survives a
/// restart and is ignored by every other environment.
abstract interface class DevServerStore {
  Future<Uri?> read();

  Future<void> write(Uri? value);
}

/// The device-preferences implementation: one string under one key, like the
/// session and preference records.
final class SharedPreferencesDevServerStore implements DevServerStore {
  SharedPreferencesDevServerStore({Future<SharedPreferences> Function()? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance;

  static const String key = 'bkdash.dev.apiBaseUrl';

  final Future<SharedPreferences> Function() _preferences;

  @override
  Future<Uri?> read() async {
    final raw = (await _preferences()).getString(key);
    if (raw == null || raw.trim().isEmpty) return null;
    return Uri.tryParse(raw);
  }

  @override
  Future<void> write(Uri? value) async {
    final preferences = await _preferences();
    if (value == null) {
      await preferences.remove(key);
    } else {
      await preferences.setString(key, value.toString());
    }
  }
}

final devServerStoreProvider = Provider<DevServerStore>((ref) {
  return SharedPreferencesDevServerStore();
});

/// The effective development origin, or null while the compiled one is used.
final devServerOverrideProvider = NotifierProvider<DevServerOverrideController, Uri?>(
  DevServerOverrideController.new,
);

final class DevServerOverrideController extends Notifier<Uri?> {
  bool _restoredFromStorage = false;

  @override
  Uri? build() {
    _restoredFromStorage = false;
    return null;
  }

  /// Reads the stored origin for [environment]. Only `dev` has an override;
  /// a staging or production build keeps its compiled origin no matter what
  /// an older dev install left on the device.
  ///
  /// Returns whether the current override was loaded from a previous launch
  /// rather than typed on the startup screen in this session. Only a value
  /// restored from storage may be dropped automatically when it turns out
  /// unreachable.
  Future<bool> load(AppEnvironment environment) async {
    if (environment != AppEnvironment.dev) {
      state = null;
      _restoredFromStorage = false;
      return false;
    }

    // An address typed on the startup screen during this session is newer
    // than the disk record; retrying bootstrap must not overwrite it.
    if (state != null && !_restoredFromStorage) return false;

    try {
      final stored = await ref.read(devServerStoreProvider).read();
      if (stored == null) {
        _restoredFromStorage = false;
        return false;
      }
      state = _validated(stored);
      _restoredFromStorage = true;
      return true;
    } on Object {
      // A corrupt or unreadable record must not block the launch: drop it and
      // let the compiled origin try instead.
      state = null;
      _restoredFromStorage = false;
      try {
        await ref.read(devServerStoreProvider).write(null);
      } on Object {
        // The record is already ignored; a failed cleanup is not fatal.
      }
      return false;
    }
  }

  /// Stores [origin] and makes it the effective origin immediately.
  Future<void> set(AppEnvironment environment, Uri origin) async {
    if (environment != AppEnvironment.dev) {
      throw StateError('the API origin can only be overridden in a dev build');
    }
    final validated = _validated(origin);
    _restoredFromStorage = false;
    state = validated;
    try {
      await ref.read(devServerStoreProvider).write(validated);
    } on Object {
      // The override still applies to this session; the compiled origin is
      // the fallback on the next launch.
    }
  }

  /// Drops the override and returns to the compiled `API_BASE_URL`.
  Future<void> clear() async {
    state = null;
    _restoredFromStorage = false;
    try {
      await ref.read(devServerStoreProvider).write(null);
    } on Object {
      // Same as [set]: a failed write only affects the next launch.
    }
  }

  /// Parses what a developer typed. A missing scheme is taken as `http`,
  /// because a development backend on the LAN is plain HTTP.
  static Uri? parse(String input) {
    var raw = input.trim();
    if (raw.isEmpty || raw.contains(RegExp(r'\s'))) return null;
    if (!raw.contains('://')) raw = 'http://$raw';

    final uri = Uri.tryParse(raw);
    if (uri == null || uri.host.isEmpty) return null;
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    return uri;
  }

  static Uri _validated(Uri origin) {
    if ((origin.scheme != 'http' && origin.scheme != 'https') || origin.host.isEmpty) {
      throw ArgumentError.value(origin, 'origin', 'must be an absolute http(s) URL');
    }
    return origin;
  }
}
