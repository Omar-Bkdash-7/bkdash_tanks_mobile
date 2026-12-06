/// Fakes, fixtures and builders for both apps' tests.
///
/// A `dev_dependency` only: no production code imports this package, and the
/// boundary check enforces that. Everything here is deterministic — a fake clock
/// with a fixed default instant, ids that never change between runs, and vectors
/// the backend produced — so a failure is the app's, not the fixture's.
library;

export 'src/fakes/dio_adapter.dart';
export 'src/fakes/failures.dart';
export 'src/fakes/fake_clock.dart';
export 'src/fakes/ids.dart';
export 'src/fakes/paging.dart';
export 'src/fakes/recording_logger.dart';
export 'src/fakes/secure_storage.dart';
export 'src/fixtures/money_fixtures.dart';
export 'src/fixtures/money_vectors.g.dart';
export 'src/fixtures/openapi_example_fixture.dart';
export 'src/fixtures/openapi_examples.g.dart';
export 'src/pump_app.dart';
