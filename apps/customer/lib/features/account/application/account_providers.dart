import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/me_repository.dart';

/// `GET /me` on the same transport as every other call: the auth header, the
/// correlation id and the 401 refresh apply to the gate too.
final meRepositoryProvider = Provider<MeRepository>((ref) {
  return MeRepository(ref.watch(authStackProvider).http.api.me);
});

/// The Preparing poll's backoff: 2 s → 10 s, eight attempts, about a minute.
///
/// A list rather than a formula keeps the budget explicit and lets a test run
/// the same code without waiting. When the list is spent, the screen's
/// “Check again” starts a fresh budget; the controller does not poll forever.
final accountPollDelaysProvider = Provider<List<Duration>>((ref) {
  return const <Duration>[
    Duration(seconds: 2),
    Duration(seconds: 3),
    Duration(seconds: 5),
    Duration(seconds: 8),
    Duration(seconds: 10),
    Duration(seconds: 10),
    Duration(seconds: 10),
    Duration(seconds: 10),
  ];
});
