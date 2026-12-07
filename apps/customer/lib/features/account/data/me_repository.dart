import 'package:bkdash_api_client/bkdash_api_client.dart';

import '../domain/account_profile.dart';

/// The one reader of `GET /v1/me`.
///
/// The generated client knows the route, the transport knows the failures; this
/// repository only maps the DTO to the app's gate entity, so no screen ever
/// parses a wire status.
final class MeRepository {
  MeRepository(this._client);

  final MeClient _client;

  Future<AccountProfile> load() async {
    return AccountProfile.fromResponse(await _client.meControllerMe());
  }
}
