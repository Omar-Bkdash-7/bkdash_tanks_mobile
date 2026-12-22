import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A hint about whether the device has a network path.
///
/// This is never the offline signal: design/07 makes a failed request the
/// authority. The hint only drives the shell banner and disables actions that
/// cannot work without the network.
abstract interface class ConnectivitySource {
  /// The current hint, or null when the platform cannot answer.
  Future<bool?> checkOnline();

  /// Changes to the hint; errors are ignored because it is only a hint.
  Stream<bool> get onOnlineChanged;
}

final class PlatformConnectivitySource implements ConnectivitySource {
  PlatformConnectivitySource([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  static bool _online(List<ConnectivityResult> results) =>
      results.isNotEmpty && results.any((result) => result != ConnectivityResult.none);

  @override
  Future<bool?> checkOnline() async {
    try {
      return _online(await _connectivity.checkConnectivity());
    } on Object {
      return null;
    }
  }

  @override
  Stream<bool> get onOnlineChanged {
    try {
      return _connectivity.onConnectivityChanged.map(_online).distinct().handleError((Object _) {});
    } on Object {
      return const Stream<bool>.empty();
    }
  }
}

/// The platform connectivity hint; tests override it with a fake.
final connectivitySourceProvider = Provider<ConnectivitySource>(
  (ref) => PlatformConnectivitySource(),
);

/// Latest connectivity hint: null until the platform answers.
final connectivityProvider = NotifierProvider<ConnectivityHint, bool?>(ConnectivityHint.new);

final class ConnectivityHint extends Notifier<bool?> {
  StreamSubscription<bool>? _subscription;

  @override
  bool? build() {
    final ConnectivitySource source = ref.watch(connectivitySourceProvider);
    ref.onDispose(() {
      unawaited(_subscription?.cancel());
      _subscription = null;
    });
    // The platform channel is asynchronous; never block the first frame on it.
    unawaited(
      source.checkOnline().then((bool? online) {
        if (ref.mounted && online != null) state = online;
      }, onError: (Object _) {}),
    );
    try {
      _subscription = source.onOnlineChanged.listen((bool online) {
        if (ref.mounted) state = online;
      }, onError: (Object _) {});
    } on Object {
      _subscription = null;
    }
    return null;
  }
}

/// True only when the platform hint positively says there is no connection.
final offlineProvider = Provider<bool>((ref) => ref.watch(connectivityProvider) == false);
