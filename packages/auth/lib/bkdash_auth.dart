/// Session, OTP flows, token store and the permissions helper.
///
/// The session state machine is provider-agnostic on purpose: the first Riverpod
/// provider belongs to P2.2's graph (ADR-002), so this package exposes a
/// [SessionController] and the state it publishes, and the app wraps it.
library;

export 'src/auth_module.dart';
export 'src/cache/secure_cache_cipher.dart';
export 'src/cache/secure_system_config_store.dart';
export 'src/otp/resend_cooldown.dart';
export 'src/permissions/permissions.dart';
export 'src/providers/auth_providers.dart';
export 'src/repository/auth_repository.dart';
export 'src/session/session.dart';
export 'src/session/session_controller.dart';
export 'src/session/session_state.dart';
export 'src/session/session_store.dart';
export 'src/session/token_claims.dart';
export 'src/session/token_pair.dart';
export 'src/storage/secure_storage.dart';
