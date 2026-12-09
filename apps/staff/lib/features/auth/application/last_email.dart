import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/last_email_store.dart';

/// The address the login form pre-fills after a session ends.
///
/// The screen and the sign-out purger read it through this provider, so a test
/// swaps the platform store for an in-memory one without touching a screen.
final lastEmailStoreProvider = Provider<LastEmailStore>((ref) {
  return SharedPreferencesLastEmailStore();
});
